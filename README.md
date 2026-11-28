# CuRveR <img src="CurverHex.svg" align="right" width="120" />

**English** · [Français](#français)

## Overview

CuRveR was originally created to provide an easy-to-use analysis tool for killing-curve assays done in microplates with *Bdellovibrio bacteriovorus* ([Remy, Lamot and Santin *et al.* (2022)](https://www.sciencedirect.com/science/article/pii/S2666166721008108)). It now analyses any microplate kinetics — growth, lysis, fluorescent or luminescent reporters — without writing code.

**CuRveR 2.1** (branch `CuRveR-2.1-modules`) offers:

- three complementary analyses: the **Richard** sigmoid model, **segmented regression** (phases, onsets, specific rates, doubling and halving times) and a model-free **smoothed derivative** (µmax, lag, maximal rates, peak, AUC);
- automatic **model comparison** (AICc, residual runs test) with a warning when a sigmoid misdescribes a curve;
- **several independent experiments** imported together and **statistics at the biological level** (95% CI, Welch tests, Holm correction, Hedges’ g);
- **blank correction** modes (mean, point by point, per-curve minimum) and point-by-point subtraction of a **reference strain** for fluorescence;
- condition **metadata** and **CSV plate layouts**;
- a draft **Methods paragraph** generated from the settings used, bilingual **tooltips**, an extended **user guide** and one-click **demo datasets**.

## Installation

Requires R ≥ 4.1. In the R console:

```r
install.packages("remotes")
remotes::install_github("santinlab-code/CuRveR", ref = "CuRveR-2.1-modules", dependencies = NA)
CuRveR::run_curver()
```

Step-by-step guide for RStudio: [docs/installation-en.md](docs/installation-en.md) ([PDF](docs/installation-en.pdf)).

| Branch | Version |
|---|---|
| `CuRveR-2.1-modules` | 2.1 — all modules above |
| `CuRveR-2.0` | 2.0 — stable, Richard model |
| `main` | legacy interface |

## Documentation

- [User guide](docs/user-guide-en.md) — which analysis for which data, what each option implies, statistics, guided tours (also in the **Help** tab).
- [Installation](docs/installation-en.md) — RStudio, updating, demo files.
- [Technical notes](docs/technical-notes-en.md) — architecture, scientific fidelity, tests, server deployment.

The legacy interface remains available with `CuRveR::run_curver(legacy = TRUE)`.

---

## Français

CuRveR a été créé pour analyser simplement les courbes de prédation de *Bdellovibrio bacteriovorus* en microplaque ([Remy, Lamot et Santin *et al.* (2022)](https://www.sciencedirect.com/science/article/pii/S2666166721008108)). Il analyse désormais toute cinétique de microplaque — croissance, lyse, rapporteurs fluorescents ou luminescents — sans écrire de code.

**CuRveR 2.1** (branche `CuRveR-2.1-modules`) propose :

- trois analyses complémentaires : le modèle sigmoïde de **Richard**, la **régression segmentée** (phases, débuts, taux spécifiques, temps de doublement et de demi-vie) et une **dérivée lissée** sans modèle (µmax, lag, vitesses maximales, pic, AUC) ;
- une **comparaison automatique des modèles** (AICc, test des runs) avec alerte quand une sigmoïde décrit mal une courbe ;
- **plusieurs expériences indépendantes** importées ensemble et des **statistiques au niveau biologique** (IC à 95 %, tests de Welch, correction de Holm, g de Hedges) ;
- des modes de **correction du blanc** (moyenne, point par point, minimum de chaque courbe) et la soustraction point par point d’une **souche de référence** pour la fluorescence ;
- des **métadonnées** par condition et des **plans de plaque CSV** ;
- un **paragraphe Méthodes** rédigé à partir des réglages utilisés, des **infobulles** bilingues, un **guide d’utilisation** complet et des **jeux de démonstration** en un clic.

### Installation

R ≥ 4.1 est nécessaire. Dans la console R :

```r
install.packages("remotes")
remotes::install_github("santinlab-code/CuRveR", ref = "CuRveR-2.1-modules", dependencies = NA)
CuRveR::run_curver()
```

Guide pas à pas pour RStudio : [docs/installation-fr.md](docs/installation-fr.md) ([PDF](docs/installation-fr.pdf)).

### Documentation

- [Guide d’utilisation](docs/user-guide-fr.md) — quelle analyse pour quelles données, ce que chaque option implique, statistiques, visites guidées (aussi dans l’onglet **Aide**).
- [Installation](docs/installation-fr.md) — RStudio, mise à jour, fichiers de démonstration.
- [Notes techniques](docs/technical-notes-fr.md) — architecture, fidélité scientifique, tests, déploiement sur serveur.

L’ancienne interface reste disponible avec `CuRveR::run_curver(legacy = TRUE)`.
