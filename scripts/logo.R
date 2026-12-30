# The logo, and the small icon for the browser tab. Run after a change to the look:
#   Rscript scripts/logo.R
# Needs lualatex, pdftocairo, and the magick package. The logo is drawn in LaTeX,
# so its letters are the ones of the tables (Latin Modern).
# The icons have the names that pkgdown::build_favicons() uses, but are drawn here:
# at 16 pixels, only a simpler picture is readable.

drawing <- r"(\documentclass{article}
\usepackage[paperwidth=43.9mm,paperheight=50.8mm,margin=0mm]{geometry} % sticker size
\usepackage{fontspec}
\usepackage{tikz}
\pagestyle{empty}
\setlength{\parindent}{0pt}
\definecolor{ink}{HTML}{1B2A41}
\definecolor{paper}{HTML}{FBF6EA}
\definecolor{red}{HTML}{D1495B}
\definecolor{grey}{HTML}{B4BCC7}
\newcommand\hexagon{(0,25.4)--(21.95,12.7)--(21.95,-12.7)--(0,-25.4)
  --(-21.95,-12.7)--(-21.95,12.7)--cycle}
\newcommand\size[1]{\fontsize{#1}{#1}\selectfont}
% width and height of a horizontal line
\newcommand\rul[2]{\draw[ink,line width=#1](-17.5,#2)--(17.5,#2);}
% #1: how much of the hexagon is paper, the rest is the border
\newenvironment{sticker}[1]{%
  \begin{tikzpicture}[remember picture,overlay,shift={(current page.center)},
    x=1mm,y=1mm,every node/.style={inner sep=0,anchor=base},
    cell/.style={line cap=round,line width=1.7mm,draw=grey}]
  \fill[ink]\hexagon;
  \fill[paper,scale=#1]\hexagon;}{\end{tikzpicture}\null\newpage}
\begin{document}
% Logo: the name as the header, below it one result with its standard error
\begin{sticker}{.93}
  \rul{.75mm}{11}
  \node[ink] at(0,3.9){\size{16.5}\bfseries papertable};
  \rul{.35mm}{0}
  \draw[cell](-16,-3.9)--(-5,-3.9);
  \draw[cell,ink](5.4,-3.9)--(9.6,-3.9);
  \node[red,anchor=base west] at(10.65,-5.35){\size{9.5}***};
  \draw[cell](7,-7.9)--(11,-7.9);
  \rul{.75mm}{-11.6}
\end{sticker}
% Icon
\begin{sticker}{.86}
  \draw[ink,line width=3.2mm](-13,9)--(13,9);
  \draw[ink,line width=3.2mm](-13,-9)--(13,-9);
  \draw[grey,line width=4mm](-13,0)--(-1,0);
  \draw[red,line width=4mm](4,0)--(13,0);
\end{sticker}
\end{document})"

root <- normalizePath(".")
stopifnot(file.exists(file.path(root, "DESCRIPTION")))
folder <- tempfile("logo")
dir.create(folder)
file <- \(name) file.path(folder, name)

run <- function(command, ...) {
  log <- system2(command, c(...), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(log, "status"))) {
    stop(command, " failed:\n", paste(log, collapse = "\n"))
  }
}
writeLines(drawing, file("logo.tex"))
latex <- c("-interaction=nonstopmode", "-halt-on-error")
latex <- c(latex, paste0("-output-directory=", folder), file("logo.tex"))
run("lualatex", latex)
run("lualatex", latex) # the second run knows the center of the page

page <- function(number, name, ...) {
  run("pdftocairo", "-f", number, "-l", number, ..., file("logo.pdf"), name)
}
page(1, file("logo"), "-png", "-transp", "-singlefile", "-r", 600)
page(2, file("icon"), "-png", "-transp", "-singlefile", "-r", 600)

# Logo: usethis puts it in man/figures/, in the usual size
unlink(file.path(root, "man/figures/logo.png"))
usethis::use_logo(file("logo.png"))

# Icons: pkgdown copies them to the website
icons <- file.path(root, "pkgdown/favicon")
dir.create(icons, showWarnings = FALSE, recursive = TRUE)
page(2, file.path(icons, "favicon.svg"), "-svg")

icon <- magick::image_read(file("icon.png"))
square <- function(size, share = 1, color = "none") {
  icon |>
    magick::image_resize(paste0("x", round(size * share))) |>
    magick::image_extent(paste0(size, "x", size), color = color)
}
save <- function(image, name, format = "png") {
  magick::image_write(image, file.path(icons, name), format = format)
}
save(square(96), "favicon-96x96.png")
save(c(square(16), square(32), square(48)), "favicon.ico", "ico")
# Phones cut the corners and don't allow a transparent background
save(square(180, 0.8, "white"), "apple-touch-icon.png")
save(square(192, 0.7, "white"), "web-app-manifest-192x192.png")
save(square(512, 0.7, "white"), "web-app-manifest-512x512.png")
writeLines(
  r"({
  "name": "papertable",
  "short_name": "papertable",
  "icons": [
    {
      "src": "web-app-manifest-192x192.png",
      "sizes": "192x192",
      "type": "image/png",
      "purpose": "maskable"
    },
    {
      "src": "web-app-manifest-512x512.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "maskable"
    }
  ],
  "theme_color": "#ffffff",
  "background_color": "#ffffff",
  "display": "browser"
})",
  file.path(icons, "site.webmanifest")
)
