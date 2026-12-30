# Three groups, two groups, and yes/no, with names a reader understands
survey <- function(...) {
  data <- transform(
    mtcars,
    region = factor(cyl, labels = c("North", "East", "South")),
    gender = ifelse(am == 1, "Male", "Female"),
    member = vs == 1
  )
  transform(data, ...)
}
survey_labels <- c(
  region = "Region",
  gender = "Gender",
  member = "Member",
  wt = "Weight"
)

text <- function(table) {
  print(table, output = "markdown")
}
rows <- function(table) {
  html <- tinytable::save_tt(table, "html")
  cells <- regmatches(html, gregexpr("data-col=\"1\"[^>]*>[^<]*", html))[[1]]
  sub(".*>", "", cells)[-1]
}
