cars_labels <- c(wt = "Weight (1,000 lbs)", hp = "Horsepower")

cars_table <- function(...) {
  models <- list(
    "(1)" = lm(mpg ~ wt, data = mtcars),
    "(2)" = lm(mpg ~ wt + hp, data = mtcars)
  )
  reg_table(models, cars_labels, ...)
}

# Trade between countries of the EU
trade_models <- function() {
  data <- transform(fixest::trade, country = Destination, year = Year)
  list(
    lm(log(Euros) ~ log(dist_km), data),
    fixest::feols(log(Euros) ~ log(dist_km) | country, data),
    fixest::feols(log(Euros) ~ log(dist_km) | country + year, data)
  )
}
trade_labels <- c("log(dist_km)" = "Distance in km (log)")

latex <- function(table) {
  cat(tinytable::save_tt(table, "latex"))
}

skip_if_no_program <- function(...) {
  for (program in c(...)) {
    skip_if(Sys.which(program) == "", paste(program, "is not installed"))
  }
}

latex_errors <- function(folder) {
  log <- readLines(file.path(folder, "paper.log"), warn = FALSE)
  grep("^!", log, value = TRUE, useBytes = TRUE)
}

# Text of the PDF as one line, because long notes wrap
pdf_text <- function(path) {
  text <- system2("pdftotext", c("-layout", shQuote(path), "-"), stdout = TRUE)
  gsub("\\s+", " ", paste(text, collapse = " "))
}

# Runs f for each x in its own folder with the file, at the same time
in_folders <- function(x, file, f) {
  root <- withr::local_tempdir(.local_envir = parent.frame())
  run <- function(name) {
    folder <- file.path(root, name)
    dir.create(folder)
    file.copy(test_path("fixtures", file), folder)
    withr::with_dir(folder, f(name))
    folder
  }
  cores <- if (.Platform$OS.type == "windows") 1 else 2 # the limit on CRAN
  unlist(parallel::mclapply(x, run, mc.cores = cores))
}

# Another R process has to find the package too, also when it is not installed
load_code <- function() {
  if (file.exists(test_path("../../DESCRIPTION"))) {
    sprintf("pkgload::load_all('%s')", normalizePath(test_path("../.."), "/"))
  } else {
    "library(papertable)"
  }
}
