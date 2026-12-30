# The picture at the top of the README, which GitHub, chats, and social media also show
# for a link: two pages of a paper with real tables, made by the package. Run after a
# change to the look, which is in social-preview.html:
#   Rscript scripts/social-preview.R
# Needs lualatex, pdftocairo, Google Chrome, the webshot2 package, and the internet for
# the fonts. The website uses the picture by itself (see _pkgdown.yml). For the repo,
# upload it on GitHub under Settings > General > Social preview.

devtools::load_all(quiet = TRUE)

html <- normalizePath("scripts/social-preview.html")
symbol <- normalizePath("scripts/logo/symbol.svg")
dir.create("pkgdown/assets", showWarnings = FALSE)
preview <- file.path(normalizePath("pkgdown/assets"), "social-preview.png")
banner <- file.path(normalizePath("man/figures"), "banner.png")

gss <- carData::GSSvocab |>
  tidyr::drop_na(vocab, educ, age, year, gender) |>
  dplyr::mutate(
    decades = age / 10,
    gender = forcats::fct_recode(gender, Female = "female", Male = "male")
  )
source_note <- "*Source:* General Social Survey, 1978–2016."

sample <- desc_table(
  gss,
  c(
    vocab = "Vocabulary (0–10)",
    educ = "Education (years)",
    age = "Age",
    gender = "Gender"
  ),
  note = source_note
)
models <- reg_table(
  list(
    "(1)" = lm(vocab ~ educ, data = gss),
    "(2)" = lm(vocab ~ educ + decades, data = gss),
    "(3)" = fixest::feols(vocab ~ educ + decades | year, data = gss)
  ),
  c(educ = "Education (years)", decades = "Age (decades)"),
  note = source_note
)

run <- function(command, args) {
  log <- system2(command, args, stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(log, "status"))) {
    stop(command, " failed:\n", paste(log, collapse = "\n"))
  }
  log
}

# One page of a paper, with a table and maybe text below it
draw_page <- function(table, name, number, title, text = "") {
  save_tex(table, "table.tex")
  page <- r"(\documentclass{article}
\usepackage[paperwidth=9.9cm,paperheight=13.4cm,hmargin=6mm,vmargin=8mm]{geometry}
\usepackage{tabularray}
\UseTblrLibrary{siunitx}
\usepackage[labelfont=bf,labelsep=period,
  singlelinecheck=off,position=top]{caption}
\pagestyle{empty}
\setcounter{table}{%d}
\begin{document}
\noindent\begin{minipage}{\linewidth}
  \captionof{table}{%s}
  \input{table}
\end{minipage}
\vspace{5mm}

%s
\end{document})"
  writeLines(sprintf(page, number - 1, title, text), "page.tex")
  run("lualatex", c("-interaction=nonstopmode", "-halt-on-error", "page.tex"))
  run("pdftocairo", c("-png", "-singlefile", "-r", 400, "page.pdf", name))
}

withr::with_tempdir({
  draw_page(
    sample,
    name = "sample",
    number = 1,
    title = "The Sample",
    text = "Table 1 describes everyone who answered all of the questions. The survey
      asks for the meaning of ten words and counts the right answers. Education is
      the number of years in school, and age is in years."
  )
  draw_page(
    models,
    name = "models",
    number = 2,
    title = "Education and Vocabulary"
  )
  stopifnot(file.copy(c(html, symbol), "."))
  # Geist and Geist Mono, free fonts, from a fixed version of Google Fonts
  fonts <- "https://raw.githubusercontent.com/google/fonts/d50d12f162efc7bde4ce60f64b03949c56c9f317/ofl"
  download.file(
    paste0(fonts, c("/geist/Geist", "/geistmono/GeistMono"), "%5Bwght%5D.ttf"),
    c("Geist.ttf", "GeistMono.ttf"),
    method = "libcurl",
    mode = "wb",
    quiet = TRUE
  )
  shoot <- function(picture, zoom) {
    webshot2::webshot(
      "social-preview.html",
      picture,
      vwidth = 1280,
      vheight = 640,
      cliprect = "viewport",
      zoom = zoom,
      quiet = TRUE
    )
  }
  # 1280 x 640 pixels is the size GitHub asks for
  shoot(preview, zoom = 1)
  # Twice as large for the README, so that it is sharp on every screen
  shoot(banner, zoom = 2)
})
