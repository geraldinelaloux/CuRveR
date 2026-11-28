# Installing CuRveR 2.1

This guide describes installation in RStudio. It can be opened as a text file in RStudio or displayed in MacDown.

> **Versions available on GitHub**
>
> - **`CuRveR-2.1-modules`**: version 2.1, with segmented regression, model comparison, smoothed derivative, multiple experiments, statistics, blank modes, Methods and demo datasets. **This is the version described here.**
> - **`CuRveR-2.0`**: stable version 2.0 (Richard model only).
> - **`main`**: legacy interface.

## Case 1 — CuRveR has never been installed

### 1. Install R and RStudio

Install, in this order:

1. **R** (version 4.1 or later) from [CRAN](https://cran.r-project.org/).
2. **RStudio Desktop** from [Posit](https://posit.co/download/rstudio-desktop/).

### 2. Install CuRveR 2.1

Open RStudio and copy the following code into the **Console**:

```r
install.packages(
  "remotes",
  repos = "https://cloud.r-project.org"
)

remotes::install_github(
  "santinlab-code/CuRveR",
  ref = "CuRveR-2.1-modules",
  dependencies = NA,
  upgrade = "never",
  force = TRUE
)
```

Wait until installation is complete. Downloading and installing dependencies (including `segmented` for segmented regression) may take several minutes.

### 3. Launch the application

Run in the Console:

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

The application opens in the browser with **CuRveR 2.1** shown at the top. The **EN/FR** selector at the top left changes the language.

### 4. Check the installation with a demo dataset

In the **Import** tab, click **Single plate** or **Three experiments** (*Demo datasets* box), then **Run analysis** in **Results**. Conditions and settings are prefilled. The **Help** tab offers a guided tour for each.

## Case 2 — A previous version of CuRveR is already installed

### 1. Stop the application and restart R

In RStudio, choose **Session → Restart R**.

This unloads the old version before it is replaced.

### 2. Uninstall the old package

Run in the Console:

```r
for (lib in .libPaths()) {
  if ("CuRveR" %in% rownames(installed.packages(lib.loc = lib))) {
    remove.packages("CuRveR", lib = lib)
  }
}
```

This command removes the installed package. It does not delete Excel files or results that have already been saved.

### 3. Install CuRveR 2.1

```r
install.packages(
  "remotes",
  repos = "https://cloud.r-project.org"
)

remotes::install_github(
  "santinlab-code/CuRveR",
  ref = "CuRveR-2.1-modules",
  dependencies = NA,
  upgrade = "never",
  force = TRUE
)
```

Wait until installation is complete.

### 4. Launch the application

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

Check that the banner displays **CuRveR 2.1**.

## Going back to CuRveR 2.0

To reinstall the stable version 2.0, follow Case 2 and replace `ref = "CuRveR-2.1-modules"` with `ref = "CuRveR-2.0"`.

## Subsequent use

You do not need to reinstall the package. Open RStudio and run:

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

**Keep RStudio open while using the application.**

To stop the application, click **Stop** in the RStudio Console.

## Demo files

Test files are installed with the package. To find their location:

```r
system.file("extdata", package = "CuRveR")
```

- `test_plate_2.1.xlsx` (and `test_plate_2.1_OD.csv`): one plate, OD + GFP, four curve shapes.
- `experiments_2.1/`: three independent experiments (`Exp1.xlsx` to `Exp3.xlsx`), the plate layout `plate_layout.csv` and the true values `truth.csv`.

They can be loaded in one click from the **Import** tab, or imported like ordinary files for practice.

## Troubleshooting

If installation fails, keep the complete error message and resolve the problem before launching the application. A message such as *there is no package called …* indicates a missing dependency: install it with `install.packages("name")`, then rerun the CuRveR installation.

If the GitHub repository is private, the person installing CuRveR must have authorised access to it.

## Going further

- [User guide](user-guide-en.md): which analysis to choose for your data, what each option implies, statistics, guided tours. The same guide is in the application’s **Help** tab.
- [Technical notes](technical-notes-en.md): architecture, scientific fidelity, tests and server deployment.

## Reading this guide

- **MacDown:** open `installation-en.md` to display its Markdown formatting.
- **RStudio:** use **File → Open File…** to open the file. Copy only the R code blocks into the Console, without the lines containing three backticks.

A `.md` file is a Markdown document: it does not run directly with `source()` in R.
