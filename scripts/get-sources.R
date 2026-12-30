# What papertable builds on, to read and search: the source code of the packages, and
# the APSA Style Manual (PDF and text). It is copyrighted, so it must not go into git.
#   Rscript scripts/get-sources.R
# Clones the installed versions into .sources/ (not in git), without history, from
# CRAN's mirror on GitHub: it has a tag for every release. Run it again after an update.
packages <- c(
  "modelsummary",
  "tinytable",
  "litedown",
  "parameters",
  "performance",
  "insight",
  "cli"
)
versions <- vapply(packages, \(p) packageDescription(p)$Version, "")
dirs <- file.path(".sources", packages)

stopifnot("Run this from the package folder" = file.exists("DESCRIPTION"))
dir.create(".sources", showWarnings = FALSE)

cloned <- vapply(
  dirs,
  \(dir) {
    file <- file.path(dir, "DESCRIPTION")
    if (file.exists(file)) read.dcf(file, "Version")[[1]] else ""
  },
  ""
)
old <- cloned != versions
unlink(dirs[old], recursive = TRUE)

status <- parallel::mcmapply(
  \(package, version, dir) {
    url <- paste0("https://github.com/cran/", package)
    args <- c("clone", "--quiet", "--depth", 1, "--branch", version, url, dir)
    system2("git", c("-c", "advice.detachedHead=false", args))
  },
  packages[old],
  versions[old],
  dirs[old],
  mc.cores = if (.Platform$OS.type == "windows") 1 else 6
)
stopifnot("A clone failed" = all(unlist(status) == 0))
cat(sprintf("%-13s %s\n", packages, versions), sep = "")

# APSA Style Manual. The rules for tables are on pp. 58-60. Needs pdftotext
url <- paste0(
  "https://connect.apsanet.org/stylemanual/wp-content/uploads/sites/43/2023/12/",
  "Style-Manual-for-Political-Science-December-2023-Revision.pdf"
)
pdf <- ".sources/apsa/style-manual.pdf"
if (!file.exists(pdf)) {
  dir.create(dirname(pdf), showWarnings = FALSE)
  download.file(url, pdf, mode = "wb", quiet = TRUE)
}
text <- sub("pdf$", "txt", pdf)
status <- system2("pdftotext", c("-layout", pdf, text))
stopifnot(
  "The APSA manual has no text" = status == 0 && file.size(text) > 1e5
)
cat("APSA manual  ", text, "\n")
