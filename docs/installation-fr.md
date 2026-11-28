# Installer CuRveR 2.1

Ce guide décrit l’installation dans RStudio. Il peut être ouvert comme un fichier texte dans RStudio ou affiché dans MacDown.

> **Versions disponibles sur GitHub**
>
> - **`CuRveR-2.1-modules`** : version 2.1, avec régression segmentée, comparaison des modèles, dérivée lissée, expériences multiples, statistiques, modes de blanc, Méthodes et jeux de démonstration. **C’est la version décrite ici.**
> - **`CuRveR-2.0`** : version 2.0 stable (modèle de Richard uniquement).
> - **`main`** : ancienne interface.

## Cas 1 — CuRveR n’a jamais été installé

### 1. Installer R et RStudio

Installer, dans cet ordre :

1. **R** (version 4.1 ou plus récente) depuis [CRAN](https://cran.r-project.org/).
2. **RStudio Desktop** depuis [Posit](https://posit.co/download/rstudio-desktop/).

### 2. Installer CuRveR 2.1

Ouvrir RStudio et copier le code suivant dans la **Console** :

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

Attendre la fin de l’installation. Le téléchargement et l’installation des dépendances (dont `segmented` pour la régression segmentée) peuvent prendre plusieurs minutes.

### 3. Lancer l’application

Exécuter dans la Console :

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

L’application s’ouvre dans le navigateur avec **CuRveR 2.1** affiché en haut. Le sélecteur **EN/FR** en haut à gauche change la langue.

### 4. Vérifier l’installation avec un jeu de démonstration

Dans l’onglet **Import**, cliquer sur **Plaque unique** ou **Trois expériences** (encadré *Jeux de démonstration*), puis sur **Lancer l’analyse** dans **Résultats**. Les conditions et les réglages sont préremplis. L’onglet **Aide** propose une visite guidée pour chacun.

## Cas 2 — Une version précédente de CuRveR est déjà installée

### 1. Arrêter l’application et redémarrer R

Dans RStudio, choisir **Session → Restart R**.

Cela décharge l’ancienne version avant son remplacement.

### 2. Désinstaller l’ancien package

Exécuter dans la Console :

```r
for (lib in .libPaths()) {
  if ("CuRveR" %in% rownames(installed.packages(lib.loc = lib))) {
    remove.packages("CuRveR", lib = lib)
  }
}
```

Cette commande supprime le package installé. Elle ne supprime pas les fichiers Excel ni les résultats déjà enregistrés.

### 3. Installer CuRveR 2.1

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

Attendre la fin de l’installation.

### 4. Lancer l’application

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

Vérifier que le bandeau affiche **CuRveR 2.1**.

## Revenir à CuRveR 2.0

Pour réinstaller la version 2.0 stable, reprendre le Cas 2 en remplaçant `ref = "CuRveR-2.1-modules"` par `ref = "CuRveR-2.0"`.

## Pour les utilisations suivantes

Il n’est pas nécessaire de réinstaller le package. Ouvrir RStudio et exécuter :

```r
options(shiny.launch.browser = TRUE)
CuRveR::run_curver()
```

**Garder RStudio ouvert pendant l’utilisation.**

Pour arrêter l’application, cliquer sur **Stop** dans la Console de RStudio.

## Fichiers de démonstration

Les fichiers de test sont installés avec le package. Pour connaître leur emplacement :

```r
system.file("extdata", package = "CuRveR")
```

- `test_plate_2.1.xlsx` (et `test_plate_2.1_OD.csv`) : une plaque, OD + GFP, quatre formes de courbes.
- `experiments_2.1/` : trois expériences indépendantes (`Exp1.xlsx` à `Exp3.xlsx`), le plan de plaque `plate_layout.csv` et les valeurs vraies `truth.csv`.

Ils peuvent être chargés en un clic depuis l’onglet **Import**, ou importés comme des fichiers ordinaires pour s’entraîner.

## En cas de problème

Si l’installation échoue, conserver le message d’erreur complet et résoudre le problème avant de lancer l’application. Un message du type *there is no package called …* signale une dépendance manquante : l’installer avec `install.packages("nom")`, puis relancer l’installation de CuRveR.

Si le dépôt GitHub est privé, la personne qui installe CuRveR doit disposer d’un accès autorisé à ce dépôt.

## Pour aller plus loin

- [Guide d’utilisation](user-guide-fr.md) : quelle analyse choisir selon les données, ce que chaque option implique, statistiques, visites guidées. Le même guide est dans l’onglet **Aide** de l’application.
- [Notes techniques](technical-notes-fr.md) : architecture, fidélité scientifique, tests et déploiement sur serveur.

## Lire ce guide

- **MacDown :** ouvrir le fichier `installation-fr.md` pour afficher sa mise en page Markdown.
- **RStudio :** utiliser **File → Open File…** pour ouvrir le fichier. Copier uniquement les blocs de code R dans la Console, sans les lignes contenant les trois accents graves.

Un fichier `.md` est un document Markdown : il ne s’exécute pas directement avec `source()` dans R.
