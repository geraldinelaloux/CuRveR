# CuRveR 2.1 — technical notes

Audience: people who deploy CuRveR on a server, check its calculations or modify the code. For use, see the [user guide](user-guide-en.md); for installation, see [installation-en.md](installation-en.md).

## Branches and versions

| Branch | Content |
|---|---|
| `CuRveR-2.1-modules` | version 2.1 (package 2.1.0): every module described here |
| `CuRveR-2.0` | stable, frozen version 2.0: bslib interface, Richard model |
| `main` | legacy interface |

`CuRveR::run_curver()` opens the modern interface; `CuRveR::run_curver(legacy = TRUE)` opens the legacy interface, kept unchanged.

## Architecture

| File | Role |
|---|---|
| `R/models.R`, `R/optimizer.R`, `R/fitness.R`, `R/evaluation.R`, `R/utils.R` | historical scientific code, unchanged (Richard model, differential evolution, losses, metrics) |
| `R/web_analysis.R` | data preparation and validation, Richard pipeline (`web_analyze`), scaled engine, plots, table exports |
| `R/web_correction.R` | plates (`plate:well`), blank modes, reference strain, metadata, CSV plate layout |
| `R/web_advanced.R` | segmented regression, model comparison, full pipeline (`web_analyze_advanced`), statistics between conditions |
| `R/web_derivative.R` | smoothing spline and derived parameters |
| `R/web_methods.R` | Methods paragraph generated from the settings |
| `R/web_help.R` | bilingual tooltips, parameter definitions, guide rendering, demo datasets |
| `R/web_modules.R` | Shiny modules Import, Conditions, Time windows |
| `R/web_app.R` | interface layout, Results, Export, computation lifecycle |
| `inst/help/guide-*.md` | guide shown in the Help tab (identical copy of `docs/user-guide-*.md`, checked by tests) |
| `inst/myapp/www/` | CSS, FR/EN translation and tooltips in the browser; `search.js`: app-wide search (Ctrl+F), highlighting through the CSS Custom Highlight API without modifying page text |
| `inst/extdata/` | demo datasets; generators in `data-raw/` |

Computation runs in a separate R process (`callr`), can be cancelled and stops when the session closes. Imported data stay in the session; nothing is kept on disk after it closes.

## Scientific fidelity

**Richard.** P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))). The default engine (`engine = "scaled"`) fits normalised time and amplitude, bounds the slope from medians at observed times, uses differential evolution (GA, population 100, 100 generations) with the LAD loss, then an L-BFGS-B refinement kept only when it improves the objective. Parameters are converted back to data units. The historical engine remains available (`engine = "legacy"`). The fixed seed (42) makes a run reproducible in the same environment without changing the caller’s random state.

**Signal correction.** Windows are applied before correction. Mode `mean` (default): mean of the blanks within their windows, subtracted once — identical to version 2.0 on one plate. Mode `timepoint`: mean of the blanks at each time, linearly interpolated, constant outside the range. Mode `min_curve`: minimum of each curve within its window. With several plates, the blank is computed per plate, falling back on all blanks when a plate has none. The reference strain is subtracted point by point, plate by plate, after blank correction, for signals other than OD; matching by a metadata key is possible; reference conditions are not analysed for these signals.

**Segmented regression.** `segmented` package (Muggeo, 2003), continuous piecewise-linear model, on ln(signal) or on the signal. Breakpoint starts: time quantiles, or user-supplied times; `n.boot = 20` with a fixed seed. In automatic mode, the number of breakpoints minimises the BIC summed over all wells of a signal (BIC = n ln(RSS/n) + ln(n)(2 + 2k + 1)). Measurements ≤ 0 are excluded on log scale.

**Model comparison.** On the same points and in signal units: Gaussian AICc (K = parameters + 1; Richard 4, segments 2 + 2k), R², one-sided runs test on the sign of residuals averaged per time, largest systematic deviation as % of amplitude. Verdict: |ΔAICc| > 10; “structured residuals” warning when runs p < 0.01 and deviation > 5%. Since Richard is fitted with LAD, AICc is a descriptive criterion.

**Derivative.** `stats::smooth.spline` (GCV or imposed `spar`) on each well’s mean per time, evaluated on 200 points. AUC by trapezoids on measurements. µmax = max(y′/y) where the smoothed signal exceeds 2% of its maximum; lag by the tangent to the smoothed initial level (first point when positive).

**Statistics.** Biological level: mean per (condition, plate), n = plates; technical level: n = wells. Student CI, Welch t test, Holm correction, Hedges’ g with correction J = 1 − 3 / (4(n₁ + n₂) − 9), Welch ANOVA and Kruskal–Wallis from three conditions.

## Tests

```r
testthat::test_local(".")
```

- `test-web.R`: preparation, equivalence with the historical pipeline (frozen reference `tests/testthat/fixtures/scientific.rds`, from commit `33a71b3`, seed 42 — never regenerate it to hide a difference), windows, conditions, exports.
- `test-advanced.R`: breakpoints and rates recovered on known curves, automatic selection, model comparison, statistics equal to base R tests, reproducible pipeline and unchanged Richard results.
- `test-correction.R`: blank modes, plates, matched reference strain, plate layout, derivative (rates, µmax, lag, AUC), biological statistics.
- `test-help.R`: bilingual tooltips, FR/EN guides with the same structure and identical to the `docs/` copies, demo datasets, Methods paragraph, definition of every produced parameter.

Browser tests (Node, Playwright, Chromium), with the application running on port 3839:

```r
options(shiny.host = "127.0.0.1", shiny.port = 3839)
shiny::runApp("inst/myapp", launch.browser = FALSE)
```

then `node tests/browser/advanced.cjs`, `experiments.cjs`, `help.cjs`, `search.cjs` (search, English interface without French, units) and `modern.cjs`. Note: in `modern.cjs`, the step with keyboard-entered windows also fails on earlier versions in the development environment; it needs a separate review.

## Demo datasets

`data-raw/test_plate_2.1.R` (seed 2026) and `data-raw/test_experiments_2.1.R` (seed 21) generate the files in `inst/extdata/`, with their true values. The simulated lag is Zwietering’s λ, measured from the asymptotic initial density; the tangent method measures it from the first observed point, hence about +10 min.

## Server deployment

Deploy the package and `inst/myapp` on Shiny Server or Posit Connect, with HTTPS and authentication configured by the host. Plan for WebSockets, upload limits, CPU and memory: each analysis starts an R process (about 30 s to 1 min for 60 wells and two signals). Uploaded files are temporary and private to the session; do not expose the legacy interface’s file picker on a shared server.

## Documentation

`docs/installation-*.pdf` are generated from the Markdown files by `Rscript docs/build-pdfs.R` (headless Chromium through Playwright).
