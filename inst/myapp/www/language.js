const translations={"Analyse scientifique": "Scientific analysis", "Votre analyse": "Your analysis", "Import → Conditions → Fenêtres → Résultats": "Import → Conditions → Windows → Results", "Fonction de coût": "Loss function", "Graine reproductible": "Random seed", "Modèle : Richard · Optimisation : évolution différentielle": "Model: Richard · Optimizer: differential evolution", "Lancer l’analyse": "Run analysis", "Annuler": "Cancel", "Le temps conserve l’unité du fichier. Les blancs sont soustraits selon le calcul historique.": "Excel times are converted to minutes. Blanks are subtracted using the historical calculation.", "Fichiers et préparation": "Files and preparation", "Aperçu": "Overview", "Exporter l’aperçu PDF": "Download overview PDF", "Réplicats et blancs": "Replicates and blanks", "Fenêtres": "Time windows", "Sélectionnez une zone du graphique ou saisissez ses bornes": "Select a region on the graph or enter its limits", "Résultats": "Results", "Courbes": "Curves", "Vue": "View", "Paramètres": "Parameters", "Paramètre": "Parameter", "Afficher": "Show", "Ajustement": "Fit", "Moyenne": "Mean", "Écart-type (halo)": "Standard deviation (ribbon)", "Écart-type (barres)": "Standard deviation (bars)", "Zoom sur la zone sélectionnée": "Zoom to selected region", "Qualité": "Quality", "Données": "Data", "Aperçu limité aux 200 premières lignes ; export complet disponible.": "Preview limited to the first 200 rows; full export available.", "Résultats et reproductibilité": "Results and reproducibility", "Données CSV": "Data CSV", "Paramètres CSV": "Parameters CSV", "Qualité CSV": "Quality CSV", "Configuration YAML": "Settings YAML", "Format de figure": "Figure format", "Largeur (cm)": "Width (cm)", "Hauteur (cm)": "Height (cm)", "Résolution (dpi)": "Resolution (dpi)", "Exporter la figure": "Download figure", "Aide": "Help", "Un parcours guidé": "A guided workflow", "Ajoutez chaque signal, affectez les puits aux conditions, puis choisissez les fenêtres avant de lancer le calcul. Une erreur ne remplace pas les résultats précédents.": "Import the signals, assign wells to conditions, then choose time windows before running the analysis. An error does not replace previous results.", "Les paramètres de calcul et la graine sont exportables. Les fichiers restent dans la session ; aucune sauvegarde permanente n’est effectuée.": "Analysis settings and the seed can be exported. Files remain in the session; no permanent storage is performed.", "L’interface historique reste accessible avec CuRveR::run_curver(legacy = TRUE). Les options historiques incomplètes ne sont pas présentées comme des modèles validés dans cette interface.": "The historical interface remains available through CuRveR::run_curver(legacy = TRUE). Incomplete historical options are not presented as validated models here.", "Importer des fichiers": "Upload files", "Fichier à analyser": "File to analyze", "Feuille OD": "OD sheet", "Feuille signal": "Signal sheet", "Colonne temps": "Time column", "Les puits sont détectés automatiquement, sans les colonnes de température. Les temps Excel sont exprimés en minutes écoulées depuis la première mesure de chaque feuille.": "Wells are detected automatically; temperature columns are excluded. Excel times are shown in minutes elapsed since the first measurement in each sheet.", "Importer OD + signal": "Import OD + signal", "Nouvelle analyse": "New analysis", "Afficher dans le tableau": "Table preview", "Aucun signal ajouté.": "No signals imported.", "Nom": "Name", "Réplicats": "Replicates", "Blancs": "Blanks", "Enregistrer / renommer": "Save / rename", "Nouvelle condition": "New condition", "Supprimer": "Delete", "Importer une configuration YAML": "Import conditions YAML", "Exporter YAML": "Download YAML", "Puits": "Well", "Appliquer à tous les puits et signaux": "Apply to all wells and signals", "Début": "Start", "Fin": "End", "Appliquer la fenêtre": "Apply time window", "Prêt. Ajoutez un signal pour commencer.": "Ready. Import signals to begin.", "Aucune donnée": "No data", "Analyse en cours dans un processus séparé…": "Analysis running in a separate process…", "Analyse terminée.": "Analysis complete.", "Analyse annulée.": "Analysis cancelled.", "Analyse non lancée.": "Analysis not started.", "Échec de l’analyse ; résultats précédents conservés.": "Analysis failed; previous results retained.", "Paramètres modifiés : relancez l’analyse avant export.": "Settings changed: rerun analysis before exporting.", "OD et signal importés. Vous pouvez définir les conditions.": "OD and signal imported. You can now define conditions.", "Une analyse est déjà en cours.": "An analysis is already running.", "Choisissez deux feuilles distinctes.": "Choose two different sheets.", "Graine invalide.": "Invalid seed.", "Nommez la condition.": "Enter a condition name.", "Ce nom existe déjà.": "This name already exists.", "Le début doit précéder la fin.": "Start must be before end.", "Nouvelle": "New", "Browse...": "Browse..."};

translations["Jeux de démonstration"]="Demo datasets";
translations["Plaque unique : 4 formes de courbes (OD + GFP)"]="Single plate: 4 curve shapes (OD + GFP)";
translations["Trois expériences : sauvage / GFP, 3 doses"]="Three experiments: wild type / GFP, 3 doses";
translations["Les conditions et réglages sont préremplis. Suivez ensuite la visite guidée dans l’onglet Aide."]="Conditions and settings are prefilled. Then follow the guided tour in the Help tab.";
translations["Importer des fichiers"]="Upload files";
translations["Méthodes — à relire avant export"]="Methods — check before export";
translations["Télécharger (Markdown)"]="Download (Markdown)";
translations["Télécharger (texte)"]="Download (text)";
translations["Début"]="Start";
translations["Importer tous les fichiers chargés comme expériences indépendantes (réplicats biologiques)"]="Import all uploaded files as independent experiments (biological replicates)";
translations["Chaque fichier devient une plaque : ses puits sont nommés « fichier:puits » (ex. Exp2:C3). Les fichiers doivent avoir la même colonne temps et les mêmes noms de feuilles. Les mêmes positions sur chaque plaque forment une condition."]="Each file becomes a plate: its wells are named “file:well” (e.g. Exp2:C3). Files must share the time column and sheet names. The same positions on every plate form one condition.";
translations["Correction du blanc"]="Blank correction";
translations["Moyenne du blanc (historique)"]="Blank mean (historical)";
translations["Point par point (même temps)"]="Point by point (same time)";
translations["Minimum de chaque courbe"]="Minimum of each curve";
translations["Point par point : utile si le blanc dérive (condensation, évaporation, fluorescence du milieu). Minimum de chaque courbe : ne nécessite pas de puits blanc. Avec plusieurs expériences, le blanc est calculé plaque par plaque."]="Point by point: useful when the blank drifts (condensation, evaporation, medium fluorescence). Minimum of each curve: needs no blank well. With several experiments, the blank is computed plate by plate.";
translations["Souche(s) de référence pour la fluorescence"]="Reference strain(s) for fluorescence";
translations["Apparier la référence par"]="Match reference by";
translations["La référence (ex. souche parentale non fluorescente) est soustraite point par point des signaux autres que l’OD, après le blanc, plaque par plaque. Avec un appariement, chaque condition utilise la référence ayant la même valeur de métadonnée (ex. même traitement)."]="The reference (e.g. non-fluorescent parent strain) is subtracted point by point from signals other than OD, after the blank, plate by plate. With matching, each condition uses the reference with the same metadata value (e.g. same treatment).";
translations["Métadonnées (clé=valeur ; …)"]="Metadata (key=value; …)";
translations["Importer un plan de plaque (CSV)"]="Import a plate layout (CSV)";
translations["Modèle de plan de plaque (CSV)"]="Plate layout template (CSV)";
translations["Plan de plaque : colonnes well et condition, plate facultative, toute autre colonne devient une métadonnée (strain, traitement…). Sans colonne plate, une position s’applique à toutes les expériences. Une condition nommée Blank devient le blanc commun."]="Plate layout: well and condition columns, optional plate; any other column becomes metadata (strain, treatment…). Without a plate column, a position applies to all experiments. A condition named Blank becomes the shared blank.";
translations["Options des modules (segments, dérivée)"]="Module options (segments, derivative)";
translations["Lissage de la dérivée"]="Derivative smoothing";
translations["Automatique (validation croisée)"]="Automatic (cross-validation)";
translations["Léger"]="Light";
translations["Moyen"]="Medium";
translations["Fort"]="Strong";
translations["Dérivée"]="Derivative";
translations["Grandeur"]="Quantity";
translations["Dérivée du signal"]="Signal derivative";
translations["Taux spécifique (OD)"]="Specific rate (OD)";
translations["Signal lissé"]="Smoothed signal";
translations["Réplicats"]="Replicates";
translations["Biologiques (moyenne par expérience)"]="Biological (mean per experiment)";
translations["Techniques (puits)"]="Technical (wells)";
translations["Panneaux par"]="Panels by";
translations["Réplicats biologiques : les puits de chaque expérience (fichier) sont d’abord moyennés, n = nombre d’expériences. Réplicats techniques : n = nombre de puits ; sur une seule plaque, les tests ne décrivent que la variabilité technique. Auto choisit biologique dès qu’une condition a été mesurée dans au moins deux expériences. IC à 95 % (loi de Student), test de Welch, correction de Holm, g de Hedges."]="Biological replicates: wells of each experiment (file) are averaged first, n = number of experiments. Technical replicates: n = number of wells; on a single plate, tests only describe technical variability. Auto picks biological as soon as a condition was measured in at least two experiments. 95% CI (Student), Welch test, Holm correction, Hedges' g.";
translations["Courbes lissées et dérivées"]="Smoothed curves and derivatives";
translations["Analyse — Richard, régression segmentée et statistiques"]="Analysis — Richard, segmented regression and statistics";
translations["Options de la régression segmentée"]="Segmented regression options";
translations["Échelle"]="Scale";
translations["Auto : log pour l’OD, linéaire pour les autres signaux"]="Auto: log for OD, linear for other signals";
translations["Logarithmique pour tous les signaux"]="Logarithmic for all signals";
translations["Linéaire pour tous les signaux"]="Linear for all signals";
translations["Points de rupture"]="Breakpoints";
translations["Automatique (BIC)"]="Automatic (BIC)";
translations["Nombre fixe"]="Fixed number";
translations["Guidé (temps initiaux)"]="Guided (initial times)";
translations["Maximum de ruptures"]="Maximum breakpoints";
translations["Nombre de ruptures"]="Number of breakpoints";
translations["Temps initiaux (min, séparés par des virgules)"]="Initial times (min, comma-separated)";
translations["Ajuster aussi Richard puits par puits (nécessaire aux statistiques sur Richard, plus long)"]="Also fit Richard well by well (needed for Richard statistics, slower)";
translations["Segments"]="Segments";
translations["Statistiques"]="Statistics";
translations["Paramètre testé"]="Tested parameter";
translations["Condition de référence"]="Reference condition";
translations["Comparaisons"]="Comparisons";
translations["Contre la référence"]="Against reference";
translations["Toutes les paires"]="All pairs";
translations["Comparaison des modèles (Richard vs segments)"]="Model comparison (Richard vs segments)";
translations["ΔAICc = AICc(Richard) − AICc(segments) : > 10 favorise les segments, < −10 favorise Richard. Résidus structurés : test des runs p < 0,01 et écart systématique maximal (résidu moyen par temps) > 5 % de l’amplitude du signal, ce qui indique que le modèle rate une phase. Les deux modèles sont évalués sur les mêmes points, en unités du signal. « Léger écart » : Richard reste le meilleur modèle mais s’écarte de plus de 5 % ; ses paramètres restent utilisables. Toutes les colonnes sont dans l’export."]="ΔAICc = AICc(Richard) − AICc(segments): > 10 favours segments, < −10 favours Richard. Structured residuals: runs test p < 0.01 and largest systematic deviation (mean residual per time) > 5% of the signal amplitude, meaning the model misses a phase. Both models are evaluated on the same points, in signal units. “Slight deviation”: Richard remains the best model but deviates by more than 5%; its parameters remain usable. Every column is in the export.";
translations["Phases de la régression segmentée"]="Segmented regression phases";
translations["Statistiques entre conditions"]="Statistics between conditions";
translations["n = nombre de puits. Des puits d’une même plaque sont des réplicats techniques : les tests décrivent alors la variabilité technique, pas la reproductibilité biologique. IC à 95 % (loi de Student), test de Welch, correction de Holm, g de Hedges."]="n = number of wells. Wells from one plate are technical replicates: tests then describe technical variability, not biological reproducibility. 95% CI (Student), Welch test, Holm correction, Hedges' g.";
translations["Comparaison des modèles"]="Model comparison";
translations["Phases segmentées"]="Segmented phases";
translations["Paramètres par puits"]="Parameters by well";
translations["Tests statistiques"]="Statistical tests";
translations["Feuille de signal facultative"]="Optional signal sheet";
translations["Importer les données"]="Import data";
translations["OD importée. Vous pouvez définir les conditions."]="OD imported. You can now define conditions.";
translations["Nombre de réplicats techniques"]="Number of technical replicates";
translations["Changer ce nombre recrée les groupes par ligne et conserve le groupe blanc sélectionné."]="Changing this number regenerates groups by row and keeps the selected blank group.";
translations["Aucun"]="None";
translations["Le groupe blanc est exclu des ajustements. Sa moyenne est soustraite à chaque condition pour chaque signal."]="The blank group is excluded from fitting. Its mean is subtracted from each condition for each signal.";
translations["Groupe blanc commun"]="Shared blank group";
translations["Renommez le groupe et ajustez ses puits, puis enregistrez. Un puits ajouté est déplacé depuis son ancien groupe."]="Rename the group and adjust its wells, then save. Added wells are moved from their previous group.";
translations["La sélection sur le graphique est enregistrée automatiquement. Pour des bornes saisies au clavier, cliquez sur Appliquer."]="Graph selections are saved automatically. For limits entered by keyboard, click Apply.";
translations["La sélection graphique et les bornes saisies sont enregistrées automatiquement. Cocher la case applique immédiatement la fenêtre affichée à tous les puits et signaux."]="Graph selections and typed limits are saved automatically. Checking the box immediately applies the displayed window to all wells and signals.";
translations["Analyse — Modèle de Richard (4 paramètres)"]="Analysis — Richard model (4 parameters)";
translations["Modèle : Richard · Optimisation : évolution différentielle · Coût : LAD"]="Model: Richard · Optimizer: differential evolution · Loss: LAD";
translations["Options du graphique"]="Plot options";
translations["Valeurs résumées et qualité de l’ajustement"]="Summarized values and fit quality";
translations["Données complètes"]="Complete data";
translations["Lignes par page"]="Rows per page";
translations["Modèle : Richard · Optimisation : évolution différentielle et raffinement borné · Coût : LAD"]="Model: Richard · Optimizer: differential evolution and bounded refinement · Loss: LAD";
translations["Afficher les valeurs corrigées négatives"]="Show negative corrected values";
translations["Enregistrer le graphique"]="Save plot";
translations["Options de l’image"]="Image options";
translations["Tableaux de résultats"]="Results tables";
translations["Aucune"]="None";
translations["Format non pris en charge."]="Unsupported format.";
translations["Fichier vide ou séparateur incorrect."]="Empty file or wrong separator.";
translations["Colonne temps absente de cette feuille."]="Time column missing from this sheet.";
translations["Ne mélangez pas Excel et CSV : tous les fichiers doivent avoir le même format."]="Do not mix Excel and CSV: all files must have the same format.";
translations["Choisissez un signal, une colonne temps et des mesures distinctes."]="Choose a signal, a time column and distinct measurement columns.";
translations["Colonnes absentes du fichier."]="Columns missing from the file.";
translations["Temps et mesures doivent être numériques. Vérifiez le séparateur et les décimales."]="Time and measurements must be numeric. Check the separator and decimal mark.";
translations["Le temps contient des valeurs manquantes ou infinies."]="Time contains missing or infinite values.";
translations["Le temps doit être trié dans l’ordre croissant."]="Time must be sorted in increasing order.";
translations["Les mesures contiennent des valeurs manquantes ou infinies."]="Measurements contain missing or infinite values.";
translations["La configuration doit contenir des conditions nommées et uniques."]="The configuration must contain named, unique conditions.";
translations["Chaque condition doit définir replicates et blanks."]="Each condition must define replicates and blanks.";
translations["Chaque condition nécessite des réplicats valides, distincts de ses blancs."]="Each condition needs valid replicates, distinct from its blanks.";
translations["Fonction de coût inconnue."]="Unknown loss function.";
translations["Fenêtres manquantes."]="Missing time windows.";
translations["Résultats obsolètes : relancez l’analyse."]="Results are out of date: rerun the analysis.";
translations["Rechercher"]="Search";
translations["Résumé par condition"]="Summary by condition";
translations["Test global"]="Global test";
// Messages built in R with numbers or names: translated by pattern.
const patterns=[
 [/^(\d+) puits · (\d+) expérience\(s\) · conditions et réglages préremplis\.$/,"$1 wells · $2 experiment(s) · conditions and settings prefilled."],
 [/^(\d+) expériences : (.*)$/,"$1 experiments: $2"],
 [/^(\d+) conditions importées depuis le plan de plaque\.$/,"$1 conditions imported from the plate layout."],
 [/^(.*) : au moins cinq temps distincts et un signal variable sont nécessaires\.$/,"$1: at least five distinct time points and a varying signal are required."],
 [/^Lecture impossible : (.*)$/,"Cannot read file: $1"],
 [/^(\d+) signal\(s\), (\d+) puits\.$/,"$1 signal(s), $2 wells."]
];
function english(fr){if(translations[fr])return translations[fr];for(const [re,en] of patterns)if(re.test(fr))return fr.replace(re,en);return null;}
(()=>{
let language='en';
const original=new WeakMap();
function translate(){
 const selector=document.getElementById('language');language=selector?.value||'en';
 document.documentElement.lang=language;
 const walker=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);
 let node;
 while(node=walker.nextNode()){
  if(node.parentElement.closest('script,style,textarea,td'))continue;
  const text=node.textContent.trim();
  let fr=original.get(node);
  if(!fr || (text!==fr && text!==english(fr))){
   if(english(text)) fr=text;
   else {const entry=Object.entries(translations).find(([a,b])=>b===text);fr=entry?.[0];}
   if(fr)original.set(node,fr);
  }
  if(fr){const next=language==='en'?english(fr):fr;if(text!==next)node.textContent=node.textContent.replace(text,next);}
 }
 document.querySelectorAll('[placeholder]').forEach(el=>{if(el.closest('.curver-search-panel'))return;
  if(el.dataset.phFr===undefined){const p=el.getAttribute('placeholder');const e=Object.entries(translations).find(([a,b])=>b===p);el.dataset.phFr=e?e[0]:p;}
  const fr=el.dataset.phFr;const next=language==='en'?(english(fr)||fr):fr;if(el.getAttribute('placeholder')!==next)el.setAttribute('placeholder',next);
 });
}
function start(){translate();document.addEventListener('change',e=>{if(e.target.id==='language')translate()});
 new MutationObserver(()=>{translate()}).observe(document.body,{childList:true,subtree:true,characterData:true});}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();

$(document).on('shiny:connected',()=>{
 Shiny.addCustomMessageHandler('curver-overview-resize',(message)=>{setTimeout(()=>window.dispatchEvent(new Event('resize')),200)});
});

// Capture the series at edit time: delayed edits cannot leak into another well.
(()=>{
 const pending=new Map();
 function capture(){
  const left=document.getElementById('windows-left'),right=document.getElementById('windows-right');
  if(!left||!right||left.value===''||right.value==='')return null;
  return {left:Number(left.value),right:Number(right.value),
   signal:document.getElementById('windows-signal')?.value,
   well:document.getElementById('windows-well')?.value,
   all:document.getElementById('windows-all')?.checked===true,nonce:Date.now()};
 }
 function send(edit){if(edit?.signal&&edit?.well&&window.Shiny)Shiny.setInputValue('windows-bounds_edit',edit,{priority:'event'});}
 document.addEventListener('input',event=>{
  if(!event.isTrusted||!['windows-left','windows-right'].includes(event.target.id))return;
  const edit=capture();if(!edit)return;const key=edit.signal+'|'+edit.well;
  clearTimeout(pending.get(key));pending.set(key,setTimeout(()=>{pending.delete(key);send(edit)},400));
 });
 document.addEventListener('change',event=>{
  if(event.target.id==='windows-all'){
   for(const timer of pending.values())clearTimeout(timer);pending.clear();
   const edit=capture();if(edit)send(edit);
  }
 });
})();

// Bilingual tooltips for the "?" marks (data-tip-fr / data-tip-en), on hover and keyboard focus.
(()=>{
 const lang=()=>document.getElementById('language')?.value||'en';
 const text=el=>el.getAttribute('data-tip-'+lang())||el.getAttribute('data-tip-en');
 function show(el){
  const t=text(el);el.setAttribute('aria-label',t);el.removeAttribute('title');
  if(!window.bootstrap?.Tooltip){el.title=t;return;}
  let tip=bootstrap.Tooltip.getInstance(el);
  if(tip && el.dataset.tipLang!==lang()){tip.dispose();tip=null;}
  if(!tip){el.dataset.tipLang=lang();tip=new bootstrap.Tooltip(el,{title:t,container:'body',placement:'top',trigger:'manual',customClass:'curver-tooltip'});}
  tip.show();
 }
 const hide=el=>window.bootstrap?.Tooltip?.getInstance(el)?.hide();
 const tipOf=e=>e.target?.closest?.('.curver-tip');
 document.addEventListener('mouseover',e=>{const el=tipOf(e);if(el)show(el)});
 document.addEventListener('mouseout',e=>{const el=tipOf(e);if(el)hide(el)});
 document.addEventListener('focusin',e=>{const el=tipOf(e);if(el)show(el)});
 document.addEventListener('focusout',e=>{const el=tipOf(e);if(el)hide(el)});
 document.addEventListener('keydown',e=>{if(e.key==='Escape')document.querySelectorAll('.curver-tip').forEach(hide)});
 // A "?" inside a checkbox or radio label must not toggle the input.
 document.addEventListener('click',e=>{if(tipOf(e)){e.preventDefault();e.stopPropagation();}},true);
})();
