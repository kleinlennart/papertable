# Source code of the packages papertable builds on, to read and search.
#   Rscript scripts/get-sources.R
# Clones the installed versions into .sources/ (not in git), without history, from
# CRAN's mirror on GitHub: it has a tag for every release. Run it again after an update.
packages <- c(
  "modelsummary",
  "tinytable",
  "litedown",
  "parameters",
  "performance",
  "insight"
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
