# Three independent experiments (= 3 biological replicates, one file each) to test
# CuRveR 2.1: multi-plate import, layout metadata, blank modes, reference-strain
# subtraction, smoothed-derivative parameters and biological-level statistics.
# Run from the repository root: Rscript data-raw/test_experiments_2.1.R
#
# Layout (identical on each plate, 3 technical replicates per row):
#   A wt_0   B wt_25   C wt_50   (non-fluorescent parent: autofluorescence only)
#   D gfp_0  E gfp_25  F gfp_50  (GFP reporter)            G Blank (medium)
# Growth on ln scale follows the Zwietering logistic: lag λ, max specific rate µm.
# λ is the Zwietering lag (from the asymptotic initial density). The tangent method
# measures lag from the first observed point, so expect estimates ~10 min longer.
# gfp_onset_min is the midpoint of reporter induction; the visible rise starts earlier.
# Treatment: 25 mM = small effect (lag +15 min), 50 mM = strong effect.
# Blank OD drifts over time and differs between plates; GFP background rises;
# cells autofluoresce (150 a.u. per OD unit): point-by-point blank and reference
# subtraction are needed to recover the true reporter signal.
set.seed(21)
time <- seq(0, 1440, by = 10)
zwietering <- function(t, A, mu, lag) A / (1 + exp(4 * mu / A * (lag - t) + 2))
truth <- data.frame(
  row = LETTERS[1:6],
  condition = c("wt_0", "wt_25", "wt_50", "gfp_0", "gfp_25", "gfp_50"),
  strain = rep(c("wt", "gfp"), each = 3),
  treatment_mM = rep(c(0, 25, 50), 2),
  lag_min = rep(c(120, 135, 210), 2),
  mu_max_per_min = rep(c(.0120, .0115, .0095), 2),
  gfp_onset_min = c(NA, NA, NA, 300, 360, 480))
truth$doubling_time_min <- log(2) / truth$mu_max_per_min
N0 <- .02; A <- log(1 / N0)
out_dir <- "inst/extdata/experiments_2.1"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
for (e in 1:3) {
  # Biological (plate-to-plate) variation, shared by all wells of the plate.
  bio <- list(lag = rnorm(1, 0, 25), mu = rnorm(1, 1, .05), amp = rnorm(1, 1, .04),
              blank = c(.040, .050, .056)[e], onset = rnorm(1, 0, 20))
  od <- data.frame(Time = time); gfp <- data.frame(Time = time)
  blank_od <- bio$blank + .02 * time / 1440                  # slow drift (condensation)
  blank_gfp <- 80 + 25 * time / 1440                          # medium fluorescence rises
  for (i in seq_len(nrow(truth))) for (col in 1:3) {
    well <- paste0(truth$row[i], col)
    lag <- truth$lag_min[i] + bio$lag + rnorm(1, 0, 5)
    mu <- truth$mu_max_per_min[i] * bio$mu * rnorm(1, 1, .01)
    cells <- N0 * exp(zwietering(time, A, mu, lag)) * bio$amp
    od[[well]] <- round(blank_od + cells + rnorm(length(time), 0, .003), 4)
    reporter <- if (truth$strain[i] == "gfp")
      5000 * cells * stats::plogis((time - truth$gfp_onset_min[i] - bio$onset) / 30) else 0
    gfp[[well]] <- round(blank_gfp + 150 * cells + reporter + rnorm(length(time), 0, 15), 1)
  }
  for (col in 1:3) {
    od[[paste0("G", col)]] <- round(blank_od + rnorm(length(time), 0, .002), 4)
    gfp[[paste0("G", col)]] <- round(blank_gfp + rnorm(length(time), 0, 15), 1)
  }
  openxlsx::write.xlsx(list(OD = od, GFP = gfp), file.path(out_dir, paste0("Exp", e, ".xlsx")), overwrite = TRUE)
}
layout <- data.frame(well = c(paste0(rep(LETTERS[1:6], each = 3), 1:3), paste0("G", 1:3)),
  condition = c(rep(truth$condition, each = 3), rep("Blank", 3)),
  strain = c(rep(truth$strain, each = 3), rep("", 3)),
  treatment_mM = c(rep(truth$treatment_mM, each = 3), rep("", 3)))
write.csv(layout, file.path(out_dir, "plate_layout.csv"), row.names = FALSE)
write.csv(truth, file.path(out_dir, "truth.csv"), row.names = FALSE)
