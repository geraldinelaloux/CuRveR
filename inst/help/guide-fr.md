# Guide d’utilisation de CuRveR 2.1

CuRveR transforme des cinétiques de microplaque (OD, fluorescence, luminescence) en paramètres chiffrés et en comparaisons statistiques. Il a été conçu pour les courbes de prédation de *Bdellovibrio bacteriovorus*, mais s’applique à toute courbe de croissance, de lyse ou d’expression. Ce guide explique **quoi utiliser selon vos données** et **ce que chaque choix change dans les résultats**. Survolez les petits **?** dans l’application pour une explication courte de chaque option.

## Démarrage rapide

1. **Import** : chargez votre fichier (ou un jeu de démonstration), choisissez la feuille OD, éventuellement une feuille de fluorescence, et la colonne temps. Cliquez sur *Importer les données*.
2. **Aperçu** : vérifiez chaque puits. Un puits aberrant (bulle, contamination) se retire dans Conditions.
3. **Conditions** : vérifiez les groupes de réplicats, désignez le groupe **blanc**, choisissez le **mode de correction**.
4. **Fenêtres** : par défaut toute la cinétique est utilisée. Restreignez-la si le début ou la fin contiennent des artefacts.
5. **Résultats** : cliquez sur *Lancer l’analyse*. Lisez d’abord le **bandeau orange** éventuel (modèle inadapté), puis explorez les vues.
6. **Export** : téléchargez les tableaux et le **paragraphe Méthodes**, à relire.

Pour découvrir l’outil sans vos données, utilisez **Import → Jeux de démonstration** et suivez la section *Visites guidées* plus bas.

**Rechercher.** Le bouton **Rechercher** en haut à droite (ou **Ctrl+F**, **⌘F** sur Mac) cherche un mot dans tous les onglets à la fois, y compris cette aide, les sections repliées et les infobulles « ? », sans tenir compte des majuscules ni des accents. Flèches pour parcourir, Entrée pour ouvrir le résultat (l’onglet s’ouvre et le mot est surligné), Échap pour fermer. Un second Ctrl+F ouvre la recherche habituelle du navigateur.

**Unités.** Le temps est toujours en minutes. Un lecteur de plaque ne donne pas d’unité physique au signal : graphiques et sélecteurs l’indiquent en **u.a.** (unités arbitraires), les pentes en u.a./min et les taux spécifiques en min⁻¹, par exemple `Richard · s (min)`.

## Quelle analyse pour quelles données ?

CuRveR calcule toujours tout ; le choix porte sur **quels paramètres lire et tester**.

| Vos courbes | Méthode à privilégier | Paramètres clés |
|---|---|---|
| Une seule sigmoïde propre (croissance jusqu’à un plateau, ou lyse complète) | **Richard** | r_max (vitesse), s (moment), p_max / p_min (niveaux) |
| Plusieurs phases : diauxie, croissance puis lyse, lyse puis repousse, phase de mort | **Segments** | début de chaque phase (phaseN_start), pente (phaseN_slope), temps de doublement ou de demi-vie |
| Forme quelconque, besoin de descripteurs robustes sans hypothèse de forme | **Dérivée** | mu_max, doubling_time, lag_time (OD) ; max_rate, max_decline_rate, time_peak, drop_from_peak_percent, auc |
| Prédation par *Bdellovibrio* (pic de proie puis effondrement) | **Segments** et **Dérivée** | time_peak, time_max_decline, max_decline_rate, drop_from_peak_percent, début de la phase de lyse |
| Rapporteur fluorescent (expression d’un gène) | **Segments** en échelle linéaire, **Dérivée** | début d’expression (phase2_start), vitesse de production (pente, max_rate) |
| Vous ne savez pas | Lancez tout, lisez la **comparaison des modèles** | — |

Règles simples :

- Si le bandeau orange signale une condition, **n’utilisez pas les paramètres Richard** pour celle-ci : la sigmoïde ne décrit pas la courbe.
- Pour comparer des **vitesses de croissance** entre souches de densités différentes, préférez le **taux spécifique** (mu_max, pentes en échelle log) à r_max ou max_rate, qui dépendent de l’amplitude.
- L’**AUC** résume tout en un nombre mais ne dit pas *ce qui* change : deux courbes très différentes peuvent avoir la même AUC.

## Importer les données

**Formats.** Excel (.xlsx/.xls), CSV (virgule, point décimal) ou TSV. Une colonne de temps, une colonne par puits nommée comme sur la plaque (A1 … H12). Les autres colonnes (température) sont ignorées.

**Temps.** Les dates/heures Excel sont converties en minutes écoulées depuis la première mesure. Dans un CSV, le temps doit déjà être en **minutes** : tous les taux sont exprimés *par minute*. Si votre temps est en heures, les pentes seront 60 fois trop grandes.

**Second signal.** Choisissez une seconde feuille (fluorescence, luminescence) mesurée dans les mêmes puits. Elle est traitée en échelle linéaire par défaut et peut recevoir la soustraction d’une souche de référence.

**Plusieurs expériences.** Chargez tous les fichiers ensemble et cochez *Importer tous les fichiers chargés comme expériences indépendantes*. Chaque fichier devient une plaque ; ses puits sont nommés `fichier:puits` (par exemple `Exp2:C3`). Les fichiers doivent avoir la même colonne temps et les mêmes noms de feuilles. **Ce qu’implique ce choix :** les mêmes positions sur chaque plaque forment une condition, le blanc est calculé plaque par plaque, et les statistiques passent au **niveau biologique** (n = nombre d’expériences).

## Conditions, blanc et référence

**Groupes de réplicats.** Les puits adjacents d’une ligne sont regroupés par 3, 4 ou 6. Renommez les groupes, retirez un puits aberrant ou déplacez-le ; un puits ne peut appartenir qu’à un groupe.

**Métadonnées.** Chaque condition peut porter des informations `clé=valeur` séparées par `;` (par exemple `strain=wt; dose_mM=25`). Elles servent à apparier la souche de référence, à découper les graphiques en panneaux et elles sont jointes aux exports.

**Plan de plaque (CSV).** Plus rapide pour une grande plaque : colonnes `well` et `condition`, colonne `plate` facultative, toute autre colonne devient une métadonnée. Sans `plate`, une position vaut pour toutes les expériences. Une condition nommée `Blank` devient le blanc. Téléchargez le modèle pour partir de la configuration actuelle.

**Correction du blanc — que choisir ?**

| Mode | Ce qu’il fait | Quand l’utiliser | Conséquence |
|---|---|---|---|
| Moyenne du blanc (historique) | soustrait une seule valeur : la moyenne des blancs dans leurs fenêtres | blanc stable | identique à CuRveR 2.0 ; un blanc qui dérive biaise le début ou la fin des courbes |
| Point par point | soustrait à chaque temps la moyenne des blancs au même temps | blanc qui dérive (condensation, évaporation, fluorescence du milieu) | corrige la dérive ; ajoute le bruit des blancs à chaque point (prévoir ≥ 3 blancs) |
| Minimum de chaque courbe | ramène chaque courbe à 0 à son minimum | pas de puits blanc | niveau initial ≈ 0 : lag et mu_max deviennent instables ; acceptable pour pentes et temps |
| Aucune | mesures brutes | données déjà corrigées | les niveaux (p_min, peak_value) incluent le fond |

Une valeur corrigée **négative** signifie que la mesure est inférieure au blanc : vérifiez le blanc plutôt que de tronquer les données. Ces valeurs restent dans les calculs.

**Souche de référence (fluorescence).** Pour mesurer l’expression d’un rapporteur, il faut retirer l’**autofluorescence** des cellules, qui augmente avec leur densité. Désignez la souche non fluorescente (souvent la parentale) comme référence : sa courbe moyenne, corrigée du blanc, est soustraite **point par point** des signaux autres que l’OD, plaque par plaque. Avec *Apparier par* (par exemple la dose), chaque condition utilise la référence de même dose — indispensable si le traitement change aussi la croissance de la référence. La référence n’est plus analysée pour ces signaux, mais reste analysée pour l’OD.

## Fenêtres temporelles

Seules les mesures comprises entre *Début* et *Fin* servent à l’ajustement **et** au calcul du blanc. Réglez une fenêtre par puits et par signal, ou cochez la case pour l’appliquer partout. Restreignez la fenêtre pour exclure un artefact de début (condensation), ou une repousse tardive que vous n’étudiez pas. **Attention :** une fenêtre trop courte ne contient plus assez de phases pour les segments (au moins 5 temps distincts, davantage avec des ruptures).

## Les trois méthodes d’analyse

### Richard (modèle sigmoïde à 4 paramètres)

P(t) = p_min + (p_max − p_min) / (1 + exp(4 r_max (t − s) / (p_min − p_max))). Ajusté par condition sur tous les réplicats, par évolution différentielle puis raffinement, avec un coût **LAD** (écarts absolus), robuste aux points aberrants. **Forces :** quatre paramètres faciles à comparer, très stable sur des sigmoïdes. **Limites :** une seule transition ; sur une courbe à plusieurs phases, il produit une moyenne trompeuse. L’option *Ajuster aussi Richard puits par puits* est nécessaire pour tester r_max, s, p_max ou p_min entre conditions ; elle allonge le calcul.

### Régression segmentée (phases)

La courbe est découpée en segments de droite raccordés. En **échelle log** (OD), une droite correspond à une croissance ou une décroissance exponentielle : la pente est le **taux spécifique** (min⁻¹) et donne un temps de doublement ou de demi-vie. En **échelle linéaire** (fluorescence), la pente est en unités du signal par minute.

- **Automatique (BIC)** : CuRveR teste 0 à *maximum* ruptures et retient le nombre qui minimise le BIC **sommé sur tous les puits du signal**. Toutes les conditions ont donc le même nombre de phases et leurs paramètres sont comparables. Choisissez un maximum réaliste (2 pour croissance + plateau ou croissance + lyse).
- **Nombre fixe** : quand vous savez combien de phases attendre.
- **Guidé** : donnez des temps approximatifs (en min) des changements ; utile quand l’automatique place mal une rupture.

**Limites :** les raccords sont anguleux, alors que la biologie est progressive ; un *début de phase* est le point où le régime change, souvent un peu avant le moment visuellement évident. En échelle log, les mesures ≤ 0 sont exclues (leur nombre est indiqué).

### Dérivée lissée (sans modèle)

Chaque puits est lissé par une spline, puis dérivé. **Aucune forme n’est imposée**, ce qui convient aux courbes atypiques. Paramètres : plus forte hausse et plus forte baisse avec leurs temps, pic, chute depuis le pic, AUC ; pour l’OD, mu_max, temps de doublement et lag (méthode de la tangente).

- **Lissage automatique** (validation croisée) : bon point de départ.
- **Léger** : suit les détails, mais les vitesses maximales sont gonflées par le bruit.
- **Fort** : dérivées stables, mais les pics de vitesse sont aplatis et décalés.

Vérifiez le lissage avec la vue *Dérivée → Signal lissé*. Le lag est mesuré depuis le **premier point observé** : il dépend donc de la correction du blanc (évitez *Minimum de chaque courbe*) et de l’inoculum.

## Comparer les modèles

Pour chaque condition, Richard et les segments sont évalués **sur les mêmes points, en unités du signal** :

- **ΔAICc = AICc(Richard) − AICc(segments)** : > 10, les segments décrivent nettement mieux ; < −10, Richard est meilleur ; entre les deux, ils sont équivalents (préférez alors le plus simple, Richard).
- **Test des runs** : si les résidus restent longtemps du même signe, le modèle rate une phase. Les résidus sont dits structurés si ce test est significatif (p < 0,01) **et** si l’écart systématique dépasse 5 % de l’amplitude, pour ignorer les écarts négligeables sur des données très propres.
- **Bandeau orange** : il n’apparaît que si les segments sont nettement meilleurs (ΔAICc > 10). Si Richard reste le meilleur modèle mais que ses résidus sont structurés, le tableau indique seulement *Richard meilleur · léger écart* : la courbe n’est pas parfaitement sigmoïde (par exemple un rapporteur dont l’expression démarre après la croissance), mais les paramètres restent utilisables.
- **R²** : indicatif seulement ; un R² de 0,97 peut cacher une phase manquée.

Richard est ajusté en LAD : l’AICc gaussien est un **critère descriptif**, pas une vraisemblance exacte.

## Statistiques : réplicats, tests et pièges

**Réplicats techniques ou biologiques ?** Des puits remplis à partir d’une même culture sont des **réplicats techniques** : ils mesurent la précision du pipetage et du lecteur, pas la reproductibilité de l’expérience. Des **expériences indépendantes** (cultures, jours différents) sont des **réplicats biologiques**. Tester avec n = puits quand les puits viennent d’une seule culture est de la **pseudo-réplication** : les p-valeurs sont artificiellement petites.

- *Auto* : niveau biologique dès qu’une condition a été mesurée dans au moins deux expériences.
- *Biologiques* : les puits de chaque expérience sont moyennés, n = nombre d’expériences. **C’est le niveau à rapporter.**
- *Techniques* : n = puits. À utiliser pour juger la précision ou pour une expérience pilote, sans conclusion biologique.

**Ce qui est calculé.** Moyenne, écart-type, SEM, **IC à 95 %** (loi de Student) et coefficient de variation par condition ; comparaisons par **test t de Welch** (n’impose pas des variances égales), **correction de Holm** des p-valeurs, **g de Hedges** (taille d’effet corrigée pour petits effectifs), ratio des moyennes. Avec au moins trois conditions : **ANOVA de Welch** et **Kruskal–Wallis** comme tests globaux.

**Contre la référence ou toutes les paires ?** Contre la référence : moins de tests, donc plus de puissance après correction. Toutes les paires : utile sans contrôle évident, mais plus strict.

**Interpréter.** Avec n = 3, seul un effet important sera significatif ; lisez l’IC et le g de Hedges plutôt que la seule étoile. Un résultat « ns » ne prouve pas l’absence d’effet. Les tests portent sur les paramètres d’**un seul** signal et d’**une seule** méthode à la fois ; tester beaucoup de paramètres augmente le risque de faux positifs.

## Glossaire des paramètres

| Méthode | Paramètre | Signification | Unité |
|---|---|---|---|
| Richard | p_max, p_min | asymptotes haute et basse | signal |
| Richard | r_max | pente maximale (négative pour une lyse) | signal / min |
| Richard | s | temps de la pente maximale (inflexion) | min |
| Segmented | phaseN_start | début de la phase N (point de rupture) | min |
| Segmented | phaseN_slope | pente de la phase N (taux spécifique en log) | min⁻¹ ou signal / min |
| Segmented | phaseN_doubling_time / halving_time | ln 2 / pente (log seulement) | min |
| Derivative | max_rate, time_max_rate | plus forte hausse et son temps | signal / min, min |
| Derivative | max_decline_rate, time_max_decline | plus forte baisse (lyse) et son temps | signal / min, min |
| Derivative | peak_value, time_peak, final_value | maximum, son temps, valeur finale | signal, min |
| Derivative | drop_from_peak_percent | baisse du pic à la fin | % |
| Derivative | auc | aire sous la courbe (trapèzes) | signal × min |
| Derivative | mu_max, time_mu_max | taux spécifique maximal d ln(OD)/dt et son temps | min⁻¹, min |
| Derivative | doubling_time | ln 2 / mu_max | min |
| Derivative | lag_time | latence, méthode de la tangente | min |

## Exporter et rédiger les Méthodes

L’onglet Export propose : valeurs résumées et qualité de l’ajustement, données complètes, comparaison des modèles, phases segmentées, paramètres par puits (avec métadonnées et expérience), tests statistiques (tous paramètres, selon le niveau de réplicats choisi) et courbes lissées et dérivées, en CSV, Excel ou PDF.

Le **paragraphe Méthodes** est rédigé à partir des réglages réellement utilisés : nombre de puits et d’expériences, fenêtres, correction du blanc et de référence, modèles, nombre de ruptures retenu, lissage, tests statistiques, versions des logiciels et références. Lisez-le dans l’onglet Export, puis téléchargez-le en Markdown ou en texte. **Il doit être relu** : CuRveR ne connaît ni vos souches, ni le milieu, ni l’appareil. Si vous modifiez des réglages, relancez l’analyse : le texte suit le dernier calcul.

## Visites guidées avec les jeux de démonstration

**Plaque unique (OD + GFP, quatre formes de courbes).** Import → *Jeux de démonstration* → *Plaque unique*. Conditions et blanc sont préremplis. Lancez l’analyse.

1. Le bandeau orange signale *OD / Diauxie*, *Lysis* et *Lysis_delayed* : Richard est inadapté, *Sigmoid* ne l’est pas. Dans la comparaison des modèles, *GFP / Sigmoid* affiche *Richard meilleur · léger écart* : la GFP démarre après la croissance, sa courbe est un peu asymétrique.
2. Vue **Segments** : trois phases par condition ; la lyse de *Lysis_delayed* commence et se termine plus tard.
3. Vue **Statistiques** : paramètre `Segmented · phase3_start`, référence *Lysis* : *Lysis_delayed* finit sa lyse environ 260 min plus tard.
4. Vue **Dérivée** : la plus forte baisse de *Lysis* est plus raide que celle de *Lysis_delayed*.

**Trois expériences (souche sauvage et rapporteur GFP, trois doses).** Import → *Jeux de démonstration* → *Trois expériences*. Les trois fichiers sont importés comme expériences indépendantes ; le plan de plaque, le blanc *point par point* et la souche de référence *wt* appariée par `treatment_mM` sont préremplis.

1. Barre latérale : *63 puits · 6 conditions · 3 expériences* (le blanc n’est pas compté) et la description de la correction.
2. Vue **Dérivée → Taux spécifique** : 50 mM croît plus tard et plus lentement.
3. Vue **Statistiques**, `Derivative · lag_time`, référence *wt_0*, panneaux par *strain* : en *Biologiques*, seul 50 mM est significatif (*) ; passez en *Techniques* : les étoiles se multiplient (***), illustration de la pseudo-réplication.
4. Signal **GFP**, `Segmented · phase2_start`, référence *gfp_0* : l’expression démarre plus tard avec la dose ; les conditions *wt* n’apparaissent plus (référence soustraite).
5. Export → lisez le **paragraphe Méthodes**.

Les valeurs vraies utilisées pour simuler ces données sont dans `truth.csv` (dossier `extdata` du package).

## Problèmes fréquents

- **« au moins cinq temps distincts et un signal variable »** : la fenêtre est trop courte ou le puits est plat (blanc mal désigné ?).
- **« Segmented regression did not converge »** : trop de ruptures pour la fenêtre ; réduisez le maximum, passez en mode guidé ou élargissez la fenêtre.
- **Valeurs négatives après correction** : le blanc est plus haut que l’échantillon ; vérifiez les puits blancs et le mode de correction.
- **Temps de doublement aberrant** : vérifiez l’unité de temps (minutes) et que l’OD est bien en échelle log.
- **Les étoiles changent entre Biologiques et Techniques** : c’est attendu ; rapportez le niveau biologique.
- **Résultats grisés « relancez l’analyse »** : un réglage a changé depuis le dernier calcul ; l’export est bloqué jusqu’au nouveau calcul.
