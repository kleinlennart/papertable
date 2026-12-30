# What papertable builds on, to read and search: the source code of the packages, and
# guides such as the APSA Style Manual. They are copyrighted, so they must not go
# into git.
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
# Not used by papertable, only read for research, such as on descriptive tables
research <- c(
  "report",
  "datawizard",
  "correlation",
  "papaja",
  "apa7",
  "apaTables",
  "rempsyc",
  "gtsummary",
  "table1",
  "tableone",
  "vtable",
  "skimr",
  "spicy",
  "visdat",
  "naniar"
)
versions <- vapply(packages, \(p) packageDescription(p)$Version, "")
# The newest release, because they don't have to be installed
cran <- available.packages(repos = "https://cloud.r-project.org")
versions <- c(versions, cran[research, "Version"])
packages <- c(packages, research)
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

# Guides with rules for tables. Needs pdftotext and pandoc
get_guide <- function(url, file) {
  if (!file.exists(file)) {
    dir.create(dirname(file), showWarnings = FALSE)
    download.file(url, file, mode = "wb", quiet = TRUE)
  }
  text <- paste0(tools::file_path_sans_ext(file), ".txt")
  status <- if (endsWith(file, ".pdf")) {
    system2("pdftotext", c("-layout", file, text))
  } else {
    system2("pandoc", c("-f", "html", "-t", "plain", file, "-o", text))
  }
  stopifnot("A guide has no text" = status == 0 && file.size(text) > 2e4)
  cat("Guide        ", text, "\n")
}

# APSA Style Manual. The rules for tables are on pp. 58-60
get_guide(
  paste0(
    "https://connect.apsanet.org/stylemanual/wp-content/uploads/sites/43/2023/",
    "12/Style-Manual-for-Political-Science-December-2023-Revision.pdf"
  ),
  ".sources/apsa/style-manual.pdf"
)
# Reporting guidelines of the APSA section on experiments, Gerber et al. 2014
get_guide(
  paste0(
    "https://researchonline.lse.ac.uk/id/eprint/84986/1/",
    "04_GerberEtAl2014-ReportingStandards-Main%26Appendix1_final.pdf"
  ),
  ".sources/apsa/experiments.pdf"
)
# Psychological Science, the journal of the APS
get_guide(
  "https://www.psychologicalscience.org/publications/psychological_science/ps-submissions",
  ".sources/aps/psychological-science.html"
)
