# CuRveR 2.1 — draft "Methods" section generated from the settings actually used.
# The text describes what was run; the user must still check it and add the
# biological context (strains, media, instrument, temperature).

web_methods_text <- function(result, language = "en", stats = list(level = "auto", reference = NULL, mode = "reference")) {
  fr <- identical(language, "fr")
  s <- result$settings
  d <- result$data
  num <- function(x, digits = 3) format(signif(x, digits), big.mark = if (fr) " " else ",", decimal.mark = if (fr) "," else ".", trim = TRUE)
  wells_all <- unique(d$well)
  plates <- unique(web_well_plate(wells_all))
  signals <- unique(d$signal)
  conds <- unique(d$condition)
  per_cond <- vapply(conds, function(cn) length(unique(d$well[d$condition == cn])), 1L)
  times <- sort(unique(d$Time))
  step <- if (length(times) > 1) stats::median(diff(times)) else NA_real_
  w <- s$windows
  full <- !is.null(w) && nrow(w) && all(w$left <= min(times) + 1e-9) && all(w$right >= max(times) - 1e-9)
  corr <- web_correction_settings(s$correction)
  seg <- s$segments
  sel <- result$segments$selection
  k_text <- if (!is.null(seg) && identical(seg$mode, "auto") && !is.null(sel) && nrow(sel)) {
    chosen <- vapply(split(sel, sel$signal), function(x) x$breakpoints[which.min(x$total_BIC)], 1)
    paste(paste0(names(chosen), ": ", chosen), collapse = ", ")
  } else NULL
  level <- stats$level %||% "auto"
  if (level == "auto") level <- if (length(plates) >= 2) "biological" else "technical"
  pkg <- function(p) tryCatch(as.character(utils::packageVersion(p)), error = function(e) "?")

  if (fr) {
    p <- list()
    p$data <- paste0("Les cinétiques ont été analysées avec CuRveR ", s$package, " (Remy, Lamot, Santin et al., 2022) sous ", s$R, ". ",
      length(signals), " signal(aux) (", paste(signals, collapse = ", "), ") ont été mesurés ",
      if (!is.na(step)) paste0("toutes les ", num(step), " min ") else "", "pendant ", num(max(times) - min(times)), " min, sur ",
      length(wells_all), " puits", if (length(plates) > 1) paste0(" répartis dans ", length(plates), " expériences indépendantes (", paste(plates, collapse = ", "), ")") else "",
      ". Les ", length(conds), " conditions comptaient ", paste(unique(range(per_cond)), collapse = " à "), " puits chacune",
      if (length(plates) > 1) " (réplicats techniques au sein de chaque expérience)" else " (réplicats techniques d’une même plaque)", ". ",
      if (full) "La totalité de la cinétique a été utilisée." else "Des fenêtres temporelles ont été définies par puits et par signal ; seules les mesures comprises dans ces fenêtres ont été utilisées.")
    p$blank <- paste0(switch(corr$mode,
      mean = "Le signal a été corrigé en soustrayant la moyenne des puits de milieu seul (blanc) dans leurs fenêtres, séparément pour chaque signal",
      timepoint = "Le signal a été corrigé point par point en soustrayant, à chaque temps, la moyenne des puits de milieu seul (blanc), séparément pour chaque signal",
      min_curve = "Le signal de chaque puits a été corrigé en soustrayant sa propre valeur minimale dans sa fenêtre",
      none = "Aucune correction de blanc n’a été appliquée"),
      if (corr$mode %in% c("mean", "timepoint") && length(plates) > 1) " et pour chaque expérience" else "", ". ",
      if (length(corr$reference)) paste0("Pour ", paste(corr$reference_signals, collapse = ", "), ", le signal de la souche de référence (",
        paste(corr$reference, collapse = ", "), "), corrigé du blanc, a ensuite été soustrait point par point",
        if (nzchar(corr$match)) paste0(" en appariant les conditions par ", corr$match) else "", ". ") else "")
    p$richard <- paste0("Pour chaque condition, le modèle de Richards à quatre paramètres, P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))), ",
      "a été ajusté sur l’ensemble des réplicats en minimisant ", switch(s$loss, LAD = "la somme des écarts absolus (LAD)", OLS = "la somme des carrés des écarts", paste("la fonction de coût", s$loss)),
      " par évolution différentielle (package GA ", pkg("GA"), ", population 100, 100 générations, graine ", s$seed, ") sur temps et amplitude normalisés, suivie d’un raffinement borné L-BFGS-B conservé seulement s’il améliore l’objectif. ",
      "p_max et p_min sont les asymptotes, r_max la pente maximale (unités du signal par min) et s le temps de cette pente maximale.",
      if (isTRUE(s$per_well_richard)) " Le même ajustement a été réalisé puits par puits pour les statistiques." else "")
    p$seg <- if (!is.null(seg)) paste0("Une régression linéaire par morceaux continue (package segmented ", pkg("segmented"), "; Muggeo, 2003) a été ajustée ",
      "sur ", paste(vapply(names(seg$scales), function(n) paste0(if (seg$scales[[n]] == "log") "ln(" else "", n, if (seg$scales[[n]] == "log") ")" else ""), ""), collapse = ", "),
      ", puits par puits et par condition. ", switch(seg$mode,
        auto = paste0("Le nombre de points de rupture (0 à ", seg$max_breaks, ") a été choisi par signal en minimisant le BIC sommé sur tous les puits", if (!is.null(k_text)) paste0(" (", k_text, ")") else "", "."),
        fixed = paste0(seg$breaks, " point(s) de rupture ont été imposés."),
        guided = paste0("Les points de rupture ont été initialisés à ", paste(num(seg$guesses), collapse = ", "), " min.")),
      " En échelle logarithmique, la pente de chaque phase est le taux spécifique (min⁻¹) et le temps de doublement vaut ln 2 / pente.",
      " Les mesures ≤ 0 ont été exclues en échelle logarithmique.") else NULL
    p$cmp <- if (!is.null(result$comparison)) paste0("Les modèles de Richards et segmenté ont été comparés par condition, sur les mêmes points et en unités du signal, par l’AICc gaussien ",
      "(|ΔAICc| > 10 considéré comme décisif), le R² et un test des runs de Wald–Wolfowitz sur le signe des résidus moyens par temps ; ",
      "les résidus ont été jugés structurés si p < 0,01 et si l’écart systématique maximal dépassait 5 % de l’amplitude du signal.") else NULL
    p$deriv <- if (!is.null(s$derivative)) paste0("Une spline de lissage (stats::smooth.spline, ", if (identical(s$derivative$smoothing, "auto")) "paramètre choisi par validation croisée généralisée" else paste0("spar = ", s$derivative$smoothing),
      ") a été ajustée sur chaque puits ; sa dérivée première a fourni les vitesses maximales de hausse et de baisse et leurs temps, l’aire sous la courbe a été calculée par la méthode des trapèzes. ",
      "Pour l’OD, le taux spécifique maximal µmax = max(d ln OD / dt) a été calculé là où le signal lissé dépassait 2 % de son maximum, le temps de doublement comme ln 2 / µmax ",
      "et le temps de latence par la méthode de la tangente (intersection de la tangente au point de µmax avec le niveau initial).") else NULL
    p$stats <- paste0("Les paramètres ont été comparés entre conditions ", if (level == "biological") "au niveau biologique : les puits de chaque expérience ont d’abord été moyennés (n = nombre d’expériences)" else "au niveau des puits (n = nombre de puits, réplicats techniques)",
      ". Les moyennes sont données avec leur intervalle de confiance à 95 % (loi de Student). ",
      if (identical(stats$mode, "pairwise")) "Toutes les paires de conditions ont été comparées" else paste0("Chaque condition a été comparée à la référence", if (!is.null(stats$reference)) paste0(" (", stats$reference, ")") else ""),
      " par un test t de Welch, avec correction de Holm pour les comparaisons multiples ; la taille d’effet est le g de Hedges. ",
      "Avec au moins trois conditions, une ANOVA de Welch et un test de Kruskal–Wallis ont servi de tests globaux.",
      if (level == "technical") " Ces tests décrivent la variabilité technique et ne garantissent pas la reproductibilité biologique." else "")
    refs <- c("Remy O., Lamot T., Santin Y. et al. (2022). STAR Protocols. https://www.sciencedirect.com/science/article/pii/S2666166721008108",
      "Muggeo V.M.R. (2003). Estimating regression models with unknown break-points. Statistics in Medicine 22, 3055–3071.",
      "Scrucca L. (2013). GA: A package for genetic algorithms in R. Journal of Statistical Software 53(4), 1–37.")
    title <- "Méthodes — analyse des cinétiques"; ref_title <- "Références"
    note <- "Texte généré automatiquement à partir des réglages de l’analyse : à relire et compléter (souches, milieu, appareil, température, volumes)."
  } else {
    p <- list()
    p$data <- paste0("Kinetics were analysed with CuRveR ", s$package, " (Remy, Lamot, Santin et al., 2022) in ", s$R, ". ",
      length(signals), " signal(s) (", paste(signals, collapse = ", "), ") were recorded ",
      if (!is.na(step)) paste0("every ", num(step), " min ") else "", "for ", num(max(times) - min(times)), " min in ",
      length(wells_all), " wells", if (length(plates) > 1) paste0(" from ", length(plates), " independent experiments (", paste(plates, collapse = ", "), ")") else "",
      ". The ", length(conds), " conditions comprised ", paste(unique(range(per_cond)), collapse = " to "), " wells each",
      if (length(plates) > 1) " (technical replicates within each experiment)" else " (technical replicates on one plate)", ". ",
      if (full) "The whole time course was used." else "Time windows were set per well and signal; only measurements within these windows were used.")
    p$blank <- paste0(switch(corr$mode,
      mean = "Signals were corrected by subtracting the mean of medium-only (blank) wells within their windows, separately for each signal",
      timepoint = "Signals were corrected point by point by subtracting, at each time, the mean of medium-only (blank) wells, separately for each signal",
      min_curve = "Each well was corrected by subtracting its own minimum within its window",
      none = "No blank correction was applied"),
      if (corr$mode %in% c("mean", "timepoint") && length(plates) > 1) " and for each experiment" else "", ". ",
      if (length(corr$reference)) paste0("For ", paste(corr$reference_signals, collapse = ", "), ", the blank-corrected signal of the reference strain (",
        paste(corr$reference, collapse = ", "), ") was then subtracted point by point",
        if (nzchar(corr$match)) paste0(", matching conditions by ", corr$match) else "", ". ") else "")
    p$richard <- paste0("For each condition, the four-parameter Richards model, P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))), ",
      "was fitted to all replicates by minimising ", switch(s$loss, LAD = "the sum of absolute deviations (LAD)", OLS = "the sum of squared deviations", paste("the", s$loss, "loss")),
      " with differential evolution (GA package ", pkg("GA"), ", population 100, 100 generations, seed ", s$seed, ") on normalised time and amplitude, followed by a bounded L-BFGS-B refinement kept only when it improved the objective. ",
      "p_max and p_min are the asymptotes, r_max the maximal slope (signal units per min) and s the time of that maximal slope.",
      if (isTRUE(s$per_well_richard)) " The same fit was performed well by well for statistics." else "")
    p$seg <- if (!is.null(seg)) paste0("A continuous piecewise-linear regression (segmented package ", pkg("segmented"), "; Muggeo, 2003) was fitted ",
      "to ", paste(vapply(names(seg$scales), function(n) paste0(if (seg$scales[[n]] == "log") "ln(" else "", n, if (seg$scales[[n]] == "log") ")" else ""), ""), collapse = ", "),
      ", per well and per condition. ", switch(seg$mode,
        auto = paste0("The number of breakpoints (0 to ", seg$max_breaks, ") was chosen per signal by minimising the BIC summed over all wells", if (!is.null(k_text)) paste0(" (", k_text, ")") else "", "."),
        fixed = paste0(seg$breaks, " breakpoint(s) were imposed."),
        guided = paste0("Breakpoints were initialised at ", paste(num(seg$guesses), collapse = ", "), " min.")),
      " On log scale, the slope of each phase is the specific rate (min⁻¹) and the doubling time is ln 2 / slope.",
      " Measurements ≤ 0 were excluded on log scale.") else NULL
    p$cmp <- if (!is.null(result$comparison)) paste0("Richards and segmented models were compared per condition, on the same points and in signal units, using the Gaussian AICc ",
      "(|ΔAICc| > 10 considered decisive), R² and a Wald–Wolfowitz runs test on the sign of mean residuals per time point; ",
      "residuals were considered structured when p < 0.01 and the largest systematic deviation exceeded 5% of the signal amplitude.") else NULL
    p$deriv <- if (!is.null(s$derivative)) paste0("A smoothing spline (stats::smooth.spline, ", if (identical(s$derivative$smoothing, "auto")) "smoothing chosen by generalised cross-validation" else paste0("spar = ", s$derivative$smoothing),
      ") was fitted to each well; its first derivative gave the maximal rates of increase and decrease and their times, and the area under the curve was computed with the trapezoidal rule. ",
      "For OD, the maximal specific rate µmax = max(d ln OD / dt) was computed where the smoothed signal exceeded 2% of its maximum, the doubling time as ln 2 / µmax ",
      "and the lag time by the tangent method (intersection of the tangent at µmax with the initial level).") else NULL
    p$stats <- paste0("Parameters were compared between conditions ", if (level == "biological") "at the biological level: wells of each experiment were first averaged (n = number of experiments)" else "at the well level (n = number of wells, technical replicates)",
      ". Means are reported with their 95% confidence interval (Student). ",
      if (identical(stats$mode, "pairwise")) "All pairs of conditions were compared" else paste0("Each condition was compared with the reference", if (!is.null(stats$reference)) paste0(" (", stats$reference, ")") else ""),
      " using Welch’s t test with Holm correction for multiple comparisons; effect size is Hedges’ g. ",
      "With three or more conditions, Welch’s ANOVA and a Kruskal–Wallis test were used as global tests.",
      if (level == "technical") " These tests describe technical variability and do not establish biological reproducibility." else "")
    refs <- c("Remy O., Lamot T., Santin Y. et al. (2022). STAR Protocols. https://www.sciencedirect.com/science/article/pii/S2666166721008108",
      "Muggeo V.M.R. (2003). Estimating regression models with unknown break-points. Statistics in Medicine 22, 3055–3071.",
      "Scrucca L. (2013). GA: A package for genetic algorithms in R. Journal of Statistical Software 53(4), 1–37.")
    title <- "Methods — kinetic analysis"; ref_title <- "References"
    note <- "Generated automatically from the analysis settings: check it and add the biological context (strains, medium, instrument, temperature, volumes)."
  }
  list(title = title, note = note, paragraphs = Filter(Negate(is.null), p), references = refs, reference_title = ref_title)
}

web_methods_markdown <- function(methods) {
  paste0("# ", methods$title, "\n\n> ", methods$note, "\n\n",
    paste(unlist(methods$paragraphs), collapse = "\n\n"), "\n\n## ", methods$reference_title, "\n\n",
    paste0("- ", methods$references, collapse = "\n"), "\n")
}

web_methods_ui <- function(methods) {
  shiny::tags$article(class = "methods-preview",
    shiny::h3(methods$title), shiny::p(class = "methods-note", methods$note),
    lapply(unlist(methods$paragraphs), shiny::p),
    shiny::h4(methods$reference_title), shiny::tags$ul(lapply(methods$references, shiny::tags$li)))
}
