# Three missing weights and two missing regions
gaps <- function() {
  data <- survey(wt = replace(wt, 1:3, NA))
  data$region[4:5] <- NA
  data
}
gaps_labels <- c(
  mpg = "Miles per gallon",
  hp = "Horsepower",
  wt = "Weight",
  region = "Region",
  gender = "Gender",
  member = "Member"
)

# The cells as text, without the hints
cells <- function(...) {
  table <- suppressMessages(desc_table(...))
  unname(as.matrix(table@data))
}
