# CuRveR 2.1 — contextual help: hover/focus tooltips, parameter definitions and
# the user guide (inst/help/guide-fr.md, guide-en.md; same text as docs/user-guide-*.md).

web_tips <- list(
  import_file = c(fr = "Fichiers Excel (.xlsx/.xls), CSV (virgule, point décimal) ou TSV. Une colonne temps et une colonne par puits (A1, B12…).",
                  en = "Excel (.xlsx/.xls), CSV (comma, decimal point) or TSV files. One time column and one column per well (A1, B12…)."),
  import_od = c(fr = "Feuille contenant l’OD (ou le signal principal). Elle reçoit l’échelle log par défaut dans les segments et la dérivée.",
                en = "Sheet holding OD (or the main signal). It gets the log scale by default in segments and derivative."),
  import_signal = c(fr = "Second signal facultatif (fluorescence, luminescence) mesuré dans les mêmes puits. Il est analysé en échelle linéaire et peut recevoir la soustraction d’une souche de référence.",
                    en = "Optional second signal (fluorescence, luminescence) measured in the same wells. It is analysed on a linear scale and can receive reference-strain subtraction."),
  import_time = c(fr = "Dates/heures Excel : converties en minutes depuis la première mesure. Nombres (CSV) : doivent déjà être en minutes, car tous les taux sont exprimés par minute.",
                  en = "Excel dates/times are converted to minutes since the first reading. Numbers (CSV) must already be in minutes, because all rates are per minute."),
  import_multi = c(fr = "Coché : chaque fichier est une expérience indépendante (réplicat biologique) ; les statistiques peuvent alors porter sur n = expériences. Décoché : seul le fichier sélectionné est importé.",
                   en = "Ticked: each file is an independent experiment (biological replicate); statistics can then use n = experiments. Unticked: only the selected file is imported."),
  demo = c(fr = "Charge un jeu de données de test fourni avec CuRveR, avec ses conditions et réglages préremplis, pour essayer toutes les fonctions sans vos fichiers.",
           en = "Loads a test dataset shipped with CuRveR, with its conditions and settings prefilled, to try every feature without your own files."),
  cond_replicates = c(fr = "Taille des groupes proposés automatiquement : puits adjacents d’une même ligne. Changer ce nombre recrée les groupes (renommages perdus).",
                      en = "Size of the automatically proposed groups: adjacent wells of one row. Changing it regenerates the groups (renaming is lost)."),
  cond_blank_group = c(fr = "Puits de milieu seul. Ils sont exclus des ajustements et servent à corriger toutes les autres conditions selon le mode choisi ci-dessous.",
                       en = "Medium-only wells. They are excluded from fitting and used to correct all other conditions according to the mode below."),
  blank_mean = c(fr = "Calcul historique : une seule valeur (moyenne des blancs dans leurs fenêtres) soustraite à toute la courbe. Suffisant si le blanc est stable.",
                 en = "Historical calculation: one value (mean of the blanks within their windows) subtracted from the whole curve. Enough when the blank is stable."),
  blank_timepoint = c(fr = "À chaque temps, on soustrait la moyenne des blancs au même temps. À préférer si le blanc dérive (condensation, évaporation, fluorescence du milieu). Plus sensible au bruit des blancs.",
                      en = "At each time, the mean of the blanks at that time is subtracted. Preferred when the blank drifts (condensation, evaporation, medium fluorescence). More sensitive to blank noise."),
  blank_min = c(fr = "Chaque courbe est ramenée à zéro à son minimum. Pas besoin de puits blanc, mais le niveau initial devient ~0 : évitez-le pour le lag et µmax (ln proche de 0 instable).",
                en = "Each curve is shifted to zero at its minimum. No blank well needed, but the initial level becomes ~0: avoid it for lag and µmax (ln near 0 is unstable)."),
  blank_none = c(fr = "Mesures brutes. À réserver aux données déjà corrigées par l’appareil.",
                 en = "Raw measurements. Only for data already corrected by the instrument."),
  cond_reference = c(fr = "Souche non fluorescente (ex. parentale) mesurée comme les autres. Sa courbe moyenne est soustraite point par point des signaux autres que l’OD (autofluorescence). Elle n’est plus analysée pour ces signaux.",
                     en = "Non-fluorescent strain (e.g. parent) measured like the others. Its mean curve is subtracted point by point from signals other than OD (autofluorescence). It is no longer analysed for these signals."),
  cond_match = c(fr = "Associe à chaque condition la référence qui a la même valeur pour cette métadonnée (ex. même dose). Sans appariement, toutes les références sont moyennées.",
                 en = "Pairs each condition with the reference that has the same value for this metadata (e.g. same dose). Without matching, all references are averaged."),
  cond_meta = c(fr = "Informations libres sur la condition, sous la forme clé=valeur séparées par ; (ex. strain=wt; dose_mM=25). Servent à apparier la référence et à grouper les graphiques.",
                en = "Free information about the condition, as key=value pairs separated by ; (e.g. strain=wt; dose_mM=25). Used to match the reference and to group plots."),
  cond_layout = c(fr = "CSV avec les colonnes well et condition (plate facultative). Les autres colonnes deviennent des métadonnées. Une condition nommée Blank devient le blanc.",
                  en = "CSV with well and condition columns (plate optional). Other columns become metadata. A condition named Blank becomes the blank."),
  win_all = c(fr = "Applique immédiatement la fenêtre affichée à tous les puits et signaux. Décochez pour régler un puits à la fois.",
              en = "Immediately applies the displayed window to every well and signal. Untick to set one well at a time."),
  win_bounds = c(fr = "Seules les mesures entre Début et Fin (min) sont utilisées pour ajuster et pour calculer le blanc. Excluez les artefacts du début ou une repousse tardive si elle n’est pas étudiée.",
                 en = "Only measurements between Start and End (min) are used for fitting and for the blank. Exclude early artefacts or late regrowth when it is not studied."),
  run = c(fr = "Lance tous les modules : Richard, segments, comparaison des modèles, dérivée et paramètres par puits. Le calcul tourne dans un processus séparé et peut être annulé.",
          en = "Runs every module: Richard, segments, model comparison, derivative and per-well parameters. It runs in a separate process and can be cancelled."),
  seg_scale = c(fr = "Log : les phases exponentielles deviennent des droites, la pente est un taux spécifique (croissance, lyse). Linéaire : pentes en unités du signal par min (fluorescence). Auto = log pour l’OD, linéaire sinon.",
                en = "Log: exponential phases become straight lines and the slope is a specific rate (growth, lysis). Linear: slopes in signal units per min (fluorescence). Auto = log for OD, linear otherwise."),
  seg_mode = c(fr = "Automatique : nombre de ruptures choisi par BIC, identique pour tous les puits d’un signal (phases comparables). Fixe : vous l’imposez. Guidé : vous donnez des temps de départ.",
               en = "Automatic: number of breakpoints chosen by BIC, the same for all wells of a signal (comparable phases). Fixed: you impose it. Guided: you give starting times."),
  seg_max = c(fr = "Nombre maximal de ruptures testées en mode automatique. 2 suffit pour croissance + plateau ou lyse ; plus de ruptures = plus de risque de découper le bruit.",
              en = "Largest number of breakpoints tested in automatic mode. 2 is enough for growth + plateau or lysis; more breakpoints = more risk of cutting noise."),
  seg_guesses = c(fr = "Temps approximatifs des changements de phase, en minutes (ex. 180, 480). Le modèle les ajuste ensuite ; utile si l’automatique se trompe.",
                  en = "Approximate times of phase changes, in minutes (e.g. 180, 480). The model then refines them; useful when automatic mode fails."),
  deriv_smooth = c(fr = "Automatique : lissage choisi par validation croisée. Léger suit mieux les détails (et le bruit) ; fort donne des dérivées plus stables mais aplatit les pics de vitesse.",
                   en = "Automatic: smoothing chosen by cross-validation. Light follows details (and noise) more closely; strong gives steadier derivatives but flattens rate peaks."),
  per_well = c(fr = "Ajuste Richard sur chaque puits en plus de chaque condition. Nécessaire pour tester r_max, s, p_max entre conditions ; allonge le calcul.",
               en = "Fits Richard to each well as well as each condition. Needed to test r_max, s, p_max between conditions; makes the run longer."),
  view = c(fr = "Courbes : données et ajustement Richard. Paramètres : valeurs Richard par condition. Annotations : asymptotes, pente et point d’inflexion. Segments : phases détectées. Dérivée : vitesses. Statistiques : comparaison entre conditions.",
           en = "Curves: data and Richard fit. Parameters: Richard values per condition. Annotations: asymptotes, slope and inflection. Segments: detected phases. Derivative: rates. Statistics: comparison between conditions."),
  signal = c(fr = "Signal affiché et testé. Les tableaux et exports contiennent tous les signaux.",
             en = "Signal shown and tested. Tables and exports contain every signal."),
  conditions = c(fr = "Conditions affichées. Dans Statistiques, seules les conditions cochées sont testées.",
                 en = "Conditions displayed. In Statistics, only ticked conditions are tested."),
  deriv_quantity = c(fr = "Dérivée : vitesse en unités du signal par min (positive = hausse, négative = baisse/lyse). Taux spécifique : d ln(OD)/dt, indépendant de la quantité de cellules (OD seulement). Signal lissé : contrôle du lissage.",
                     en = "Derivative: rate in signal units per min (positive = rise, negative = decline/lysis). Specific rate: d ln(OD)/dt, independent of cell amount (OD only). Smoothed signal: check the smoothing."),
  stat_param = c(fr = "Paramètre comparé entre conditions. Le préfixe indique la méthode : Richard, Segmented (phases) ou Derivative (sans modèle). La définition s’affiche sous la liste.",
                 en = "Parameter compared between conditions. The prefix gives the method: Richard, Segmented (phases) or Derivative (model-free). Its definition is shown below the list."),
  stat_reference = c(fr = "Condition contrôle à laquelle les autres sont comparées (étoiles sur le graphique).",
                     en = "Control condition the others are compared with (stars on the plot)."),
  stat_mode = c(fr = "Contre la référence : moins de tests, plus de puissance. Toutes les paires : utile sans contrôle évident ; la correction de Holm devient plus stricte.",
                en = "Against reference: fewer tests, more power. All pairs: useful without an obvious control; Holm correction becomes stricter."),
  stat_level = c(fr = "Biologiques : moyenne par expérience, n = expériences ; c’est le bon niveau pour conclure. Techniques : n = puits ; plus de puissance apparente mais pseudo-réplication si les puits viennent de la même culture.",
                 en = "Biological: mean per experiment, n = experiments; the right level for conclusions. Technical: n = wells; more apparent power but pseudo-replication when wells come from the same culture."),
  stat_facet = c(fr = "Sépare le graphique en panneaux selon une métadonnée (ex. souche). Ne change pas les tests.",
                 en = "Splits the plot into panels by a metadata key (e.g. strain). Does not change the tests."),
  show_negative = c(fr = "Affiche les valeurs corrigées négatives (mesure plus basse que le blanc). Elles restent toujours dans les calculs.",
                    en = "Shows negative corrected values (measurement below the blank). They always remain in calculations."),
  zoom = c(fr = "Sélectionnez une zone horizontale sur le graphique puis cochez pour zoomer. N’affecte pas les calculs.",
           en = "Brush a horizontal region on the plot, then tick to zoom. Does not affect calculations."),
  export_format = c(fr = "CSV pour R/Python, Excel pour la lecture, PDF pour l’archive. Les exports contiennent toutes les lignes.",
                    en = "CSV for R/Python, Excel for reading, PDF for archiving. Exports contain every row."),
  methods = c(fr = "Paragraphe Méthodes rédigé à partir des réglages réellement utilisés. Relisez-le et ajoutez le contexte biologique avant de le publier.",
              en = "Methods paragraph written from the settings actually used. Check it and add the biological context before publishing.")
)

web_tip <- function(key) {
  t <- web_tips[[key]]
  if (is.null(t)) stop("Unknown tip: ", key)
  shiny::tags$span(class = "curver-tip", tabindex = "0", role = "img", `data-tip-fr` = t[["fr"]], `data-tip-en` = t[["en"]],
    `aria-label` = t[["en"]], title = t[["en"]], "?")
}
web_label <- function(text, key) shiny::tags$span(class = "curver-label", text, web_tip(key))

# Plain-language definition of each parameter, shown under the Statistics selector.
web_parameter_definition <- function(method, parameter, language = "en") {
  fr <- identical(language, "fr")
  n <- suppressWarnings(as.integer(sub("^phase([0-9]+)_.*$", "\\1", parameter)))
  def <- switch(paste(method, sub("^phase[0-9]+_", "phase_", parameter), sep = "::"),
    "Richard::p_max" = c("Asymptote haute du modèle (unités du signal) : niveau maximal atteint ou initial pour une décroissance.", "Upper asymptote (signal units): maximal level reached, or initial level for a decline."),
    "Richard::p_min" = c("Asymptote basse (unités du signal) : niveau de départ d’une croissance ou niveau résiduel après lyse.", "Lower asymptote (signal units): starting level of growth or residual level after lysis."),
    "Richard::r_max" = c("Pente maximale (unités du signal / min) : positive pour une croissance, négative pour une lyse. Dépend de l’amplitude.", "Maximal slope (signal units / min): positive for growth, negative for lysis. Depends on amplitude."),
    "Richard::s" = c("Temps (min) de la pente maximale (point d’inflexion) : mesure du décalage dans le temps.", "Time (min) of the maximal slope (inflection point): a measure of timing."),
    "Segmented::phase_slope" = c(paste0("Pente de la phase ", n, " : taux spécifique (min⁻¹) en échelle log, unités du signal/min en linéaire. Négative = baisse."), paste0("Slope of phase ", n, ": specific rate (min⁻¹) on log scale, signal units/min on linear scale. Negative = decline.")),
    "Segmented::phase_start" = c(paste0("Début de la phase ", n, " (min), c’est-à-dire le point de rupture qui la précède : moment d’un changement de régime."), paste0("Start of phase ", n, " (min), i.e. the breakpoint before it: time of a change of regime.")),
    "Segmented::phase_doubling_time" = c(paste0("Temps de doublement de la phase ", n, " (min) = ln 2 / pente, en échelle log."), paste0("Doubling time of phase ", n, " (min) = ln 2 / slope, on log scale.")),
    "Segmented::phase_halving_time" = c(paste0("Temps de demi-vie de la phase ", n, " (min) : durée pour que le signal diminue de moitié (lyse)."), paste0("Halving time of phase ", n, " (min): time for the signal to halve (lysis).")),
    "Derivative::max_rate" = c("Plus forte hausse du signal lissé (unités du signal / min).", "Steepest rise of the smoothed signal (signal units / min)."),
    "Derivative::time_max_rate" = c("Temps (min) de la plus forte hausse.", "Time (min) of the steepest rise."),
    "Derivative::max_decline_rate" = c("Plus forte baisse (valeur négative, unités / min) : vitesse de lyse maximale.", "Steepest decline (negative value, units / min): maximal lysis rate."),
    "Derivative::time_max_decline" = c("Temps (min) de la plus forte baisse : moment de la lyse la plus rapide.", "Time (min) of the steepest decline: time of fastest lysis."),
    "Derivative::peak_value" = c("Valeur maximale du signal lissé.", "Maximum of the smoothed signal."),
    "Derivative::time_peak" = c("Temps (min) du maximum : par exemple pic de proie avant la prédation.", "Time (min) of the maximum: e.g. prey peak before predation."),
    "Derivative::final_value" = c("Valeur lissée à la fin de la fenêtre.", "Smoothed value at the end of the window."),
    "Derivative::drop_from_peak_percent" = c("Baisse entre le pic et la fin, en % du pic : intensité de la lyse.", "Drop from peak to end, as % of the peak: extent of lysis."),
    "Derivative::auc" = c("Aire sous la courbe (unités × min), méthode des trapèzes sur les mesures : résumé global, insensible à la forme.", "Area under the curve (units × min), trapezoidal rule on measurements: global summary, blind to shape."),
    "Derivative::mu_max" = c("Taux spécifique maximal d ln(OD)/dt (min⁻¹) : vitesse de division indépendante de la densité.", "Maximal specific rate d ln(OD)/dt (min⁻¹): division rate independent of density."),
    "Derivative::time_mu_max" = c("Temps (min) du taux spécifique maximal.", "Time (min) of the maximal specific rate."),
    "Derivative::doubling_time" = c("Temps de doublement minimal (min) = ln 2 / µmax.", "Minimal doubling time (min) = ln 2 / µmax."),
    "Derivative::lag_time" = c("Temps de latence (min), méthode de la tangente : la tangente au point de µmax coupe le niveau initial observé.", "Lag time (min), tangent method: the tangent at µmax meets the initial observed level."),
    NULL)
  if (is.null(def)) return("")
  def[[if (fr) 1 else 2]]
}

# Renders the Markdown guide with one <section> per level-2 heading and a contents list.
web_section_help <- function(language = "en") {
  fr <- identical(language, "fr")
  file <- system.file("help", paste0("guide-", if (fr) "fr" else "en", ".md"), package = "CuRveR")
  if (!nzchar(file)) return(shiny::p("Guide not found."))
  md <- paste(readLines(file, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  parts <- strsplit(md, "\n(?=## )", perl = TRUE)[[1]]
  intro <- parts[1]; sections <- parts[-1]
  titles <- sub("^## ([^\n]*).*$", "\\1", sections)
  html <- function(x) shiny::HTML(commonmark::markdown_html(x, extensions = TRUE))
  shiny::tags$article(class = "help-markdown",
    html(intro),
    shiny::tags$nav(class = "help-contents", `aria-label` = if (fr) "Sommaire" else "Contents",
      lapply(seq_along(titles), function(i) shiny::tags$a(href = paste0("#help-section-", i), titles[i]))),
    lapply(seq_along(sections), function(i) shiny::tags$section(id = paste0("help-section-", i), html(sections[i]))),
    shiny::tags$aside(class = "help-documentation",
      shiny::h3(if (fr) "Documentation en ligne" else "Online documentation"),
      shiny::p(if (fr) "Ce guide, l’installation et les notes techniques sont aussi sur GitHub, en français et en anglais." else "This guide, installation and technical notes are also on GitHub, in English and French."),
      shiny::tags$a(href = "https://github.com/santinlab-code/CuRveR/tree/CuRveR-2.1-modules/docs", target = "_blank", rel = "noopener noreferrer",
        if (fr) "Documentation sur GitHub →" else "Documentation on GitHub →")))
}

# ---------------------------------------------------------------------------
# Demo datasets shipped in inst/extdata, loaded with prefilled settings.
# ---------------------------------------------------------------------------

web_demo_read <- function(path, label = NULL) {
  out <- dplyr::bind_rows(lapply(c("OD", "GFP"), function(sheet) {
    d <- as.data.frame(readxl::read_excel(path, sheet = sheet))
    web_prepare(d, "Time", names(d)[grepl("^[A-Za-z][0-9]+$", names(d))], sheet)
  }))
  if (!is.null(label)) out$well <- paste0(label, ":", out$well)
  out
}

web_load_demo <- function(name = c("single", "experiments")) {
  name <- match.arg(name)
  base <- system.file("extdata", package = "CuRveR")
  if (name == "single") {
    data <- web_demo_read(file.path(base, "test_plate_2.1.xlsx"))
    layout <- data.frame(well = c(paste0(rep(LETTERS[1:5], each = 3), 1:3)),
      condition = rep(c("Sigmoid", "Diauxie", "Lysis", "Lysis_delayed", "Blank"), each = 3),
      shape = rep(c("sigmoid", "diauxic", "lysis", "lysis"), c(3, 3, 3, 3))[c(1:12, NA, NA, NA)])
    layout$shape[is.na(layout$shape)] <- ""
    correction <- list(mode = "mean", reference = character(), match = "")
  } else {
    dir <- file.path(base, "experiments_2.1")
    files <- file.path(dir, paste0("Exp", 1:3, ".xlsx"))
    labels <- web_plate_label(files)
    data <- dplyr::bind_rows(Map(web_demo_read, files, labels))
    layout <- utils::read.csv(file.path(dir, "plate_layout.csv"), colClasses = "character")
    correction <- list(mode = "timepoint", reference = c("wt_0", "wt_25", "wt_50"), match = "treatment_mM")
  }
  config <- web_read_layout(layout, unique(data$well))
  attr(data, "od_signal") <- "OD"
  attr(data, "fluorescence_signal") <- "GFP"
  attr(data, "preset") <- list(groups = config$groups, blank = config$blank, correction = correction, demo = name)
  data
}

# Units shown next to every variable on plots and selectors. Signals have no
# physical unit in a plate reader, hence "a.u."; time is always in minutes.
web_param_unit <- function(method, parameter, scale = "linear", language = "en") {
  unit <- web_param_unit_en(method, parameter, scale)
  if (identical(language, "fr")) gsub("a.u.", "u.a.", unit, fixed = TRUE) else unit
}

web_param_unit_en <- function(method, parameter, scale = "linear") {
  p <- sub("^phase[0-9]+_", "phase_", parameter)
  rate <- if (identical(scale, "log")) "min⁻¹" else "a.u./min"
  switch(paste(method, p, sep = "::"),
    "Richard::p_max" = , "Richard::p_min" = "a.u.",
    "Richard::r_max" = "a.u./min",
    "Richard::s" = "min",
    "Segmented::phase_start" = , "Segmented::phase_end" = , "Segmented::phase_duration" = ,
    "Segmented::phase_doubling_time" = , "Segmented::phase_halving_time" = "min",
    "Segmented::phase_slope" = , "Segmented::phase_slope_se" = rate,
    "Derivative::max_rate" = , "Derivative::max_decline_rate" = "a.u./min",
    "Derivative::peak_value" = , "Derivative::final_value" = "a.u.",
    "Derivative::drop_from_peak_percent" = "%",
    "Derivative::auc" = "a.u. × min",
    "Derivative::mu_max" = "min⁻¹",
    if (grepl("time", p)) "min" else "")
}

web_param_label <- function(method, parameter, scale = "linear", with_method = TRUE, language = "en") {
  unit <- web_param_unit(method, parameter, scale, language)
  base <- if (with_method) paste(method, "·", parameter) else parameter
  if (nzchar(unit)) paste0(base, " (", unit, ")") else base
}

web_time_label <- function(language = "en") if (identical(language, "fr")) "Temps (min)" else "Time (min)"

web_signal_label <- function(signal = NULL, language = "en", log = FALSE) {
  fr <- identical(language, "fr")
  base <- if (fr) "Signal corrigé" else "Corrected signal"
  if (!is.null(signal) && nzchar(signal)) base <- paste(base, "—", signal)
  paste0(base, if (log) (if (fr) " (u.a., échelle log)" else " (a.u., log scale)") else (if (fr) " (u.a.)" else " (a.u.)"))
}
