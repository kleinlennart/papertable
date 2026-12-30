# Examples for each hint. The article hints.qmd shows them, and test-hints.R
# compares what they say. A part has the ID of its hint, see hint_ids in
# R/hints.R. A second example for the same hint adds "--" and a word.

# ---- data ----
survey <- carData::Chile |>
  transform(
    region = factor(
      region,
      levels = c("SA", "M", "N", "C", "S"),
      labels = c("Santiago", "Metropolitan area", "North", "Central", "South")
    ),
    education = factor(
      education,
      levels = c("P", "S", "PS"),
      labels = c("Primary", "Secondary", "Postsecondary")
    ),
    sex = factor(sex, labels = c("Female", "Male")),
    income = income / 1000
  )

# Only people who answered every question
complete <- subset(survey, complete.cases(survey))

# ---- unused-label ----
model <- lm(statusquo ~ age, data = complete)
reg_table(
  models = model,
  labels = c(
    age = "Age (years)",
    incme = "Income"
  )
)

# ---- unused-label--data ----
desc_table(
  x = complete,
  labels = c(
    age = "Age",
    incme = "Income"
  )
)

# ---- raw-label ----
model <- lm(statusquo ~ age, data = complete)
reg_table(
  models = model,
  labels = c(age = "age")
)

# ---- rounds-to-zero ----
model <- lm(statusquo ~ population, data = complete)
reg_table(
  models = model,
  labels = c(population = "People in the town")
)

# ---- level-codes ----
model <- lm(statusquo ~ education, data = carData::Chile)
reg_table(
  models = model,
  labels = c(education = "Education")
)

# ---- level-codes--data ----
desc_table(
  x = carData::Chile,
  labels = c(region = "Region")
)

# ---- small-reference ----
small <- transform(complete, region = relevel(region, "Metropolitan area"))
model <- lm(statusquo ~ region, data = small)
reg_table(
  models = model,
  labels = c(region = "Region")
)

# ---- unclear-reference ----
unclear <- transform(
  complete,
  vote = factor(
    vote,
    levels = c("U", "A", "N", "Y"),
    labels = c("Don't know", "Abstain", "No", "Yes")
  )
)
model <- lm(statusquo ~ vote, data = unclear)
reg_table(
  models = model,
  labels = c(vote = "Vote")
)

# ---- different-references ----
from_south <- transform(complete, region = relevel(region, "South"))
models <- list(
  "(1)" = lm(statusquo ~ region, data = complete),
  "(2)" = lm(statusquo ~ region + age, data = from_south)
)
reg_table(
  models = models,
  labels = c(
    region = "Region",
    age = "Age (years)"
  )
)

# ---- ordered-factor ----
ordered <- transform(complete, education = as.ordered(education))
model <- lm(statusquo ~ education, data = ordered)
reg_table(
  models = model,
  labels = c(education = "Education")
)

# ---- no-reference ----
model <- lm(
  statusquo ~ region,
  data = complete,
  contrasts = list(region = "contr.sum")
)
reg_table(
  models = model,
  labels = c(region = "Region")
)

# ---- missing-interaction ----
model <- lm(statusquo ~ education * sex, data = complete)
reg_table(
  models = model,
  labels = c(
    education = "Education",
    sex = "Gender"
  )
)

# ---- interaction-label ----
model <- lm(statusquo ~ education * sex, data = complete)
reg_table(
  models = model,
  labels = c(
    education = "Education",
    sex = "Gender",
    "education:sex" = "Education × gender"
  )
)

# ---- different-samples ----
models <- list(
  "(1)" = lm(statusquo ~ age, data = survey),
  "(2)" = lm(statusquo ~ age + income, data = survey)
)
reg_table(
  models = models,
  labels = c(
    age = "Age (years)",
    income = "Income (1,000 pesos)"
  )
)

# ---- different-samples--description ----
answered <- subset(survey, !is.na(statusquo) & !is.na(age))
models <- list(
  "(1)" = lm(statusquo ~ age, data = answered),
  "(2)" = lm(statusquo ~ age + income, data = answered)
)
desc_table(
  x = models,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)

# ---- partial-controls ----
models <- list(
  "(1)" = lm(statusquo ~ education + age, data = complete),
  "(2)" = lm(statusquo ~ education + age + income, data = complete)
)
reg_table(
  models = models,
  labels = c(education = "Education"),
  controls = c("age", "income")
)

# ---- unused-control ----
model <- lm(statusquo ~ education + age, data = complete)
reg_table(
  models = model,
  labels = c(education = "Education"),
  controls = c("age", "incme")
)

# ---- fixed-effect-name ----
trade <- fixest::trade
model <- fixest::feols(log(Euros) ~ log(dist_km) | Origin + Year, data = trade)
reg_table(
  models = model,
  labels = c("log(dist_km)" = "Distance in km (log)")
)

# ---- panel-categories ----
women <- subset(complete, sex == "Female")
men <- subset(complete, sex == "Male")
panels <- list(
  Women = list(lm(statusquo ~ region, data = women)),
  Men = list(lm(statusquo ~ region, data = men))
)
reg_table(
  models = panels,
  labels = c(
    region = "Region",
    regionNorth = "North"
  ),
  shape = "rbind"
)

# ---- panel-controls ----
women <- subset(complete, sex == "Female")
men <- subset(complete, sex == "Male")
panels <- list(
  Women = list(lm(statusquo ~ age + income, data = women)),
  Men = list(lm(statusquo ~ age + income, data = men))
)
reg_table(
  models = panels,
  labels = c(age = "Age (years)"),
  controls = "income",
  shape = "rbind"
)

# ---- missing-values ----
desc_table(
  x = survey,
  labels = c(
    age = "Age",
    income = "Income (1,000 pesos)"
  )
)

# ---- missing-group ----
desc_table(
  x = survey,
  labels = c(age = "Age"),
  by = "vote",
  total = FALSE
)

# ---- unsupported-type ----
dated <- transform(complete, interview = as.Date("1988-04-15"))
desc_table(
  x = dated,
  labels = c(
    age = "Age",
    interview = "Day of the interview"
  )
)

# ---- missing-outcome ----
model <- lm(statusquo ~ age, data = complete)
desc_table(
  x = model,
  labels = c(age = "Age")
)

# ---- left-out-observations ----
model <- lm(statusquo ~ income, data = survey)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    income = "Income"
  )
)

# ---- different-people ----
# As if only people under 40 had been asked
part <- transform(survey, statusquo = ifelse(age < 40, statusquo, NA))
model <- lm(statusquo ~ age, data = part)
desc_table(
  x = part,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  ),
  models = model
)

# ---- transformed-variable ----
model <- lm(statusquo ~ log(income), data = complete)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    "log(income)" = "Income"
  )
)

# ---- unweighted-table ----
weighted <- transform(complete, weight = ifelse(sex == "Female", 0.9, 1.1))
model <- lm(statusquo ~ age, data = weighted, weights = weight)
desc_table(
  x = model,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)

# ---- different-data ----
decades <- transform(complete, age = age / 10)
models <- list(
  "(1)" = lm(statusquo ~ age, data = complete),
  "(2)" = lm(statusquo ~ age + income, data = decades)
)
desc_table(
  x = models,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age"
  )
)

# ---- wrong-data ----
model <- lm(statusquo ~ age, data = complete)
changed <- transform(complete, age = age / 10)
desc_table(
  x = changed,
  labels = c(
    statusquo = "Support for the status quo",
    age = "Age (decades)"
  ),
  models = model
)

# ---- table-too-tall ----
words <- transform(carData::GSSvocab, year = factor(year))
model <- lm(educ ~ year + ageGroup, data = words)
table <- reg_table(
  models = model,
  labels = c(
    year = "Year",
    ageGroup = "Age group"
  )
)
save_tex(
  table = table,
  path = "tables/education.tex"
)

# ---- table-too-tall--compact ----
model <- lm(educ ~ year + ageGroup + gender + nativeBorn, data = words)
table <- reg_table(
  models = model,
  labels = c(
    year = "Year",
    ageGroup = "Age group",
    gender = "Gender",
    nativeBorn = "Born in the US"
  ),
  compact = TRUE
)
save_tex(
  table = table,
  path = "tables/education.tex"
)

# ---- table-too-wide ----
desc_table(
  x = complete,
  labels = c(age = "Age"),
  by = "region"
)
