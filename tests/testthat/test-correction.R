plate_data <- function() {
  t <- seq(0, 100, 10)
  rows <- list()
  for (p in c("P1", "P2")) {
    offset <- if (p == "P1") 0 else .1
    add <- function(well, v) rows[[length(rows) + 1L]] <<- data.frame(Time = t, signal = "OD", well = paste0(p, ":", well), value = v)
    add("A1", .2 + .01 * t + offset); add("A2", .21 + .01 * t + offset)
    add("B1", .05 + .001 * t + offset); add("B2", .05 + .001 * t + offset)  # drifting blank
  }
  dplyr::bind_rows(rows)
}

test_that("plate helpers and multi-plate default groups follow positions", {
  expect_equal(CuRveR:::web_well_plate(c("Exp1:A1", "A2")), c("Exp1", "Plate 1"))
  expect_equal(CuRveR:::web_well_position(c("Exp1:A1", "A2")), c("A1", "A2"))
  expect_equal(CuRveR:::web_plate_label(c("a/Exp 1.xlsx", "Exp 1.csv", "b:c.xlsx")), c("Exp_1", "Exp_1_1", "b_c"))
  g <- CuRveR:::web_default_conditions(c("E1:A1", "E1:A2", "E1:A3", "E2:A1", "E2:A2", "E2:A3", "E2:B1"), 3L)
  expect_equal(names(g), c("A1-A3", "B1"))
  expect_setequal(g[["A1-A3"]]$replicates, c("E1:A1", "E1:A2", "E1:A3", "E2:A1", "E2:A2", "E2:A3"))
  expect_equal(names(CuRveR:::web_default_conditions(c("A1", "A2", "A3", "A4"), 3L)), c("A1-A3", "A4"))
})

test_that("blank modes: historical mean, point by point and per-curve minimum, plate by plate", {
  d <- plate_data(); blanks <- c("P1:B1", "P1:B2", "P2:B1", "P2:B2")
  m <- CuRveR:::web_subtract_blank(d, d, blanks, "mean")
  a1 <- m[m$well == "P1:A1", ]
  expect_equal(a1$value, .2 + .01 * a1$Time - mean(.05 + .001 * seq(0, 100, 10)))
  expect_equal(m$value[m$well == "P2:A1"], a1$value)  # each plate uses its own blank
  tp <- CuRveR:::web_subtract_blank(d, d, blanks, "timepoint")
  expect_equal(tp$value[tp$well == "P2:A1"], .15 + .009 * seq(0, 100, 10))
  mc <- CuRveR:::web_subtract_blank(d, d, character(), "min_curve")
  expect_equal(mc$value[mc$well == "P1:A2"], .01 * seq(0, 100, 10))
  expect_equal(CuRveR:::web_subtract_blank(d, d, blanks, "none"), d)
  expect_error(CuRveR:::web_subtract_blank(d, d, blanks, "other"), "Unknown")
  expect_error(CuRveR:::web_subtract_blank(d, d[d$well == "P1:A1", ], "P1:B1", "mean"), "No blank")
  # interpolation between blank time points, constant outside
  b <- data.frame(Time = c(0, 10), value = c(1, 3))
  expect_equal(CuRveR:::web_time_curve(b, c(-5, 5, 20)), c(1, 2, 3))
  # a plate without its own blank falls back on all blank wells
  lone <- CuRveR:::web_subtract_blank(d, d, c("P1:B1", "P1:B2"), "mean")
  expect_equal(lone$value[lone$well == "P2:A1"], .3 + .01 * seq(0, 100, 10) - mean(.05 + .001 * seq(0, 100, 10)))
})

test_that("default correction reproduces the historical analysis exactly", {
  t <- seq(0, 24, length.out = 25)
  d <- CuRveR:::web_prepare(data.frame(Time = t, A1 = .1 + .9 / (1 + exp(-.5 * (t - 12))), B1 = .05 + t / 1000), "Time", c("A1", "B1"), "OD")
  cond <- list(C = list(replicates = "A1", blanks = "B1"))
  w <- data.frame(signal = "OD", well = c("A1", "B1"), left = 0, right = 24)
  a <- CuRveR:::web_analyze(d, cond, w)
  b <- CuRveR:::web_analyze(d, cond, w, correction = list(mode = "mean"))
  expect_equal(a$parameters, b$parameters)
  expect_equal(a$data$value, d$value[d$well == "A1"] - mean(d$value[d$well == "B1"]))
  attr(cond, "correction") <- list(mode = "timepoint")
  tp <- CuRveR:::web_analyze(d, cond, w)
  expect_equal(tp$data$value, d$value[d$well == "A1"] - d$value[d$well == "B1"])
  expect_equal(tp$settings$correction$mode, "timepoint")
})

test_that("reference strain is subtracted point by point, matched by metadata, and excluded", {
  t <- seq(0, 200, 10); od <- .05 + .5 / (1 + exp(-.05 * (t - 100)))
  mk <- function(well, signal, v) data.frame(Time = t, signal = signal, well = well, value = v)
  d <- dplyr::bind_rows(
    mk("A1", "OD", od), mk("B1", "OD", od), mk("C1", "OD", od * .8), mk("D1", "OD", od * .8),
    mk("A1", "GFP", 100 * od), mk("C1", "GFP", 100 * od * .8),                      # wt: autofluorescence
    mk("B1", "GFP", 100 * od + 1000 * od), mk("D1", "GFP", 100 * od * .8 + 500 * od))  # reporters
  attr(d, "od_signal") <- "OD"
  cond <- list(wt_0 = list(replicates = "A1", blanks = character(), metadata = list(dose = "0")),
               gfp_0 = list(replicates = "B1", blanks = character(), metadata = list(dose = "0")),
               wt_5 = list(replicates = "C1", blanks = character(), metadata = list(dose = "5")),
               gfp_5 = list(replicates = "D1", blanks = character(), metadata = list(dose = "5")))
  w <- unique(d[c("signal", "well")]); w$left <- 0; w$right <- 200
  attr(cond, "correction") <- list(mode = "none", reference = c("wt_0", "wt_5"), match = "dose")
  r <- CuRveR:::web_analyze(d, cond, w)
  gfp <- r$data[r$data$signal == "GFP", ]
  expect_setequal(unique(gfp$condition), c("gfp_0", "gfp_5"))      # references not fitted on GFP
  expect_setequal(unique(r$data$condition[r$data$signal == "OD"]), names(cond))
  expect_equal(gfp$value[gfp$condition == "gfp_0"], 1000 * od, tolerance = 1e-10)
  expect_equal(gfp$value[gfp$condition == "gfp_5"], 500 * od, tolerance = 1e-10)
  expect_equal(CuRveR:::web_reference_wells(cond, "gfp_5", c("wt_0", "wt_5"), "dose"), "C1")
  expect_error(CuRveR:::web_reference_wells(cond, "gfp_5", "wt_0", "dose"), "No reference")
  expect_match(CuRveR:::web_correction_text(list(mode = "timepoint", reference = "wt_0", match = "dose"), "fr"), "Point par point|point par point")
})

test_that("metadata text and plate layouts become conditions", {
  m <- CuRveR:::web_parse_metadata(" strain = wt ; dose=25 ")
  expect_equal(m, list(strain = "wt", dose = "25"))
  expect_equal(CuRveR:::web_format_metadata(m), "strain=wt; dose=25")
  expect_equal(CuRveR:::web_parse_metadata(""), list())
  expect_error(CuRveR:::web_parse_metadata("strain"), "key=value")
  wells <- c("E1:A1", "E1:A2", "E1:B1", "E2:A1", "E2:A2", "E2:B1")
  layout <- data.frame(Well = c("A1", "A2", "B1"), Condition = c("wt", "wt", "Blank"), strain = c("wt", "wt", ""))
  l <- CuRveR:::web_read_layout(layout, wells)
  expect_equal(l$blank, "Blank")
  expect_setequal(l$groups$wt$replicates, c("E1:A1", "E1:A2", "E2:A1", "E2:A2"))
  expect_equal(l$groups$wt$metadata, list(strain = "wt"))
  only_e2 <- CuRveR:::web_read_layout(data.frame(well = "A1", condition = "x", plate = "E2"), wells)
  expect_equal(only_e2$groups$x$replicates, "E2:A1")
  expect_error(CuRveR:::web_read_layout(data.frame(well = c("A1", "A2"), condition = "x", dose = c("1", "2")), wells), "conflicting")
  expect_error(CuRveR:::web_read_layout(data.frame(well = "A1"), wells), "condition")
  tpl <- CuRveR:::web_layout_template(l$groups, wells)
  expect_equal(tpl$well, c("A1", "A2", "B1"))
  expect_equal(tpl$condition, c("wt", "wt", "Blank"))
  expect_true("strain" %in% names(tpl))
  meta <- CuRveR:::web_metadata_table(l$groups)
  expect_equal(meta$strain, c("wt", NA))
  e <- CuRveR:::web_edit_group(l$groups, "wt", "wt2", c("E1:A1"), "", wells, list(dose = "3"))
  expect_equal(e$groups$wt2$metadata, list(dose = "3"))
})

test_that("smoothed derivative recovers rates, timing, lag and AUC", {
  t <- seq(0, 600, 5)
  y <- .1 + .9 / (1 + exp(-.02 * (t - 300)))
  f <- CuRveR:::web_fit_derivative(t, y)
  expect_equal(unname(f$params["max_rate"]), .9 * .02 / 4, tolerance = .01)
  expect_equal(unname(f$params["time_max_rate"]), 300, tolerance = .01)
  expect_equal(unname(f$params["auc"]), sum(diff(t) * (head(y, -1) + tail(y, -1)) / 2))
  expect_false("mu_max" %in% names(f$params))
  # Exponential phase: specific rate = 0.01/min, doubling time = ln 2 / 0.01
  e <- .01 * exp(.01 * t)
  g <- CuRveR:::web_fit_derivative(t, e, log_scale = TRUE)
  expect_equal(unname(g$params["mu_max"]), .01, tolerance = .02)
  expect_equal(unname(g$params["doubling_time"]), log(2) / .01, tolerance = .02)
  # Zwietering curve: tangent lag = lambda + ln(y(0)/N0) / mu (observed initial level)
  z <- function(t, A, mu, lag) A / (1 + exp(4 * mu / A * (lag - t) + 2))
  tt <- seq(0, 1440, 10); A <- log(50); yz <- .02 * exp(z(tt, A, .012, 120))
  h <- CuRveR:::web_fit_derivative(tt, yz, log_scale = TRUE)
  expect_equal(unname(h$params["lag_time"]), 120 + z(0, A, .012, 120) / .012, tolerance = .02)
  # Lysis curve: peak and drop from peak
  lys <- .5 * (1 - .9 / (1 + exp(-.03 * (t - 300))))
  k <- CuRveR:::web_fit_derivative(t, lys)
  expect_lt(unname(k$params["max_decline_rate"]), 0)
  expect_equal(unname(k$params["time_max_decline"]), 300, tolerance = .02)
  expect_gt(unname(k$params["drop_from_peak_percent"]), 85)
  expect_error(CuRveR:::web_fit_derivative(1:4, 1:4), "five")
  expect_error(CuRveR:::web_spar("x"), "Smoothing")
  expect_equal(CuRveR:::web_spar("0.7"), .7)
})

test_that("biological statistics average wells per experiment before testing", {
  w <- data.frame(signal = "OD", method = "Derivative", parameter = "lag_time",
    well = paste0(rep(c("E1", "E2", "E3"), each = 4), ":", rep(c("A1", "A2", "B1", "B2"), 3)),
    condition = rep(c("ctrl", "ctrl", "trt", "trt"), 3),
    value = c(100, 102, 120, 122, 110, 112, 125, 127, 90, 92, 118, 120))
  b <- CuRveR:::web_parameter_stats(w, "OD", "Derivative", "lag_time", "ctrl")
  expect_equal(b$replicates, "biological")
  expect_equal(b$summary$n, c(3, 3)); expect_equal(b$summary$n_wells, c(6, 6))
  ctrl <- c(101, 111, 91); trt <- c(121, 126, 119)
  expect_equal(b$tests$p_value, stats::t.test(trt, ctrl)$p.value)
  tech <- CuRveR:::web_parameter_stats(w, "OD", "Derivative", "lag_time", "ctrl", replicates = "technical")
  expect_equal(tech$summary$n, c(6, 6))
  expect_lt(tech$tests$p_value, b$tests$p_value)   # pseudo-replication inflates significance
  meta <- data.frame(condition = c("ctrl", "trt"), dose = c("0", "5"))
  expect_silent(ggplot2::ggplot_build(CuRveR:::web_stats_plot(b, "fr", meta, "dose")))
})

test_that("conditions panel exposes correction, reference, metadata and layout controls", {
  ui <- as.character(CuRveR:::modern_ui())
  for (id in c('id="conditions-blank_mode"', 'id="conditions-reference"', 'id="conditions-match"', 'id="conditions-meta"',
               'id="conditions-layout"', 'id="conditions-layout_template"', 'id="import-multi"', 'value="derivative"',
               'id="stat_level"', 'id="stat_facet"', 'id="deriv_smooth"', 'id="derivative_export"'))
    expect_match(ui, id, fixed = TRUE)
})
