# CuRveR 2.1 — plates (biological replicates), condition metadata and signal correction.
#
# Wells imported from several files are named "<plate>:<well>" (e.g. "Exp2:C3").
# A plate is one independent experiment, i.e. one biological replicate; wells of
# a condition within a plate are technical replicates.

web_well_plate <- function(well) ifelse(grepl(":", well, fixed = TRUE), sub(":.*$", "", well), "Plate 1")
web_well_position <- function(well) sub("^.*:", "", well)

web_plate_label <- function(names) {
  label <- gsub("[:[:space:]]+", "_", tools::file_path_sans_ext(basename(names)))
  label[!nzchar(label)] <- "Plate"
  make.unique(label, sep = "_")
}

# ---------------------------------------------------------------------------
# Blank and reference correction
# ---------------------------------------------------------------------------

web_blank_modes <- c("mean", "timepoint", "min_curve", "none")

# Mean blank curve over time for a set of rows, evaluated at `times`
# (linear interpolation, constant beyond the measured range).
web_time_curve <- function(rows, times) {
  t <- sort(unique(rows$Time))
  v <- vapply(t, function(x) mean(rows$value[rows$Time == x]), numeric(1))
  if (length(t) == 1L) return(rep(v, length(times)))
  stats::approx(t, v, xout = times, rule = 2)$y
}

# target: rows to correct (one signal); source: windowed rows used to estimate the blank.
#   mean      — historical: mean of the blank wells over their windows (per plate).
#   timepoint — mean of the blank wells at each time point (per plate), interpolated.
#   min_curve — each well minus its own minimum within its window (no blank wells needed).
#   none      — unchanged.
web_subtract_blank <- function(target, source, blank_wells, mode = "mean", signal = "") {
  if (!mode %in% web_blank_modes) stop("Unknown blank correction mode: ", mode)
  if (mode == "none") return(target)
  if (mode == "min_curve") {
    minima <- tapply(source$value, source$well, min)
    minima <- stats::setNames(as.numeric(minima), names(minima))
    missing <- setdiff(unique(target$well), names(minima))
    if (length(missing)) stop("No measurements in the selected window for: ", paste(missing, collapse = ", "))
    target$value <- target$value - unname(minima[target$well])
    return(target)
  }
  if (!length(blank_wells)) return(target)
  blank <- source[source$well %in% blank_wells, ]
  if (!nrow(blank)) stop(paste("No blank measurements in selected windows:", signal))
  plates <- web_well_plate(target$well); blank_plates <- web_well_plate(blank$well)
  for (p in unique(plates)) {
    i <- plates == p
    b <- blank[blank_plates == p, ]
    if (!nrow(b)) b <- blank  # a plate without its own blank uses all blank wells
    target$value[i] <- target$value[i] - if (mode == "mean") mean(b$value) else web_time_curve(b, target$Time[i])
  }
  target
}

# Point-by-point subtraction of a reference strain (e.g. non-fluorescent parent for
# autofluorescence), plate by plate. `source` holds blank-corrected reference rows.
web_subtract_reference <- function(target, source, reference_wells, signal = "") {
  ref <- source[source$well %in% reference_wells, ]
  if (!nrow(ref)) stop(paste("No reference-strain measurements in selected windows:", signal))
  plates <- web_well_plate(target$well); ref_plates <- web_well_plate(ref$well)
  for (p in unique(plates)) {
    i <- plates == p
    r <- ref[ref_plates == p, ]
    if (!nrow(r)) r <- ref
    target$value[i] <- target$value[i] - web_time_curve(r, target$Time[i])
  }
  target
}

# Reference wells for a target condition, optionally matched on one metadata key
# (e.g. reference "wt" wells with the same treatment as the reporter condition).
web_reference_wells <- function(conditions, target, reference, match = "") {
  refs <- intersect(reference, names(conditions))
  if (!length(refs)) stop("Reference condition not found: ", paste(reference, collapse = ", "))
  if (length(match) && nzchar(match)) {
    key <- conditions[[target]]$metadata[[match]]
    if (is.null(key)) stop("Condition ", target, " has no metadata '", match, "' to match a reference.")
    refs <- Filter(function(r) identical(as.character(conditions[[r]]$metadata[[match]]), as.character(key)), refs)
    if (!length(refs)) stop("No reference condition with ", match, " = ", key, " for ", target, ".")
  }
  unlist(lapply(conditions[refs], function(x) unlist(x$replicates)), use.names = FALSE)
}

web_correction_settings <- function(correction = NULL, data = NULL) {
  correction <- correction %||% list()
  mode <- correction$mode %||% "mean"
  if (!mode %in% web_blank_modes) stop("Unknown blank correction mode: ", mode)
  signals <- correction$reference_signals
  if (is.null(signals) && !is.null(data)) {
    od <- attr(data, "od_signal")
    all <- unique(data$signal)
    signals <- if (!is.null(od)) setdiff(all, od) else all[!grepl("OD|DO|600", all, ignore.case = TRUE)]
  }
  list(mode = mode, reference = as.character(unlist(correction$reference %||% character())),
       match = correction$match %||% "", reference_signals = as.character(unlist(signals %||% character())))
}

web_correction_text <- function(correction, language = "en") {
  fr <- identical(language, "fr"); c <- web_correction_settings(correction)
  mode <- switch(c$mode,
    mean = if (fr) "Signal corrigé = mesure moins la moyenne du groupe blanc dans ses fenêtres (calcul historique), par signal et par plaque." else "Corrected signal = measurement minus the blank-group mean within its windows (historical calculation), per signal and plate.",
    timepoint = if (fr) "Signal corrigé = mesure moins la moyenne des puits blancs au même temps (point par point), par signal et par plaque." else "Corrected signal = measurement minus the mean of blank wells at the same time point, per signal and plate.",
    min_curve = if (fr) "Signal corrigé = mesure moins le minimum de la même courbe dans sa fenêtre." else "Corrected signal = measurement minus the minimum of the same curve within its window.",
    none = if (fr) "Aucune correction : mesures brutes." else "No correction: raw measurements.")
  ref <- if (length(c$reference)) paste(if (fr) "Puis, pour les signaux autres que l’OD, soustraction point par point de la souche de référence" else "Then, for signals other than OD, point-by-point subtraction of the reference strain",
    paste0("(", paste(c$reference, collapse = ", "), ")"),
    if (nzchar(c$match)) paste(if (fr) "appariée par" else "matched by", c$match) else "",
    if (fr) "; la référence est exclue de ces signaux." else "; the reference is excluded from these signals.") else ""
  paste(mode, ref)
}

# ---------------------------------------------------------------------------
# Metadata and plate layout
# ---------------------------------------------------------------------------

# "strain=wt; SCFA=25" -> list(strain = "wt", SCFA = "25")
web_parse_metadata <- function(text) {
  if (is.null(text) || !nzchar(trimws(text))) return(list())
  parts <- trimws(strsplit(text, ";", fixed = TRUE)[[1]]); parts <- parts[nzchar(parts)]
  if (!all(grepl("=", parts, fixed = TRUE))) stop("Metadata: use key=value pairs separated by ';' (e.g. strain=wt; SCFA=25).")
  keys <- trimws(sub("=.*$", "", parts)); values <- trimws(sub("^[^=]*=", "", parts))
  if (any(!nzchar(keys)) || anyDuplicated(keys)) stop("Metadata keys must be named and unique.")
  stats::setNames(as.list(values), keys)
}
web_format_metadata <- function(metadata) {
  if (!length(metadata)) return("")
  paste(paste0(names(metadata), "=", unlist(metadata)), collapse = "; ")
}

web_metadata_table <- function(conditions) {
  keys <- unique(unlist(lapply(conditions, function(x) names(x$metadata))))
  out <- data.frame(condition = names(conditions), stringsAsFactors = FALSE)
  for (k in keys) out[[k]] <- vapply(conditions, function(x) as.character(x$metadata[[k]] %||% NA_character_), "")
  out
}

# Plate layout CSV: columns `well` and `condition` (required), optional `plate`, any
# other column is metadata of the condition. Wells without plate match that
# position on every imported plate. A condition named "blank" becomes the blank group.
web_read_layout <- function(layout, wells) {
  names(layout) <- trimws(names(layout))
  lower <- tolower(names(layout))
  if (!all(c("well", "condition") %in% lower)) stop("The layout needs 'well' and 'condition' columns.")
  names(layout)[lower %in% c("well", "condition", "plate")] <- lower[lower %in% c("well", "condition", "plate")]
  layout <- as.data.frame(lapply(layout, function(x) trimws(as.character(x))), stringsAsFactors = FALSE)
  layout <- layout[nzchar(layout$condition) & !is.na(layout$condition), ]
  if (!nrow(layout)) stop("The layout does not assign any well.")
  meta_cols <- setdiff(names(layout), c("well", "condition", "plate"))
  positions <- web_well_position(wells); plates <- web_well_plate(wells)
  groups <- list()
  for (cnd in unique(layout$condition)) {
    rows <- layout[layout$condition == cnd, , drop = FALSE]
    selected <- unlist(lapply(seq_len(nrow(rows)), function(i) {
      has_plate <- "plate" %in% names(rows) && !is.na(rows$plate[i]) && nzchar(rows$plate[i])
      on_plate <- if (has_plate) plates == rows$plate[i] else TRUE
      wells[positions == rows$well[i] & on_plate]
    }))
    selected <- unique(selected)
    if (!length(selected)) next
    metadata <- list()
    for (m in meta_cols) {
      v <- unique(rows[[m]][!is.na(rows[[m]]) & nzchar(rows[[m]])])
      if (length(v) > 1) stop("Condition ", cnd, " has conflicting values for ", m, ": ", paste(v, collapse = ", "))
      if (length(v)) metadata[[m]] <- v
    }
    groups[[cnd]] <- list(replicates = selected, blanks = character(), metadata = metadata)
  }
  assigned <- unlist(lapply(groups, `[[`, "replicates"))
  if (anyDuplicated(assigned)) stop("A well is assigned to several conditions: ", paste(unique(assigned[duplicated(assigned)]), collapse = ", "))
  if (!length(groups)) stop("No layout well matches the imported wells.")
  blank <- names(groups)[tolower(names(groups)) %in% c("blank", "blanc", "medium", "milieu")][1]
  list(groups = groups, blank = if (is.na(blank)) "" else blank)
}

web_layout_template <- function(conditions, wells) {
  positions <- unique(web_well_position(wells))
  positions <- positions[gtools::mixedorder(positions)]
  cond <- vapply(positions, function(p) {
    hit <- names(conditions)[vapply(conditions, function(x) p %in% web_well_position(unlist(x$replicates)), logical(1))]
    if (length(hit)) hit[1] else ""
  }, "")
  out <- data.frame(well = positions, condition = cond, stringsAsFactors = FALSE)
  meta <- web_metadata_table(conditions)
  if (ncol(meta) > 1) out <- dplyr::left_join(out, meta, by = "condition")
  out
}
