modern_ui <- function() bslib::page_navbar(
  title=shiny::tagList(shiny::div(style="display:inline-block;margin-right:14px",shiny::tags$select(id="language",class="shiny-input-select form-select",`aria-label`="Language / Langue",shiny::tags$option(value="en",selected="selected","EN"),shiny::tags$option(value="fr","FR"))),"CuRveR 2.1"),id="page",theme=bslib::bs_theme(version=5, bootswatch="flatly",primary="#00284B",success="#00284B",base_font="system-ui"),
  header=shiny::tagList(shiny::tags$link(rel="stylesheet",href="curver/app.css"),shiny::tags$script(src="curver/language.js"),shiny::tags$script(src="curver/search.js"),shiny::tags$style(shiny::HTML("body{background:#f3f6f8}.bslib-card{border:0;box-shadow:0 2px 12px #1232}.navbar{border-bottom:3px solid #00284B}.navbar .nav-link{color:#fff!important}.navbar .nav-link.active,.navbar .nav-link[aria-selected=true]{color:#00284B!important;background:#fff!important;border-radius:6px;font-weight:600}.navbar .nav-link:focus-visible{outline:2px solid #fff;outline-offset:3px}.shiny-output-error-validation{color:#9c3c19}.form-control{border-radius:6px}table{font-variant-numeric:tabular-nums}#conditions .shiny-options-group{display:flex;flex-wrap:wrap;gap:8px 18px}#conditions .form-check{margin:0}"))),
  sidebar=bslib::sidebar(title="Votre analyse",width=290,
    shiny::p("Import → Conditions → Fenêtres → Résultats"),
    shiny::textOutput("counts"),shiny::hr(),
    shiny::textOutput("status"),shiny::uiOutput("correction_description")),
  bslib::nav_panel("Import",bslib::card(bslib::card_header("Fichiers et préparation"),web_import_ui("import"))),
  bslib::nav_panel("Aperçu",bslib::card(fill=FALSE,
    bslib::card_body(fillable=FALSE,shiny::uiOutput("overview_container")),
    bslib::card_footer(shiny::downloadButton("overview_export","Exporter l’aperçu PDF")))),
  bslib::nav_panel("Conditions",bslib::card(bslib::card_header("Réplicats et blancs"),web_conditions_ui("conditions"))),
  bslib::nav_panel("Fenêtres",bslib::card(fill=FALSE,bslib::card_header("Sélectionnez une zone du graphique ou saisissez ses bornes"),bslib::card_body(fillable=FALSE,web_windows_ui("windows")))),
  bslib::nav_panel("Résultats",bslib::card(fill=FALSE,
    bslib::card_header("Analyse — Richard, régression segmentée et statistiques"),
    bslib::card_body(fillable=FALSE,
      shiny::p("Modèle : Richard · Optimisation : évolution différentielle et raffinement borné · Coût : LAD"),
      shiny::tags$details(class="segment-options",shiny::tags$summary("Options des modules (segments, dérivée)"),
        shiny::div(style="display:flex;gap:18px;flex-wrap:wrap;align-items:flex-end;",
          shiny::selectInput("seg_scale",web_label("Échelle","seg_scale"),c("Auto : log pour l’OD, linéaire pour les autres signaux"="auto","Logarithmique pour tous les signaux"="log","Linéaire pour tous les signaux"="linear"),width="360px"),
          shiny::selectInput("seg_mode",web_label("Points de rupture","seg_mode"),c("Automatique (BIC)"="auto","Nombre fixe"="fixed","Guidé (temps initiaux)"="guided"),width="220px"),
          shiny::conditionalPanel("input.seg_mode == 'auto'",shiny::numericInput("seg_max",web_label("Maximum de ruptures","seg_max"),2,min=1,max=4,step=1,width="170px")),
          shiny::conditionalPanel("input.seg_mode == 'fixed'",shiny::numericInput("seg_k","Nombre de ruptures",2,min=0,max=4,step=1,width="170px")),
          shiny::conditionalPanel("input.seg_mode == 'guided'",shiny::textInput("seg_guesses",web_label("Temps initiaux (min, séparés par des virgules)","seg_guesses"),"",placeholder="180, 480",width="280px"))),
        shiny::selectInput("deriv_smooth",web_label("Lissage de la dérivée","deriv_smooth"),c("Automatique (validation croisée)"="auto","Léger"="0.5","Moyen"="0.75","Fort"="1"),width="260px"),
        shiny::checkboxInput("per_well_richard",web_label("Ajuster aussi Richard puits par puits (nécessaire aux statistiques sur Richard, plus long)","per_well"),TRUE)),
      shiny::div(style="display:flex;gap:12px;flex-wrap:wrap;margin-bottom:16px;",
        shiny::actionButton("run","Lancer l’analyse",class="btn-primary"),shiny::actionButton("cancel","Annuler"),web_tip("run")),
      shiny::div(style="display:flex;gap:24px;flex-wrap:wrap;align-items:center;",
        shiny::div(style="flex:1 1 220px;",shiny::selectInput("signal",web_label("Signal","signal"),NULL,width="100%")),
        shiny::div(style="flex:2 1 360px;",shiny::radioButtons("plot_type",web_label("Vue","view"),choices=c("Courbes"="curves","Paramètres"="metrics","Annotations"="annotations","Segments"="segments","Dérivée"="derivative","Statistiques"="stats"),selected="curves",inline=TRUE))),
      shiny::checkboxGroupInput("conditions",web_label("Conditions","conditions"),choices=NULL,inline=TRUE),
      shiny::conditionalPanel("input.plot_type == 'metrics'",shiny::selectInput("metric","Paramètre",c("r_max","p_max","p_min","s"))),
      shiny::conditionalPanel("input.plot_type == 'derivative'",shiny::radioButtons("deriv_quantity",web_label("Grandeur","deriv_quantity"),c("Dérivée du signal"="derivative","Taux spécifique (OD)"="specific_rate","Signal lissé"="smooth"),inline=TRUE)),
      shiny::conditionalPanel("input.plot_type == 'stats'",shiny::div(style="display:flex;gap:18px;flex-wrap:wrap;",
        shiny::radioButtons("stat_level",web_label("Réplicats","stat_level"),c("Auto"="auto","Biologiques (moyenne par expérience)"="biological","Techniques (puits)"="technical"),inline=TRUE),
        shiny::selectInput("stat_facet",web_label("Panneaux par","stat_facet"),c("Aucun"=""),width="200px"),
        shiny::selectInput("stat_param",web_label("Paramètre testé","stat_param"),NULL,width="300px"),
        shiny::selectInput("stat_reference",web_label("Condition de référence","stat_reference"),NULL,width="220px"),
        shiny::radioButtons("stat_mode",web_label("Comparaisons","stat_mode"),c("Contre la référence"="reference","Toutes les paires"="pairwise"),inline=TRUE)),
        shiny::uiOutput("stat_param_help")),
      shiny::tags$details(shiny::tags$summary("Options du graphique"),
        shiny::checkboxGroupInput("features","Afficher",choices=c("Points"="points","Ajustement"="fit","Moyenne"="mean","Écart-type (halo)"="sd","Écart-type (barres)"="bars","p_max","p_min","s","r_max"),selected=c("points","fit","mean","sd"),inline=TRUE),
        shiny::checkboxInput("use_zoom",web_label("Zoom sur la zone sélectionnée","zoom"),FALSE),
        shiny::checkboxInput("show_negative",web_label("Afficher les valeurs corrigées négatives","show_negative"),FALSE)),
      shiny::div(style="height:550px;min-height:550px;flex-shrink:0;",shiny::plotOutput("result_plot",height="550px",fill=FALSE,brush=shiny::brushOpts("zoom",direction="x"))),
      shiny::div(class="plot-save-panel",
        shiny::div(class="plot-save-toolbar",
          shiny::div(class="plot-save-format",shiny::tags$label(class="visually-hidden",`for`="format","Image format"),
            shiny::selectInput("format",NULL,c("PNG"="png","PDF"="pdf","SVG"="svg","JPEG"="jpeg","TIFF"="tiff","EPS"="eps","PS"="ps","BMP"="bmp"),selected="png",width="110px")),
          shiny::downloadButton("figure","Enregistrer le graphique",class="btn-sm btn-primary")),
        shiny::tags$details(class="plot-save-options",shiny::tags$summary("Options de l’image"),
          shiny::div(class="plot-save-dimensions",
            shiny::numericInput("width","Largeur (cm)",18,min=1,max=100),shiny::numericInput("height","Hauteur (cm)",12,min=1,max=100),shiny::numericInput("dpi","Résolution (dpi)",300,min=72,max=1200)))),
      shiny::textOutput("negative_note"),
      shiny::uiOutput("model_alert"),
      shiny::tags$details(shiny::tags$summary("Comparaison des modèles (Richard vs segments)"),
        shiny::div(class="result-table compact-table",shiny::tableOutput("comparison")),
        shiny::p(class="small text-muted","ΔAICc = AICc(Richard) − AICc(segments) : > 10 favorise les segments, < −10 favorise Richard. Résidus structurés : test des runs p < 0,01 et écart systématique maximal (résidu moyen par temps) > 5 % de l’amplitude du signal, ce qui indique que le modèle rate une phase. Les deux modèles sont évalués sur les mêmes points, en unités du signal. « Léger écart » : Richard reste le meilleur modèle mais s’écarte de plus de 5 % ; ses paramètres restent utilisables. Toutes les colonnes sont dans l’export.")),
      shiny::tags$details(shiny::tags$summary("Phases de la régression segmentée"),
        shiny::uiOutput("phases_context"),shiny::div(class="result-table",shiny::tableOutput("phases"))),
      shiny::tags$details(shiny::tags$summary("Statistiques entre conditions"),
        shiny::p(class="small text-muted","Réplicats biologiques : les puits de chaque expérience (fichier) sont d’abord moyennés, n = nombre d’expériences. Réplicats techniques : n = nombre de puits ; sur une seule plaque, les tests ne décrivent que la variabilité technique. Auto choisit biologique dès qu’une condition a été mesurée dans au moins deux expériences. IC à 95 % (loi de Student), test de Welch, correction de Holm, g de Hedges."),
        shiny::uiOutput("stat_context"),
        shiny::div(class="result-table",shiny::h6("Résumé par condition"),shiny::tableOutput("stat_summary"),
          shiny::h6("Test global"),shiny::tableOutput("stat_global"),shiny::h6("Comparaisons"),shiny::tableOutput("stat_tests"))),
      shiny::tags$details(shiny::tags$summary("Valeurs résumées et qualité de l’ajustement"),
      shiny::div(style="overflow:auto;max-height:420px;",shiny::tableOutput("parameters"))),
      shiny::tags$details(shiny::tags$summary("Données complètes"),
      shiny::div(style="display:flex;gap:20px;flex-wrap:wrap;",
        shiny::selectInput("data_size","Lignes par page",c(50,100,200),selected=50),
        shiny::numericInput("data_page","Page",1,min=1,step=1)),
      shiny::textOutput("data_count"),
      shiny::div(style="overflow:auto;max-height:500px;",shiny::tableOutput("data")))))),
  bslib::nav_panel("Export",bslib::card(fill=FALSE,bslib::card_header("Tableaux de résultats"),
    bslib::card_body(fillable=FALSE,
      shiny::selectInput("table_format",web_label("Format","export_format"),c("CSV"="csv","Excel (.xlsx)"="xlsx","PDF"="pdf")),
      shiny::downloadButton("params","Valeurs résumées et qualité de l’ajustement"),
      shiny::downloadButton("csv","Données complètes"),
      shiny::downloadButton("comparison_export","Comparaison des modèles"),
      shiny::downloadButton("phases_export","Phases segmentées"),
      shiny::downloadButton("wells_export","Paramètres par puits"),
      shiny::downloadButton("stats_export","Tests statistiques"),
      shiny::downloadButton("derivative_export","Courbes lissées et dérivées"))),
    bslib::card(fill=FALSE,bslib::card_header(web_label("Méthodes — à relire avant export","methods")),
      bslib::card_body(fillable=FALSE,
        shiny::uiOutput("methods_preview"),
        shiny::div(style="display:flex;gap:12px;flex-wrap:wrap;",
          shiny::downloadButton("methods_md","Télécharger (Markdown)"),
          shiny::downloadButton("methods_txt","Télécharger (texte)"))))),
  bslib::nav_panel("Aide",bslib::card(fill=FALSE,bslib::card_body(fillable=FALSE,shiny::uiOutput("section_help")))),
  bslib::nav_spacer(),
  bslib::nav_item(shiny::tags$button(id="curver-search-button",type="button",class="btn btn-sm curver-search-button",`aria-label`="Search (Ctrl+F)",title="Search (Ctrl+F)",
    shiny::HTML('<svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><circle cx="6.5" cy="6.5" r="5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M10.3 10.3 15 15" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>'),
    shiny::span(class="curver-search-label","Rechercher"),shiny::tags$kbd("Ctrl F")))
)

modern_server <- function(input,output,session) {
  data <- web_import_server("import")
  conditions <- web_conditions_server("conditions",data)
  windows <- web_windows_server("windows",data,conditions)
  result <- shiny::reactiveVal(NULL); job <- shiny::reactiveVal(NULL)
  status <- shiny::reactiveVal("Prêt. Ajoutez un signal pour commencer.")
  revision <- shiny::reactiveVal(0L); completed <- shiny::reactiveVal(-1L); launched <- 0L
  shiny::observeEvent(list(data(),conditions(),windows(),input$seg_scale,input$seg_mode,input$seg_max,input$seg_k,input$seg_guesses,input$per_well_richard,input$deriv_smooth),{
    revision(shiny::isolate(revision())+1L)
  },ignoreNULL=FALSE)
  output$section_help<-shiny::renderUI(web_section_help(input$language %||% "en"))
  # Rendered even while hidden, so the in-app search finds the guide from any tab.
  shiny::outputOptions(output,"section_help",suspendWhenHidden=FALSE)
  output$correction_description<-shiny::renderUI(shiny::p(web_correction_text(attr(conditions(),"correction"),input$language %||% "en")))
  output$counts <- shiny::renderText({d<-data();if(is.null(d))"Aucune donnée" else paste(length(unique(d$signal)),if(identical(input$language,"fr")) "signaux ·" else "signals ·",length(unique(d$well)),if(identical(input$language,"fr")) "puits ·" else "wells ·",length(conditions()),"conditions",{p<-length(unique(web_well_plate(d$well)));if(p>1)paste("·",p,if(identical(input$language,"fr"))"expériences" else "experiments") else ""})})
  output$status <- shiny::renderText({paste(status(),if(!is.null(result()) && revision()!=completed())"Paramètres modifiés : relancez l’analyse avant export." else "")})
  shiny::observeEvent(input$run,{
    if(!is.null(job())){shiny::showNotification("Une analyse est déjà en cours.");return()}
    tryCatch({
      shiny::req(data(),windows());web_validate_conditions(conditions(),unique(data()$well))
      launched <<- revision()
      segments<-list(scale=input$seg_scale %||% "auto",mode=input$seg_mode %||% "auto",
        max_breaks=as.integer(input$seg_max %||% 2),breaks=as.integer(input$seg_k %||% 2),
        guesses=if(identical(input$seg_mode,"guided")) web_parse_breaks(input$seg_guesses) else numeric())
      job(callr::r_bg(function(data,conditions,windows,loss,seed,segments,per_well,derivative){
        CuRveR:::web_analyze_advanced(data,conditions,windows,loss,seed,segments,per_well,derivative)
      },args=list(data=data(),conditions=conditions(),windows=windows(),loss="LAD",seed=42L,segments=segments,per_well=isTRUE(input$per_well_richard),
        derivative=list(smoothing=input$deriv_smooth %||% "auto")),libpath=.libPaths(),supervise=TRUE))
      status("Analyse en cours dans un processus séparé…")
    },error=function(e){status("Analyse non lancée.");shiny::showNotification(conditionMessage(e),type="error",duration=NULL)})
  })
  shiny::observe({
    process<-job();if(is.null(process))return();shiny::invalidateLater(500,session)
    if(!process$is_alive()){
      tryCatch({r<-process$get_result();result(r);completed(launched);status("Analyse terminée.")
        shiny::updateSelectInput(session,"signal",choices=unique(r$data$signal),selected=attr(data(),"od_signal") %||% unique(r$data$signal)[1])
        shiny::updateCheckboxGroupInput(session,"conditions",choices=unique(r$data$condition),selected=unique(r$data$condition))
        conds<-unique(r$data$condition);shiny::updateSelectInput(session,"stat_reference",choices=conds,selected=conds[1])
        keys<-setdiff(names(r$metadata),"condition");shiny::updateSelectInput(session,"stat_facet",choices=c("Aucun"="",stats::setNames(keys,keys)),selected="")
      },error=function(e){status("Échec de l’analyse ; résultats précédents conservés.");shiny::showNotification(conditionMessage(e),type="error",duration=NULL)})
      job(NULL)
    }
  })
  shiny::observeEvent(input$cancel,{if(!is.null(job())){job()$kill();job(NULL);status("Analyse annulée.")}})
  session$onSessionEnded(function(){p<-shiny::isolate(job());if(!is.null(p))p$kill()})
  output$overview_container <- shiny::renderUI({
    height <- if(is.null(data())) 300L else web_overview_height(data())
    shiny::div(style=paste0("height:",height,"px;min-height:",height,"px;flex-shrink:0;"),
      shiny::plotOutput("overview",height=paste0(height,"px"),fill=FALSE))
  })
  overview <- shiny::reactive({shiny::req(data());web_overview_grid(data(),input$language %||% "en")})
  output$overview <- shiny::renderPlot({
    shiny::validate(shiny::need(!is.null(data()), if(identical(input$language,"fr")) "Importez d’abord les données dans l’onglet Import." else "Import data from the Import tab first."))
    tryCatch({grid::grid.newpage();grid::grid.draw(overview())}, error=function(e) {
      shiny::validate(shiny::need(FALSE,paste(if(identical(input$language,"fr")) "Impossible de tracer l’aperçu :" else "Cannot render overview:",conditionMessage(e))))
    })
  },res=96,height=function(){if(is.null(data())) 300L else web_overview_height(data())},width=function(){
    width <- session$clientData$output_overview_width
    if(is.null(width) || !is.finite(width) || width<100) 1200 else width
  },execOnResize=TRUE)
  shiny::observeEvent(input$page,{
    if(identical(input$page,"Aperçu")) session$sendCustomMessage("curver-overview-resize",list())
  })
  plot <- shiny::reactive({shiny::req(result(),input$signal,input$conditions)
    xlim<-if(isTRUE(input$use_zoom) && !is.null(input$zoom)) c(input$zoom$xmin,input$zoom$xmax) else NULL
    language<-input$language %||% "en"
    if(input$plot_type=="segments")return(web_segment_plot(result(),input$signal,input$conditions,language,xlim))
    if(input$plot_type=="stats")return(web_stats_plot(stats(),language,result()$metadata,input$stat_facet %||% ""))
    if(input$plot_type=="derivative")return(web_derivative_plot(result(),input$signal,input$conditions,input$deriv_quantity %||% "derivative",language,xlim))
    web_plot(result(),input$signal,input$conditions,input$plot_type,input$features,input$metric,positive=!isTRUE(input$show_negative),xlim=xlim,language=language)
  })
  output$negative_note<-shiny::renderText({
    shiny::req(result(),input$signal)
    d<-result()$data;d<-d[d$signal==input$signal & d$condition %in% input$conditions,]
    n<-sum(d$value<0)
    if(!n || isTRUE(input$show_negative) || input$plot_type %in% c("metrics","segments","stats","derivative"))return("")
    paste(n,if(identical(input$language,"fr")) "valeurs corrigées négatives hors du cadre positif. Elles restent dans les calculs et exports ; activez leur affichage dans Options du graphique pour les voir." else "negative corrected values are outside the positive view. They remain in calculations and exports; enable their display in Plot options to view them.")
  })
  output$result_plot<-shiny::renderPlot({
    shiny::validate(shiny::need(!is.null(result()),if(identical(input$language,"fr")) "Lancez l’analyse pour afficher les résultats." else "Run the analysis to display results."),
      shiny::need(length(input$conditions)>0,if(identical(input$language,"fr")) "Sélectionnez une condition." else "Select a condition."))
    print(plot())
  },height=550,res=96,execOnResize=TRUE,width=function(){
    width<-session$clientData$output_result_plot_width
    if(is.null(width)||!is.finite(width)||width<100) 900 else width
  })
  output$parameters<-shiny::renderTable({shiny::req(result());web_summary(result())},digits=6)
  # Statistics are recomputed instantly from per-well parameters: no refit needed.
  shiny::observeEvent(list(result(),input$signal),{
    shiny::req(result(),input$signal);w<-result()$wells;shiny::req(!is.null(w))
    w<-unique(w[w$signal==input$signal,c("method","parameter")])
    scale<-result()$settings$segments$scales[[input$signal]] %||% "linear"
    choices<-stats::setNames(paste(w$method,w$parameter,sep="::"),mapply(web_param_label,w$method,w$parameter,MoreArgs=list(scale=scale,language=input$language %||% "en")))
    current<-shiny::isolate(input$stat_param)
    shiny::updateSelectInput(session,"stat_param",choices=choices,selected=if(!is.null(current) && current %in% choices) current else choices[1])
  })
  stats<-shiny::reactive({
    shiny::req(result(),input$signal,input$stat_param);key<-strsplit(input$stat_param,"::",fixed=TRUE)[[1]]
    w<-result()$wells;w<-w[w$condition %in% input$conditions,]
    st<-web_parameter_stats(w,input$signal,key[1],key[2],input$stat_reference,input$stat_mode %||% "reference",replicates=input$stat_level %||% "auto")
    st$scale<-result()$settings$segments$scales[[input$signal]] %||% "linear";st
  })
  fr<-function()identical(input$language,"fr")
  output$stat_context<-shiny::renderUI({
    shiny::req(result()$wells,input$stat_param);st<-stats()
    level<-if(identical(st$replicates,"biological"))(if(fr())"réplicats biologiques (n = expériences)" else "biological replicates (n = experiments)") else (if(fr())"réplicats techniques (n = puits)" else "technical replicates (n = wells)")
    shiny::div(class="table-context",shiny::strong(if(fr())"Signal : " else "Signal: "),st$signal," · ",
      shiny::strong(if(fr())"Paramètre : " else "Parameter: "),web_param_label(st$method,st$parameter,st$scale,language=input$language %||% "en")," · ",level,
      if(length(input$conditions)<length(unique(result()$data$condition)))paste0(" · ",length(input$conditions)," conditions"))
  })
  output$stat_summary<-shiny::renderTable({shiny::req(result()$wells);stats()$summary},digits=5)
  output$stat_global<-shiny::renderTable({shiny::req(result()$wells);g<-stats()$global;shiny::req(nrow(g));g},digits=5)
  output$stat_tests<-shiny::renderTable({shiny::req(result()$wells);t<-stats()$tests;shiny::req(nrow(t));t},digits=5)
  output$comparison<-shiny::renderTable({
    shiny::req(result()$comparison);web_comparison_display(result()$comparison,input$language %||% "en")})
  output$phases_context<-shiny::renderUI({shiny::req(result()$segments,input$signal)
    scale<-result()$settings$segments$scales[[input$signal]] %||% "log"
    shiny::div(class="table-context",shiny::strong(if(fr())"Signal : " else "Signal: "),input$signal," · ",
      if(fr())paste0("échelle ",if(scale=="log")"log : pentes en min⁻¹" else "linéaire : pentes en u.a./min"," · temps en min · « pooled » = ajustement sur tous les puits de la condition")
      else paste0(if(scale=="log")"log scale: slopes in min⁻¹" else "linear scale: slopes in a.u./min"," · times in min · “pooled” = fit on all wells of the condition"))})
  output$phases<-shiny::renderTable({shiny::req(result()$segments);p<-result()$segments$phases;p[p$signal==input$signal,]},digits=5)
  output$model_alert<-shiny::renderUI({
    shiny::req(result()$comparison);cmp<-result()$comparison
    fr<-identical(input$language,"fr")
    label<-function(x)paste(unique(paste(x$signal,x$condition,sep=" / ")),collapse=", ")
    # Alert only when segments clearly beat Richard. When Richard remains the best
    # model, a slight systematic deviation is reported in the comparison table only.
    bad<-cmp[cmp$verdict=="segmented",]
    if(nrow(bad))shiny::div(class="alert alert-warning",style="margin-top:12px;",
        shiny::strong(if(fr)"Richard décrit mal : " else "Richard describes poorly: "),label(bad),
        shiny::br(),if(fr)"Les segments sont nettement meilleurs (ΔAICc > 10) : consultez la vue Segments et la comparaison des modèles." else "Segments are clearly better (ΔAICc > 10): check the Segments view and the model comparison.")
  })
  output$performance<-shiny::renderTable({shiny::req(result());result()$performance},digits=4)
  output$data<-shiny::renderTable({shiny::req(result());web_data_page(result()$data,input$data_page,input$data_size)})
  shiny::observeEvent(list(result(),input$data_size),{
    shiny::req(result());size<-as.integer(input$data_size %||% 50)
    shiny::updateNumericInput(session,"data_page",value=1,min=1,max=max(1,ceiling(nrow(result()$data)/size)))
  })
  output$data_count<-shiny::renderText({
    shiny::req(result());total<-nrow(result()$data);size<-as.integer(input$data_size %||% 50)
    paste(total,if(identical(input$language,"fr")) "lignes au total · Pages :" else "total rows · Pages:",max(1,ceiling(total/size)))
  })
  ready<-function(){shiny::req(result(),is.null(job()));if(revision()!=completed())stop("Résultats obsolètes : relancez l’analyse.")}
  output$csv<-shiny::downloadHandler(function()paste0(if(identical(input$language,"fr")) "donnees_completes" else "complete_data",".",input$table_format),function(file){
    ready();web_export_table(result()$data,file,input$table_format,if(identical(input$language,"fr")) "Données complètes" else "Complete data")
  })
  output$params<-shiny::downloadHandler(function()paste0(if(identical(input$language,"fr")) "valeurs_resumees_et_qualite" else "summarized_values_and_fit_quality",".",input$table_format),function(file){
    ready();web_export_table(web_summary(result()),file,input$table_format,if(identical(input$language,"fr")) "Valeurs résumées et qualité de l’ajustement" else "Summarized values and fit quality")
  })
  methods<-shiny::reactive({shiny::req(result())
    web_methods_text(result(),input$language %||% "en",list(level=input$stat_level %||% "auto",reference=input$stat_reference,mode=input$stat_mode %||% "reference"))})
  output$methods_preview<-shiny::renderUI({
    if(is.null(result()))return(shiny::p(class="text-muted",if(identical(input$language,"fr"))"Lancez l’analyse : le paragraphe Méthodes sera rédigé à partir des réglages utilisés." else "Run the analysis: the Methods paragraph will be written from the settings used."))
    shiny::tagList(if(revision()!=completed())shiny::div(class="alert alert-warning",if(identical(input$language,"fr"))"Des réglages ont changé depuis le dernier calcul : relancez l’analyse pour mettre ce texte à jour." else "Settings changed since the last run: rerun the analysis to update this text."),
      web_methods_ui(methods()))
  })
  output$methods_md<-shiny::downloadHandler(function()paste0(if(identical(input$language,"fr"))"methodes" else "methods",".md"),function(file){ready();writeLines(web_methods_markdown(methods()),file,useBytes=TRUE)})
  output$methods_txt<-shiny::downloadHandler(function()paste0(if(identical(input$language,"fr"))"methodes" else "methods",".txt"),function(file){ready();m<-methods();writeLines(c(m$title,"",m$note,"",unlist(m$paragraphs),"",m$reference_title,paste("-",m$references)),file,useBytes=TRUE)})
  output$stat_param_help<-shiny::renderUI({
    shiny::req(input$stat_param);key<-strsplit(input$stat_param,"::",fixed=TRUE)[[1]]
    text<-web_parameter_definition(key[1],key[2],input$language %||% "en")
    if(nzchar(text))shiny::p(class="param-definition",shiny::strong(paste0(key[1]," · ",key[2]," — ")),text)
  })
  output$comparison_export<-shiny::downloadHandler(function()paste0("model_comparison.",input$table_format),function(file){ready();web_export_table(result()$comparison,file,input$table_format,"Model comparison")})
  output$phases_export<-shiny::downloadHandler(function()paste0("segmented_phases.",input$table_format),function(file){ready();web_export_table(result()$segments$phases,file,input$table_format,"Segmented phases")})
  output$wells_export<-shiny::downloadHandler(function()paste0("parameters_by_well.",input$table_format),function(file){ready();w<-result()$wells;m<-result()$metadata;if(!is.null(m)&&ncol(m)>1)w<-dplyr::left_join(w,m,by="condition");web_export_table(w,file,input$table_format,"Parameters by well")})
  output$stats_export<-shiny::downloadHandler(function()paste0("statistical_tests.",input$table_format),function(file){ready();web_export_table(web_stats_table(result(),input$stat_reference,input$stat_mode %||% "reference",input$stat_level %||% "auto"),file,input$table_format,"Statistical tests")})
  output$derivative_export<-shiny::downloadHandler(function()paste0("smoothed_derivatives.",input$table_format),function(file){ready();web_export_table(result()$derivatives$curves,file,input$table_format,"Smoothed curves and derivatives")})
  output$figure<-shiny::downloadHandler(function()paste0("CuRveR_",input$plot_type,".",input$format),function(file){ready();ggplot2::ggsave(file,plot(),device=input$format,width=input$width,height=input$height,units="cm",dpi=input$dpi,limitsize=TRUE)})
  output$overview_export<-shiny::downloadHandler(function()"overview.pdf",function(file)ggplot2::ggsave(file,overview(),device="pdf",width=27,height=web_overview_height(data())/96*2.54,units="cm"))
}
