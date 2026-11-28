test_that("every tooltip is bilingual and every tooltip used in the interface exists", {
  for (key in names(CuRveR:::web_tips)) {
    t <- CuRveR:::web_tips[[key]]
    expect_true(all(c("fr", "en") %in% names(t)), info = key)
    expect_true(all(nzchar(t)), info = key)
  }
  ui <- as.character(CuRveR:::modern_ui())
  used <- unique(regmatches(ui, gregexpr('data-tip-en="[^"]*"', ui))[[1]])
  expect_gte(length(used), 30)
  expect_match(ui, 'class="curver-tip"', fixed = TRUE)
  expect_error(CuRveR:::web_tip("nope"), "Unknown tip")
  for (id in c('id="import-demo_single"', 'id="import-demo_experiments"', 'id="methods_preview"', 'id="methods_md"', 'id="methods_txt"', 'id="stat_param_help"'))
    expect_match(ui, id, fixed = TRUE)
})

test_that("French and English guides have the same structure and match the GitHub copies", {
  read <- function(lang) readLines(system.file("help", paste0("guide-", lang, ".md"), package = "CuRveR"), encoding = "UTF-8")
  fr <- read("fr"); en <- read("en")
  expect_equal(sum(grepl("^## ", fr)), sum(grepl("^## ", en)))
  expect_equal(sum(grepl("^### ", fr)), sum(grepl("^### ", en)))
  expect_equal(sum(grepl("^\\|", fr)), sum(grepl("^\\|", en)))
  expect_gte(sum(grepl("^## ", fr)), 10)
  docs <- test_path("..", "..", "docs")
  if (dir.exists(docs)) {
    expect_equal(readLines(file.path(docs, "user-guide-fr.md"), encoding = "UTF-8"), fr)
    expect_equal(readLines(file.path(docs, "user-guide-en.md"), encoding = "UTF-8"), en)
  }
  html <- as.character(CuRveR:::web_section_help("fr"))
  expect_equal(lengths(regmatches(html, gregexpr("<section id=\"help-section-", html))), sum(grepl("^## ", fr)))
  expect_match(html, "<table>", fixed = TRUE)
  expect_match(as.character(CuRveR:::web_section_help("en")), "Which analysis for which data?", fixed = TRUE)
})

test_that("demo datasets load with their prefilled conditions and settings", {
  single <- CuRveR:::web_load_demo("single")
  p <- attr(single, "preset")
  expect_equal(sort(unique(single$signal)), c("GFP", "OD"))
  expect_equal(p$blank, "Blank")
  expect_setequal(names(p$groups), c("Sigmoid", "Diauxie", "Lysis", "Lysis_delayed", "Blank"))
  expect_equal(p$correction$mode, "mean")
  exp <- CuRveR:::web_load_demo("experiments")
  q <- attr(exp, "preset")
  expect_equal(length(unique(exp$well)), 63)
  expect_equal(sort(unique(CuRveR:::web_well_plate(exp$well))), c("Exp1", "Exp2", "Exp3"))
  expect_equal(q$correction$reference, c("wt_0", "wt_25", "wt_50"))
  expect_equal(q$correction$match, "treatment_mM")
  expect_equal(q$groups$gfp_25$metadata, list(strain = "gfp", treatment_mM = "25"))
  expect_length(q$groups$gfp_25$replicates, 9)
})

test_that("Methods text reflects the settings actually used, in both languages", {
  d <- CuRveR:::web_load_demo("experiments"); p <- attr(d, "preset")
  d <- d[d$Time <= 900 & CuRveR:::web_well_position(d$well) %in% c("A1", "A2", "D1", "D2", "G1", "G2", "G3"), ]
  groups <- lapply(p$groups[c("wt_0", "gfp_0", "Blank")], function(g) { g$replicates <- intersect(g$replicates, unique(d$well)); g })
  cond <- CuRveR:::web_apply_global_blank(groups, groups$Blank$replicates); cond$Blank <- NULL
  attr(cond, "correction") <- list(mode = "timepoint", reference = "wt_0", match = "")
  w <- unique(d[c("signal", "well")]); w$left <- 0; w$right <- 900
  r <- CuRveR:::web_analyze_advanced(d, cond, w, "LAD", 42L, per_well_richard = FALSE)
  fr <- CuRveR:::web_methods_text(r, "fr", list(level = "auto", reference = "wt_0", mode = "reference"))
  en <- CuRveR:::web_methods_text(r, "en", list(level = "auto", reference = "wt_0", mode = "reference"))
  all_fr <- paste(unlist(fr$paragraphs), collapse = " "); all_en <- paste(unlist(en$paragraphs), collapse = " ")
  expect_match(all_fr, "3 expériences indépendantes")
  expect_match(all_fr, "point par point")
  expect_match(all_fr, "souche de référence \\(wt_0\\)")
  expect_match(all_fr, "niveau biologique")
  expect_match(all_fr, "graine 42")
  expect_match(all_en, "every 10 min")
  expect_match(all_en, "Welch")
  expect_match(all_en, "ln\\(OD\\)")
  expect_match(all_en, "The whole time course was used")
  expect_length(fr$paragraphs, length(en$paragraphs))
  md <- CuRveR:::web_methods_markdown(en)
  expect_match(md, "^# Methods")
  expect_match(md, "## References")
  expect_s3_class(CuRveR:::web_methods_ui(fr), "shiny.tag")
  # Every parameter produced by the analysis has a definition in both languages.
  keys <- unique(r$wells[c("method", "parameter")])
  for (i in seq_len(nrow(keys))) for (lang in c("fr", "en"))
    expect_true(nzchar(CuRveR:::web_parameter_definition(keys$method[i], keys$parameter[i], lang)), info = paste(keys[i, ], lang))
})
