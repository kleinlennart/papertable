# hints name the problem and show the code

    Code
      . <- reg_table(lm(mpg ~ region, codes), label)
    Message
      ! The levels of `region` look like codes: "N", "E", and "S". [level-codes]
      i Give them names, and fit the model again:
      
        codes <- codes |>
          mutate(region = fct_recode(region,
            <name> = "N",
            <name> = "E",
            <name> = "S"
          ))
    Code
      . <- reg_table(lm(mpg ~ region, small), label)
    Message
      ! The reference for `region` is a small group: "Tiny" (3.1% of the data). [small-reference]
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "Big" (62.5%) and "Mid" (34.4%).
      i Set the reference, and fit the model again:
      
        small <- small |>
          mutate(region = fct_relevel(region, <reference>))
    Code
      . <- reg_table(lm(mpg ~ region, other), label)
    Message
      ! The reference for `region` is not a clear group: "Other". [unclear-reference]
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "South" (43.8%) and "East" (21.9%).
      i Set the reference, and fit the model again:
      
        other <- other |>
          mutate(region = fct_relevel(region, <reference>))
    Code
      . <- reg_table(lm(mpg ~ wt, mtcars), c(wt = "car_weight"))
    Message
      ! Not yet a name for readers: "car_weight". [raw-label]
      i Write words, with a capital at the start, such as "Political interest".

# without labels, the error suggests some

    Code
      reg_table(models)
    Condition
      Error in `reg_table()`:
      ! `labels` is missing: the names of the rows.
      i Start with these, and change the names:
      
      labels <- c(
        region = "Region",             # 3 levels, reference: North
        wt = "Weight (1,000 lbs)",
        member = "Member",             # 2 levels, reference: FALSE
        polInterest = "Pol interest",
        GDP_growth = "GDP growth"
      )

# a hint shows how to name fixed effects that are not common

    Code
      . <- reg_table(model, labels)
    Message
      ! Maybe not a name for readers: "Cty id fixed effects". [fixed-effect-name]
      i It comes from the variable. To change it:
      
        rows = c("FE: cty_id" = "<name> fixed effects")
    Code
      . <- reg_table(both, labels)
    Message
      ! Maybe not a name for readers: "Cty id fixed effects" and "Am × year fixed effects". [fixed-effect-name]
      i It comes from the variable. To change it:
      
        rows = c(
          "FE: cty_id" = "<name> fixed effects",
          "FE: am^year" = "<name> fixed effects"
        )

# every hint has an example, which the website shows

    Code
      cat(text, sep = "\n\n")
    Output
      i Not in any model: `incme`. [unused-label]
      
      i Not in the data: `incme`. [unused-label]
      
      ! Not yet a name for readers: "age". [raw-label]
      i Write words, with a capital at the start, such as "Political interest".
      
      i Too small for the number of decimals: "People in the town". [rounds-to-zero]
        Use a larger unit before the model, such as income in 1,000 dollars, age in decades, or population in millions.
      
      ! The levels of `education` look like codes: "P", "PS", and "S". [level-codes]
      i Give them names, and fit the model again:
      
        <data> <- carData::Chile |>
          mutate(education = fct_recode(education,
            <name> = "P",
            <name> = "PS",
            <name> = "S"
          ))
      
      
      ! The levels of `region` look like codes: "C", "M", "N", "S", and "SA". [level-codes]
      i Give them names in the data:
      
        <data> <- carData::Chile |>
          mutate(region = fct_recode(region,
            <name> = "C",
            <name> = "M",
            <name> = "N",
            <name> = "S",
            <name> = "SA"
          ))
      
      
      ! The reference for `region` is a small group: "Metropolitan area" (3.1% of the data). [small-reference]
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "Santiago" (34.9%), "South" (26.9%), "Central" (22.5%), and "North" (12.5%).
      i Set the reference, and fit the model again:
      
        small <- small |>
          mutate(region = fct_relevel(region, <reference>))
      
      
      ! The reference for `vote` is not a clear group: "Don't know". [unclear-reference]
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "No" (35.7%), "Yes" (34.4%), and "Abstain" (7.3%).
      i Set the reference, and fit the model again:
      
        unclear <- unclear |>
          mutate(vote = fct_relevel(vote, <reference>))
      
      
      ! The models have different references for `region`: "Santiago" and "South". [different-references]
      i Their coefficients can't be compared with each other.
      
      ! `education` is ordered, so the model has trends instead of a reference. [ordered-factor]
      i To compare the levels with a reference, change it, and fit the model again:
      
        ordered <- ordered |>
          mutate(education = factor(education, ordered = FALSE))
      
      
      ! The coefficients of `region` are not differences from one reference. [no-reference]
      i The rows have the names from the model. Give each one a label in `labels`:
      
        region1 = <label>,
        region2 = <label>,
        region3 = <label>,
        region4 = <label>,
      
      
      ! The models have an interaction that is not in the table. [missing-interaction]
      i Without it, the rows of its variables are easy to misread. Add to `labels`:
      
        "educationSecondary:sexMale" = <label>,
        "educationPostsecondary:sexMale" = <label>,
      
      
      ! `education:sex` is an interaction, so one label is not enough. [interaction-label]
      i The rows have the names from the model. Give each one a label in `labels`:
      
        "educationSecondary:sexMale" = <label>,
        "educationPostsecondary:sexMale" = <label>,
      
      
      ! The models don't use the same observations: 2,682 in "(1)"; 2,590 in "(2)". [different-samples]
      i Values are missing in: `income` (92).
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(survey, statusquo, age, income)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
      
      ! The models don't use the same observations: 2,682 in "(1)"; 2,590 in "(2)". [different-samples]
      i Values are missing in: `income` (92).
      i The table describes everyone who is in at least one of them. For a single model: `desc_table(models[1], labels)`.
      
      ! Some models have only a part of "Controls". Their cell stays blank. [partial-controls]
        Not in model "(1)": `income`.
      i Give each part a row of its own:
      
        controls = list(
          <name> = "age",
          <name> = "income"
        )
      
      
      i Not in any model: `incme`. So "Controls" is not "Yes" for any of them. [unused-control]
      
      ! Maybe not a name for readers: "Origin fixed effects". [fixed-effect-name]
      i It comes from the variable. To change it:
      
        rows = c("FE: Origin" = "<name> fixed effects")
      
      
      ! In a table with several panels, one label for `region` is not enough. [panel-categories]
      i Give each level a label, such as `regionNorth = "North"`.
      
      ! In a table with several panels, `controls` has no effect. [panel-controls]
      i Name the controls in `note` instead.
      
      i 99 of 2,700 observations have a missing value. [missing-values]
      i A model with all of these variables would use 2,601. To compare them with the sample:
      
        desc_table(survey, labels, models = <models>)
      
      
      ! 168 observations without a value for `vote` are not in the table. [missing-group]
      
      ! `interview` is not in the table: it is a <Date> object. [unsupported-type]
      i Make it a number or a category first, such as a year for a date.
      
      ! The outcome is not in the table: `statusquo`. [missing-outcome]
      i Readers need it to understand the size of the coefficients. Add to `labels`:
      
        statusquo = <label>,
      
      
      i 109 of 2,700 observations are in none of the models, because of missing values. [left-out-observations]
      i To show who is left out, compare the models with the data:
      
        desc_table(survey, labels, models = <models>)
      
      
      ! The observations in the models differ from the sample: [different-people]
        age: mean 38.55, but 27.81 in the models.
      i So the results may not hold for the whole sample. Say in the text who is missing, and why.
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
      
      i `log(income)` is described as in the model. [transformed-variable]
      i Readers understand the original unit better. To show it, use this label instead:
      
        income = <label>,
      
      
      i The models have weights, but this table is not weighted: it shows who took part. [unweighted-table]
      i To describe the population instead, with survey weights:
      
        weights = "weight"
      
      
      ! The models come from different data, so the table describes only the largest one: "(1)". [different-data]
      i For another model, make a table of its own: `desc_table(models[2], labels)`.
      
      ! The models don't seem to come from this data, or it has changed since. [wrong-data]
      i Compare the models only with the data that they were made from.
      
      ! The table has 52 rows and may be too tall for one page. [table-too-tall]
      i It gets shorter with less space between the rows:
      
        reg_table(<your arguments>, compact = TRUE)
      
      i Or with one row for all controls, without a label for each:
      
        reg_table(<your arguments>, controls = c(<variables>))
      
      
      ! The table has 56 rows and may be too tall for one page. [table-too-tall]
      i It gets shorter with the standard errors next to the coefficients:
      
        reg_table(<your arguments>,
          estimate = "{estimate}{stars} ({std.error})", statistic = NULL)
      
      i Or with one row for all controls, without a label for each:
      
        reg_table(<your arguments>, controls = c(<variables>))
      
      
      ! The table has 12 columns of numbers and may be too wide for one page. [table-too-wide]
      i It gets narrower with `total = FALSE`, or with `statistics = "mean"`.

