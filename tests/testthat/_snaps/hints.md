# hints name the problem and show the code

    Code
      . <- reg_table(lm(mpg ~ region, codes), label)
    Message
      ! The levels of "region" look like codes: "N", "E", and "S".
      i Give them names before the model:
        mutate(region = fct_recode(region,
          <name> = "N",
          <name> = "E",
          <name> = "S"
        ))
    Code
      . <- reg_table(lm(mpg ~ region, small), label)
    Message
      ! The reference for "region" is a small group: "Tiny" (3.1% of the data).
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "Big" (62.5%) and "Mid" (34.4%).
      i Set the reference before the model:
        mutate(region = fct_relevel(region, <reference>))
    Code
      . <- reg_table(lm(mpg ~ region, other), label)
    Message
      ! The reference for "region" is not a clear group: "Other".
      i Every coefficient is a comparison with it.
      i Which group fits depends on the research question.
      i The largest others: "South" (43.8%) and "East" (21.9%).
      i Set the reference before the model:
        mutate(region = fct_relevel(region, <reference>))
    Code
      . <- reg_table(lm(mpg ~ wt, mtcars), c(wt = "car_weight"))
    Message
      ! Not yet a name for readers: "car_weight".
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
      ! Maybe not a name for readers: "Cty id fixed effects".
      i It comes from the variable. To change it:
        rows = c("FE: cty_id" = "<name> fixed effects")
    Code
      . <- reg_table(both, labels)
    Message
      ! Maybe not a name for readers: "Cty id fixed effects" and "Am × year fixed effects".
      i It comes from the variable. To change it:
        rows = c(
          "FE: cty_id" = "<name> fixed effects",
          "FE: am^year" = "<name> fixed effects"
        )

