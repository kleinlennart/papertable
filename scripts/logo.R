# The logo and the icons for the browser tab, made from two drawings. Run after a
# change to them:
#   Rscript scripts/logo.R
# - scripts/logo/logo.svg: with the name, for the README and the website
# - scripts/logo/symbol.svg: without it, for small sizes, where nobody can read it
# The letters are shapes (Geist Bold), so the font is not needed. Needs Google
# Chrome and the chromote and magick packages.
# The icons have the names that pkgdown::build_favicons() uses, but are made here:
# that function uploads the logo to a web service.

icons <- "pkgdown/favicon"
dir.create(icons, showWarnings = FALSE, recursive = TRUE)

browser <- chromote::ChromoteSession$new(width = 439, height = 508)
browser$Emulation$setDefaultBackgroundColorOverride(
  color = list(r = 0, g = 0, b = 0, a = 0)
)

# Draws an SVG file four times as large as it is, without a background
draw <- function(name) {
  svg <- paste(readLines(file.path("scripts/logo", name)), collapse = "\n")
  picture <- tempfile(fileext = ".png")
  browser$Page$setDocumentContent(
    frameId = browser$Page$getFrameTree()$frameTree$frame$id,
    html = paste0("<style>* { margin: 0; display: block }</style>", svg)
  )
  browser$screenshot(picture, selector = "svg", scale = 4, show = FALSE)
  magick::image_read(picture)
}

# The size that usethis::use_logo() makes
draw("logo.svg") |>
  magick::image_resize("240x278!") |>
  magick::image_write("man/figures/logo.png")

symbol <- draw("symbol.svg")
square <- function(size, share = 1, color = "none") {
  symbol |>
    magick::image_resize(paste0("x", round(size * share))) |>
    magick::image_extent(paste0(size, "x", size), color = color)
}
save <- function(image, name, format = "png") {
  magick::image_write(image, file.path(icons, name), format = format)
}
file.copy(
  "scripts/logo/symbol.svg",
  file.path(icons, "favicon.svg"),
  overwrite = TRUE
)
save(square(96), "favicon-96x96.png")
save(c(square(16), square(32), square(48)), "favicon.ico", "ico")
# Phones cut the corners and don't allow a transparent background
save(square(180, 0.8, "white"), "apple-touch-icon.png")
save(square(192, 0.7, "white"), "web-app-manifest-192x192.png")
save(square(512, 0.7, "white"), "web-app-manifest-512x512.png")
invisible(browser$close())
