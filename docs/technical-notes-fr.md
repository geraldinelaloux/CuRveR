# CuRveR 2.1 — notes techniques

Public : personnes qui installent CuRveR sur un serveur, vérifient ses calculs ou modifient le code. Pour l’utilisation, voir le [guide d’utilisation](user-guide-fr.md) ; pour l’installation, voir [installation-fr.md](installation-fr.md).

## Branches et versions

| Branche | Contenu |
|---|---|
| `CuRveR-2.1-modules` | version 2.1 (package 2.1.0) : tous les modules décrits ici |
| `CuRveR-2.0` | version 2.0 stable, figée : interface bslib, modèle de Richard |
| `main` | ancienne interface |

`CuRveR::run_curver()` ouvre l’interface moderne ; `CuRveR::run_curver(legacy = TRUE)` ouvre l’ancienne interface, conservée sans modification.

## Architecture

| Fichier | Rôle |
|---|---|
| `R/models.R`, `R/optimizer.R`, `R/fitness.R`, `R/evaluation.R`, `R/utils.R` | code scientifique historique, inchangé (modèle de Richard, évolution différentielle, fonctions de coût, métriques) |
| `R/web_analysis.R` | préparation et validation des données, pipeline Richard (`web_analyze`), moteur normalisé, graphiques, exports de tableaux |
| `R/web_correction.R` | plaques (`plaque:puits`), modes de blanc, souche de référence, métadonnées, plan de plaque CSV |
| `R/web_advanced.R` | régression segmentée, comparaison des modèles, pipeline complet (`web_analyze_advanced`), statistiques entre conditions |
| `R/web_derivative.R` | spline de lissage et paramètres dérivés |
| `R/web_methods.R` | paragraphe Méthodes généré à partir des réglages |
| `R/web_help.R` | infobulles bilingues, définitions des paramètres, rendu du guide, jeux de démonstration |
| `R/web_modules.R` | modules Shiny Import, Conditions, Fenêtres |
| `R/web_app.R` | composition de l’interface, Résultats, Export, cycle de vie du calcul |
| `inst/help/guide-*.md` | guide affiché dans l’onglet Aide (copie identique de `docs/user-guide-*.md`, vérifiée par les tests) |
| `inst/myapp/www/` | CSS, traduction FR/EN et infobulles côté navigateur ; `search.js` : recherche dans toute l’application (Ctrl+F), surlignage par l’API CSS Custom Highlight, sans modifier le texte de la page |
| `inst/extdata/` | jeux de démonstration ; générateurs dans `data-raw/` |

Le calcul s’exécute dans un processus R séparé (`callr`), annulable, arrêté à la fermeture de la session. Les données importées restent dans la session ; rien n’est conservé sur disque après sa fermeture.

## Fidélité scientifique

**Richard.** P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))). Le moteur par défaut (`engine = "scaled"`) ajuste temps et amplitude normalisés, borne la pente à partir des médianes aux temps observés, utilise l’évolution différentielle (GA, population 100, 100 générations) avec le coût LAD, puis un raffinement L-BFGS-B conservé seulement s’il améliore l’objectif. Les paramètres sont reconvertis dans les unités des données. Le moteur historique reste disponible (`engine = "legacy"`). La graine fixe (42) rend un calcul reproductible dans le même environnement, sans modifier l’état aléatoire de l’appelant.

**Correction du signal.** Les fenêtres sont appliquées avant la correction. Mode `mean` (défaut) : moyenne des blancs dans leurs fenêtres, soustraite une fois — résultat identique à la version 2.0 sur une plaque. Mode `timepoint` : moyenne des blancs à chaque temps, interpolée linéairement, constante hors de la plage. Mode `min_curve` : minimum de chaque courbe dans sa fenêtre. Avec plusieurs plaques, le blanc est calculé par plaque, avec repli sur tous les blancs si une plaque n’en a pas. La souche de référence est soustraite point par point, plaque par plaque, après correction du blanc, pour les signaux autres que l’OD ; un appariement par métadonnée est possible ; les conditions de référence ne sont pas analysées pour ces signaux.

**Régression segmentée.** Package `segmented` (Muggeo, 2003), modèle linéaire par morceaux continu, sur ln(signal) ou sur le signal. Départ des ruptures : quantiles des temps, ou temps fournis ; `n.boot = 20` avec graine fixe. En mode automatique, le nombre de ruptures minimise le BIC sommé sur tous les puits d’un signal (BIC = n ln(RSS/n) + ln(n)(2 + 2k + 1)). Les mesures ≤ 0 sont exclues en échelle log.

**Comparaison des modèles.** Sur les mêmes points et en unités du signal : AICc gaussien (K = paramètres + 1 ; Richard 4, segments 2 + 2k), R², test des runs unilatéral sur le signe des résidus moyennés par temps, écart systématique maximal en % de l’amplitude. Verdict : |ΔAICc| > 10 ; alerte « résidus structurés » si runs p < 0,01 et écart > 5 %. Richard étant ajusté en LAD, l’AICc est un critère descriptif.

**Dérivée.** `stats::smooth.spline` (GCV ou `spar` imposé) sur la moyenne par temps de chaque puits, évaluée sur 200 points. AUC par trapèzes sur les mesures. µmax = max(y′/y) là où le signal lissé dépasse 2 % de son maximum ; lag par la tangente au niveau initial lissé (premier point s’il est positif).

**Statistiques.** Niveau biologique : moyenne par (condition, plaque), n = plaques ; niveau technique : n = puits. IC de Student, test t de Welch, correction de Holm, g de Hedges avec correction J = 1 − 3 / (4(n₁ + n₂) − 9), ANOVA de Welch et Kruskal–Wallis à partir de trois conditions.

## Tests

```r
testthat::test_local(".")
```

- `test-web.R` : préparation, équivalence avec le pipeline historique (référence gelée `tests/testthat/fixtures/scientific.rds`, issue du commit `33a71b3`, graine 42 — ne pas la régénérer pour masquer une différence), fenêtres, conditions, exports.
- `test-advanced.R` : ruptures et taux retrouvés sur des courbes connues, sélection automatique, comparaison des modèles, statistiques égales aux tests de base R, pipeline reproductible et Richard inchangé.
- `test-correction.R` : modes de blanc, plaques, souche de référence appariée, plan de plaque, dérivée (vitesses, µmax, lag, AUC), statistiques biologiques.
- `test-help.R` : infobulles bilingues, guides FR/EN de même structure et identiques aux copies de `docs/`, jeux de démonstration, paragraphe Méthodes, définition de chaque paramètre produit.

Tests navigateur (Node, Playwright, Chromium), application lancée sur le port 3839 :

```r
options(shiny.host = "127.0.0.1", shiny.port = 3839)
shiny::runApp("inst/myapp", launch.browser = FALSE)
```

puis `node tests/browser/advanced.cjs`, `experiments.cjs`, `help.cjs`, `search.cjs` (recherche, interface anglaise sans français, unités) et `modern.cjs`. Note : dans `modern.cjs`, l’étape des fenêtres saisies au clavier échoue aussi sur les versions antérieures dans l’environnement de développement ; elle est à réexaminer séparément.

## Jeux de démonstration

`data-raw/test_plate_2.1.R` (graine 2026) et `data-raw/test_experiments_2.1.R` (graine 21) génèrent les fichiers de `inst/extdata/`, avec leurs valeurs vraies. Le lag simulé est le λ de Zwietering, mesuré depuis la densité initiale asymptotique ; la méthode de la tangente le mesure depuis le premier point observé, d’où environ +10 min.

## Déploiement sur serveur

Déployer le package et `inst/myapp` sur Shiny Server ou Posit Connect, avec HTTPS et authentification configurés par l’hébergeur. Prévoir WebSockets, limites d’envoi de fichiers, CPU et mémoire : chaque analyse crée un processus R (environ 30 s à 1 min pour 60 puits et deux signaux). Les fichiers envoyés sont temporaires et propres à la session ; ne pas exposer le sélecteur de fichiers de l’ancienne interface sur un serveur partagé.

## Documentation

`docs/installation-*.pdf` sont générés depuis les fichiers Markdown par `Rscript docs/build-pdfs.R` (Chromium headless via Playwright).
