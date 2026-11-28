# CuRveR 2.1 user guide

CuRveR turns microplate kinetics (OD, fluorescence, luminescence) into numerical parameters and statistical comparisons. It was designed for *Bdellovibrio bacteriovorus* predation curves, but applies to any growth, lysis or expression curve. This guide explains **what to use depending on your data** and **what each choice changes in the results**. Hover over the small **?** marks in the application for a short explanation of each option.

## Quick start

1. **Import**: load your file (or a demo dataset), choose the OD sheet, optionally a fluorescence sheet, and the time column. Click *Import data*.
2. **Overview**: check each well. Remove an aberrant well (bubble, contamination) in Conditions.
3. **Conditions**: check the replicate groups, select the **blank** group and choose the **correction mode**.
4. **Time windows**: the whole time course is used by default. Narrow it if the beginning or the end contains artefacts.
5. **Results**: click *Run analysis*. First read the orange **banner**, if any (unsuitable model), then explore the views.
6. **Export**: download the tables and the **Methods paragraph**, to be checked.

To discover the tool without your own data, use **Import → Demo datasets** and follow the *Guided tours* section below.

**Search.** The **Search** button at the top right (or **Ctrl+F**, **⌘F** on Mac) looks for a word in every tab at once, including this help, collapsed sections and the “?” tooltips, ignoring case and accents. Arrows to browse, Enter to open the result (the tab opens and the word is highlighted), Esc to close. A second Ctrl+F opens the browser’s usual search.

**Units.** Time is always in minutes. A plate reader gives the signal no physical unit: plots and selectors show it in **a.u.** (arbitrary units), slopes in a.u./min and specific rates in min⁻¹, e.g. `Richard · s (min)`.

## Which analysis for which data?

CuRveR always computes everything; the choice is **which parameters to read and test**.

| Your curves | Preferred method | Key parameters |
|---|---|---|
| A single clean sigmoid (growth to a plateau, or complete lysis) | **Richard** | r_max (rate), s (timing), p_max / p_min (levels) |
| Several phases: diauxie, growth then lysis, lysis then regrowth, death phase | **Segments** | start of each phase (phaseN_start), slope (phaseN_slope), doubling or halving time |
| Any shape, robust descriptors without a shape assumption | **Derivative** | mu_max, doubling_time, lag_time (OD); max_rate, max_decline_rate, time_peak, drop_from_peak_percent, auc |
| *Bdellovibrio* predation (prey peak then collapse) | **Segments** and **Derivative** | time_peak, time_max_decline, max_decline_rate, drop_from_peak_percent, start of the lysis phase |
| Fluorescent reporter (gene expression) | **Segments** on linear scale, **Derivative** | onset of expression (phase2_start), production rate (slope, max_rate) |
| You do not know | Run everything and read the **model comparison** | — |

Simple rules:

- If the orange banner flags a condition, **do not use the Richard parameters** for it: the sigmoid does not describe the curve.
- To compare **growth rates** between strains reaching different densities, prefer the **specific rate** (mu_max, slopes on log scale) over r_max or max_rate, which depend on amplitude.
- **AUC** summarises everything in one number but does not tell *what* changes: very different curves can share the same AUC.

## Importing data

**Formats.** Excel (.xlsx/.xls), CSV (comma, decimal point) or TSV. One time column, one column per well named as on the plate (A1 … H12). Other columns (temperature) are ignored.

**Time.** Excel dates/times are converted to minutes elapsed since the first reading. In a CSV, time must already be in **minutes**: every rate is expressed *per minute*. If your time is in hours, slopes will be 60 times too large.

**Second signal.** Choose a second sheet (fluorescence, luminescence) measured in the same wells. It is analysed on a linear scale by default and can receive reference-strain subtraction.

**Several experiments.** Upload all files together and tick *Import all uploaded files as independent experiments*. Each file becomes a plate; its wells are named `file:well` (e.g. `Exp2:C3`). Files must share the time column and sheet names. **What this implies:** the same positions on every plate form one condition, the blank is computed plate by plate, and statistics move to the **biological level** (n = number of experiments).

## Conditions, blank and reference

**Replicate groups.** Adjacent wells of a row are grouped by 3, 4 or 6. Rename groups, remove an aberrant well or move it; a well can belong to one group only.

**Metadata.** Each condition can carry `key=value` information separated by `;` (e.g. `strain=wt; dose_mM=25`). It is used to match the reference strain and to split plots into panels, and it is joined to the exports.

**Plate layout (CSV).** Faster for a large plate: `well` and `condition` columns, optional `plate` column, any other column becomes metadata. Without `plate`, a position applies to every experiment. A condition named `Blank` becomes the blank. Download the template to start from the current configuration.

**Blank correction — which one?**

| Mode | What it does | When to use it | Consequence |
|---|---|---|---|
| Blank mean (historical) | subtracts one value: the mean of the blanks within their windows | stable blank | identical to CuRveR 2.0; a drifting blank biases the start or end of curves |
| Point by point | subtracts, at each time, the mean of the blanks at that time | drifting blank (condensation, evaporation, medium fluorescence) | corrects the drift; adds blank noise to every point (use ≥ 3 blanks) |
| Minimum of each curve | shifts each curve to 0 at its minimum | no blank well | initial level ≈ 0: lag and mu_max become unstable; acceptable for slopes and timings |
| None | raw measurements | data already corrected | levels (p_min, peak_value) include the background |

A **negative** corrected value means the measurement is below the blank: check the blank rather than truncating the data. These values stay in the calculations.

**Reference strain (fluorescence).** To measure reporter expression, cell **autofluorescence**, which rises with density, must be removed. Select the non-fluorescent strain (often the parent) as reference: its blank-corrected mean curve is subtracted **point by point** from signals other than OD, plate by plate. With *Match reference by* (e.g. dose), each condition uses the reference with the same dose — essential when the treatment also changes the reference’s growth. The reference is no longer analysed for these signals, but is still analysed for OD.

## Time windows

Only measurements between *Start* and *End* are used for fitting **and** for the blank. Set one window per well and signal, or tick the box to apply it everywhere. Narrow the window to exclude an early artefact (condensation) or a late regrowth you are not studying. **Caution:** a window that is too short no longer contains enough phases for segments (at least 5 distinct times, more with breakpoints).

## The three analysis methods

### Richard (four-parameter sigmoid)

P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))). Fitted per condition on all replicates, by differential evolution then refinement, with an **LAD** loss (absolute deviations) that is robust to outliers. **Strengths:** four parameters easy to compare, very stable on sigmoids. **Limits:** a single transition; on a multiphasic curve it produces a misleading average. The option *Also fit Richard well by well* is needed to test r_max, s, p_max or p_min between conditions; it makes the run longer.

### Segmented regression (phases)

The curve is split into joined straight segments. On **log scale** (OD), a straight line is exponential growth or decay: the slope is the **specific rate** (min⁻¹) and gives a doubling or halving time. On **linear scale** (fluorescence), the slope is in signal units per minute.

- **Automatic (BIC)**: CuRveR tests 0 to *maximum* breakpoints and keeps the number minimising the BIC **summed over all wells of the signal**. All conditions therefore have the same number of phases and their parameters are comparable. Choose a realistic maximum (2 for growth + plateau or growth + lysis).
- **Fixed number**: when you know how many phases to expect.
- **Guided**: give approximate times (min) of the changes; useful when automatic mode misplaces a breakpoint.

**Limits:** joints are sharp whereas biology is gradual; a *phase start* is where the regime changes, often slightly before the visually obvious moment. On log scale, measurements ≤ 0 are excluded (their number is reported).

### Smoothed derivative (model-free)

Each well is smoothed with a spline, then differentiated. **No shape is imposed**, which suits atypical curves. Parameters: steepest rise and steepest decline with their times, peak, drop from peak, AUC; for OD, mu_max, doubling time and lag (tangent method).

- **Automatic smoothing** (cross-validation): a good starting point.
- **Light**: follows details, but maximal rates are inflated by noise.
- **Strong**: stable derivatives, but rate peaks are flattened and shifted.

Check the smoothing with *Derivative → Smoothed signal*. The lag is measured from the **first observed point**: it therefore depends on the blank correction (avoid *Minimum of each curve*) and on the inoculum.

## Comparing models

For each condition, Richard and segments are evaluated **on the same points, in signal units**:

- **ΔAICc = AICc(Richard) − AICc(segments)**: > 10, segments describe the curve clearly better; < −10, Richard is better; in between, they are equivalent (then prefer the simpler, Richard).
- **Runs test**: when residuals keep the same sign for long stretches, the model misses a phase. Residuals are called structured when this test is significant (p < 0.01) **and** the systematic deviation exceeds 5% of the amplitude, to ignore negligible deviations on very clean data.
- **Orange banner**: it only appears when segments are clearly better (ΔAICc > 10). When Richard remains the best model but its residuals are structured, the table only says *Richard better · slight deviation*: the curve is not perfectly sigmoid (e.g. a reporter whose expression starts after growth), but the parameters remain usable.
- **R²**: indicative only; an R² of 0.97 can hide a missed phase.

Richard is fitted with LAD: the Gaussian AICc is a **descriptive criterion**, not an exact likelihood.

## Statistics: replicates, tests and pitfalls

**Technical or biological replicates?** Wells filled from the same culture are **technical replicates**: they measure pipetting and reader precision, not the reproducibility of the experiment. **Independent experiments** (cultures, different days) are **biological replicates**. Testing with n = wells when the wells come from one culture is **pseudo-replication**: p-values are artificially small.

- *Auto*: biological level as soon as a condition was measured in at least two experiments.
- *Biological*: wells of each experiment are averaged, n = number of experiments. **This is the level to report.**
- *Technical*: n = wells. Use it to judge precision or for a pilot experiment, without biological conclusions.

**What is computed.** Mean, standard deviation, SEM, **95% CI** (Student) and coefficient of variation per condition; comparisons by **Welch’s t test** (no equal-variance assumption), **Holm correction** of p-values, **Hedges’ g** (effect size corrected for small samples), ratio of means. With at least three conditions: **Welch’s ANOVA** and **Kruskal–Wallis** as global tests.

**Against the reference or all pairs?** Against the reference: fewer tests, so more power after correction. All pairs: useful without an obvious control, but stricter.

**Interpreting.** With n = 3, only a large effect will be significant; read the CI and Hedges’ g rather than the star alone. “ns” does not prove the absence of an effect. Tests apply to the parameters of **one** signal and **one** method at a time; testing many parameters increases the risk of false positives.

## Parameter glossary

| Method | Parameter | Meaning | Unit |
|---|---|---|---|
| Richard | p_max, p_min | upper and lower asymptotes | signal |
| Richard | r_max | maximal slope (negative for lysis) | signal / min |
| Richard | s | time of maximal slope (inflection) | min |
| Segmented | phaseN_start | start of phase N (breakpoint) | min |
| Segmented | phaseN_slope | slope of phase N (specific rate on log scale) | min⁻¹ or signal / min |
| Segmented | phaseN_doubling_time / halving_time | ln 2 / slope (log scale only) | min |
| Derivative | max_rate, time_max_rate | steepest rise and its time | signal / min, min |
| Derivative | max_decline_rate, time_max_decline | steepest decline (lysis) and its time | signal / min, min |
| Derivative | peak_value, time_peak, final_value | maximum, its time, final value | signal, min |
| Derivative | drop_from_peak_percent | drop from peak to end | % |
| Derivative | auc | area under the curve (trapezoids) | signal × min |
| Derivative | mu_max, time_mu_max | maximal specific rate d ln(OD)/dt and its time | min⁻¹, min |
| Derivative | doubling_time | ln 2 / mu_max | min |
| Derivative | lag_time | lag, tangent method | min |

## Exporting and writing the Methods

The Export tab provides: summarised values and fit quality, complete data, model comparison, segmented phases, parameters by well (with metadata and experiment), statistical tests (all parameters, at the chosen replicate level) and smoothed curves and derivatives, as CSV, Excel or PDF.

The **Methods paragraph** is written from the settings actually used: number of wells and experiments, windows, blank and reference correction, models, retained number of breakpoints, smoothing, statistical tests, software versions and references. Read it in the Export tab, then download it as Markdown or text. **It must be checked**: CuRveR does not know your strains, medium or instrument. If you change settings, rerun the analysis: the text follows the latest run.

## Guided tours with the demo datasets

**Single plate (OD + GFP, four curve shapes).** Import → *Demo datasets* → *Single plate*. Conditions and blank are prefilled. Run the analysis.

1. The orange banner flags *OD / Diauxie*, *Lysis* and *Lysis_delayed*: Richard is unsuitable for them, not for *Sigmoid*. In the model comparison, *GFP / Sigmoid* shows *Richard better · slight deviation*: GFP starts after growth, so its curve is slightly asymmetric.
2. **Segments** view: three phases per condition; *Lysis_delayed* starts and ends its lysis later.
3. **Statistics** view: parameter `Segmented · phase3_start`, reference *Lysis*: *Lysis_delayed* ends lysis about 260 min later.
4. **Derivative** view: the steepest decline of *Lysis* is sharper than that of *Lysis_delayed*.

**Three experiments (wild type and GFP reporter, three doses).** Import → *Demo datasets* → *Three experiments*. The three files are imported as independent experiments; the plate layout, *point-by-point* blank and the *wt* reference strain matched by `treatment_mM` are prefilled.

1. Sidebar: *63 wells · 6 conditions · 3 experiments* (the blank is not counted) and the description of the correction.
2. **Derivative → Specific rate** view: 50 mM grows later and more slowly.
3. **Statistics** view, `Derivative · lag_time`, reference *wt_0*, panels by *strain*: at the *Biological* level only 50 mM is significant (*); switch to *Technical*: stars multiply (***), an illustration of pseudo-replication.
4. **GFP** signal, `Segmented · phase2_start`, reference *gfp_0*: expression starts later with the dose; *wt* conditions no longer appear (reference subtracted).
5. Export → read the **Methods paragraph**.

The true values used to simulate these data are in `truth.csv` (the package `extdata` folder).

## Common problems

- **“at least five distinct times and a variable signal”**: the window is too short or the well is flat (wrong blank?).
- **“Segmented regression did not converge”**: too many breakpoints for the window; lower the maximum, use guided mode or widen the window.
- **Negative values after correction**: the blank is higher than the sample; check the blank wells and the correction mode.
- **Odd doubling time**: check the time unit (minutes) and that OD is on log scale.
- **Stars change between Biological and Technical**: this is expected; report the biological level.
- **Greyed results “rerun the analysis”**: a setting changed since the last run; export is blocked until the new run.
