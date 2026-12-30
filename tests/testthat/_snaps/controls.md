# controls take one row, above N

    Code
      text(reg_table(models, survey_labels["wt"], controls = c("hp", "gear", "region")))
    Output
      
      +----------+-----------+----------+
      |          | (1)       | (2)      |
      +==========+===========+==========+
      | Weight   | −5.344*** | −2.409** |
      +----------+-----------+----------+
      |          | (0.559)   | (0.810)  |
      +----------+-----------+----------+
      | Controls |           | Yes      |
      +----------+-----------+----------+
      | *N*      | 32        | 32       |
      +----------+-----------+----------+
      | R²       | 0.75      | 0.88     |
      +==========+===========+==========+
      | \* *p* < .05; \*\* *p* < .01;   |
      | \*\*\* *p* < .001 (two-tailed)  |
      +==========+===========+==========+ 

---

    Code
      text(reg_table(models, survey_labels[c("wt", "region")], controls = list(Power = "hp",
        `Gear controls` = "gear")))
    Output
      
      +--------------------+-----------+----------+
      |                    | (1)       | (2)      |
      +====================+===========+==========+
      | Weight             | −5.344*** | −2.409** |
      +--------------------+-----------+----------+
      |                    | (0.559)   | (0.810)  |
      +--------------------+-----------+----------+
      | Region             |           |          |
      +--------------------+-----------+----------+
      |  North (reference) |           | —        |
      +--------------------+-----------+----------+
      |  East              |           | −1.576   |
      +--------------------+-----------+----------+
      |                    |           | (1.515)  |
      +--------------------+-----------+----------+
      |  South             |           | 0.360    |
      +--------------------+-----------+----------+
      |                    |           | (2.610)  |
      +--------------------+-----------+----------+
      | Power              |           | Yes      |
      +--------------------+-----------+----------+
      | Gear controls      |           | Yes      |
      +--------------------+-----------+----------+
      | *N*                | 32        | 32       |
      +--------------------+-----------+----------+
      | R²                 | 0.75      | 0.88     |
      +====================+===========+==========+
      | \* *p* < .05; \*\* *p* < .01; \*\*\* *p*  |
      | < .001 (two-tailed)                       |
      +====================+===========+==========+ 

# a model with only a part of the controls stays blank

    Code
      controls <- c("hp", "qsec", "disp")
      table <- reg_table(models, cars_labels["wt"], controls = controls)
    Message
      ! Some models have only a part of "Controls". Their cell stays blank. [partial-controls]
        Not in model "A": `disp`.
      i Give each part a row of its own:
      
        controls = list(
          <name> = c("hp", "qsec"),
          <name> = "disp"
        )
    Code
      text(table)
    Output
      
      +--------------------+-----------+----------+
      |                    | A         | B        |
      +====================+===========+==========+
      | Weight (1,000 lbs) | −4.359*** | −4.609** |
      +--------------------+-----------+----------+
      |                    | (0.753)   | (1.266)  |
      +--------------------+-----------+----------+
      | Controls           |           | Yes      |
      +--------------------+-----------+----------+
      | *N*                | 32        | 32       |
      +--------------------+-----------+----------+
      | R²                 | 0.83      | 0.84     |
      +====================+===========+==========+
      | \* *p* < .05; \*\* *p* < .01; \*\*\* *p*  |
      | < .001 (two-tailed)                       |
      +====================+===========+==========+ 

# controls that can't work say why

    Code
      . <- reg_table(model, cars_labels["wt"], controls = c("hp", "weigth"))
    Message
      i Not in any model: `weigth`. So "Controls" is not "Yes" for any of them. [unused-control]
    Code
      panels <- list(A = list(model), B = list(model))
      . <- reg_table(panels, cars_labels["wt"], controls = "hp", shape = "rbind")
    Message
      ! In a table with several panels, `controls` has no effect. [panel-controls]
      i Name the controls in `note` instead.

---

    Code
      reg_table(model, cars_labels["wt"], controls = TRUE)
    Condition
      Error in `reg_table()`:
      ! `controls` must be names of variables.
      i Write `controls = c("age", "income")`.
      i For several rows: `controls = list("Demographic controls" = c("age", "gender"), "Region controls" = "region")`.
    Code
      reg_table(model, cars_labels["wt"], controls = list("hp"))
    Condition
      Error in `reg_table()`:
      ! `controls` must be names of variables.
      i Write `controls = c("age", "income")`.
      i For several rows: `controls = list("Demographic controls" = c("age", "gender"), "Region controls" = "region")`.

