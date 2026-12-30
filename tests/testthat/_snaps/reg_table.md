# the table looks right as text and in LaTeX

    Code
      print(table, output = "markdown")
    Output
      
      +--------------------+-----------+-----------+
      |                    | (1)       | (2)       |
      +====================+===========+===========+
      | Weight (1,000 lbs) | −5.344*** | −3.878*** |
      +--------------------+-----------+-----------+
      |                    | (0.559)   | (0.633)   |
      +--------------------+-----------+-----------+
      | Horsepower         |           | −0.032**  |
      +--------------------+-----------+-----------+
      |                    |           | (0.009)   |
      +--------------------+-----------+-----------+
      | *N*                | 32        | 32        |
      +--------------------+-----------+-----------+
      | R²                 | 0.75      | 0.83      |
      +====================+===========+===========+
      | *Source:* Motor Trend.                     |
      +====================+===========+===========+
      | *Note:* OLS, 95% CI.                       |
      +====================+===========+===========+
      | \* *p* < .05; \*\* *p* < .01; \*\*\* *p*   |
      | < .001 (two-tailed)                        |
      +====================+===========+===========+ 

---

    Code
      latex(table)
    Output
      \begin{table}
      \centering
      \begin{talltblr}[         %% tabularray outer open
      entry=none,label=none,
      note{}={\emph{Source:} Motor Trend.},
      note{{}}={\emph{Note:} OLS, 95\% CI.},
      note{{}{}}={* \emph{p} \textless{} .05; ** \emph{p} \textless{} .01; *** \emph{p} \textless{} .001 (two-tailed)},
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]Q[]},
      hline{2}={1-3}{solid, black, 0.05em},
      hline{6}={1-3}{solid, black, 0.05em},
      hline{1}={1-3}{solid, black, 0.08em},
      hline{8}={1-3}{solid, black, 0.08em},
      column{2-3}={}{halign=c},
      column{1}={}{halign=l},
      row{2,4}={belowsep=0pt},
      row{3,5}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) \\
      Weight (1,000 lbs) & $-$5.344*** & $-$3.878*** \\
      & (0.559) & (0.633) \\
      Horsepower &  & $-$0.032** \\
      &  & (0.009) \\
      \emph{N} & 32 & 32 \\
      R² & 0.75 & 0.83 \\
      \end{talltblr}
      \end{table}

# digits and stars change the numbers and the note

    Code
      latex(cars_table(digits = 1, stars = c(`+` = 0.1, `*` = 0.05)))
    Message
      i Too small for the number of decimals: "Horsepower". [rounds-to-zero]
        Use a larger unit before the model, such as income in 1,000 dollars, age in decades, or population in millions.
    Output
      \begin{table}
      \centering
      \begin{talltblr}[         %% tabularray outer open
      entry=none,label=none,
      note{}={+ \emph{p} \textless{} .1; * \emph{p} \textless{} .05 (two-tailed)},
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]Q[]},
      hline{2}={1-3}{solid, black, 0.05em},
      hline{6}={1-3}{solid, black, 0.05em},
      hline{1}={1-3}{solid, black, 0.08em},
      hline{8}={1-3}{solid, black, 0.08em},
      column{2-3}={}{halign=c},
      column{1}={}{halign=l},
      row{2,4}={belowsep=0pt},
      row{3,5}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) \\
      Weight (1,000 lbs) & $-$5.3* & $-$3.9* \\
      & (0.6) & (0.6) \\
      Horsepower &  & \textgreater{} $-$0.1* \\
      &  & (\textless{} 0.1) \\
      \emph{N} & 32 & 32 \\
      R² & 0.75 & 0.83 \\
      \end{talltblr}
      \end{table}

---

    Code
      latex(cars_table(stars = FALSE))
    Output
      \begin{table}
      \centering
      \begin{tblr}[         %% tabularray outer open
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]Q[]},
      hline{2}={1-3}{solid, black, 0.05em},
      hline{6}={1-3}{solid, black, 0.05em},
      hline{1}={1-3}{solid, black, 0.08em},
      hline{8}={1-3}{solid, black, 0.08em},
      column{2-3}={}{halign=c},
      column{1}={}{halign=l},
      row{2,4}={belowsep=0pt},
      row{3,5}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) \\
      Weight (1,000 lbs) & $-$5.344 & $-$3.878 \\
      & (0.559) & (0.633) \\
      Horsepower &  & $-$0.032 \\
      &  & (0.009) \\
      \emph{N} & 32 & 32 \\
      R² & 0.75 & 0.83 \\
      \end{tblr}
      \end{table}

# a message names coefficients that are too small

    Code
      table <- reg_table(model, labels)
    Message
      i Too small for the number of decimals: "Displacement (mm³)". [rounds-to-zero]
        Use a larger unit before the model, such as income in 1,000 dollars, age in decades, or population in millions.
    Code
      print(table, output = "markdown")
    Output
      
      +--------------------+-----------+
      |                    | (1)       |
      +====================+===========+
      | Displacement (mm³) | \> −0.001 |
      +--------------------+-----------+
      |                    | (< 0.001) |
      +--------------------+-----------+
      | Weight             | −3.351**  |
      +--------------------+-----------+
      |                    | (1.164)   |
      +--------------------+-----------+
      | *N*                | 32        |
      +--------------------+-----------+
      | R²                 | 0.78      |
      +====================+===========+
      | \* *p* < .05; \*\* *p* < .01;  |
      | \*\*\* *p* < .001              |
      | (two-tailed)                   |
      +====================+===========+ 

---

    Code
      latex(table)
    Output
      \begin{table}
      \centering
      \begin{talltblr}[         %% tabularray outer open
      entry=none,label=none,
      note{}={* \emph{p} \textless{} .05; ** \emph{p} \textless{} .01; *** \emph{p} \textless{} .001 (two-tailed)},
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]},
      hline{2}={1-2}{solid, black, 0.05em},
      hline{8}={1-2}{solid, black, 0.05em},
      hline{1}={1-2}{solid, black, 0.08em},
      hline{10}={1-2}{solid, black, 0.08em},
      column{2}={}{halign=c},
      column{1}={}{halign=l},
      row{2,3,5,6}={belowsep=0pt},
      row{3,4,6,7}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) \\
      Displacement (mm³) & \textgreater{} $-$0.001 \\
      & {[}\textgreater{} $-$0.001, \textless{} 0.001{]} \\
      & (.064) \\
      Weight & $-$3.351** \\
      & {[}$-$5.732, $-$0.970{]} \\
      & (.007) \\
      \emph{N} & 32 \\
      R² & 0.78 \\
      \end{talltblr}
      \end{table}

# standard errors can share a row with the coefficient

    Code
      text(table)
    Output
      
      +--------------------+-------------------+
      |                    | (1)               |
      +====================+===================+
      | Region             |                   |
      +--------------------+-------------------+
      |  North (reference) | —                 |
      +--------------------+-------------------+
      |  East              | −4.256** (1.386)  |
      +--------------------+-------------------+
      |  South             | −6.071*** (1.652) |
      +--------------------+-------------------+
      | Weight             | −3.206*** (0.754) |
      +--------------------+-------------------+
      | *N*                | 32                |
      +--------------------+-------------------+
      | R²                 | 0.84              |
      +====================+===================+
      | \* *p* < .05; \*\* *p* < .01; \*\*\*   |
      | *p* < .001 (two-tailed)                |
      +====================+===================+ 

# standard errors can be robust or clustered

    Code
      latex(cars_table(vcov = "HC2"))
    Output
      \begin{table}
      \centering
      \begin{talltblr}[         %% tabularray outer open
      entry=none,label=none,
      note{}={* \emph{p} \textless{} .05; ** \emph{p} \textless{} .01; *** \emph{p} \textless{} .001 (two-tailed)},
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]Q[]},
      hline{2}={1-3}{solid, black, 0.05em},
      hline{6}={1-3}{solid, black, 0.05em},
      hline{1}={1-3}{solid, black, 0.08em},
      hline{8}={1-3}{solid, black, 0.08em},
      column{2-3}={}{halign=c},
      column{1}={}{halign=l},
      row{2,4}={belowsep=0pt},
      row{3,5}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) \\
      Weight (1,000 lbs) & $-$5.344*** & $-$3.878*** \\
      & (0.683) & (0.688) \\
      Horsepower &  & $-$0.032*** \\
      &  & (0.008) \\
      \emph{N} & 32 & 32 \\
      R² & 0.75 & 0.83 \\
      \end{talltblr}
      \end{table}

# fixed effects show as Yes, and other rows follow R²

    Code
      latex(reg_table(trade_models(), c(`log(dist_km)` = "X"), rows = c(logLik = "Log likelihood")))
    Output
      \begin{table}
      \centering
      \begin{talltblr}[         %% tabularray outer open
      entry=none,label=none,
      note{}={* \emph{p} \textless{} .05; ** \emph{p} \textless{} .01; *** \emph{p} \textless{} .001 (two-tailed)},
      ]                     %% tabularray outer close
      {                     %% tabularray inner open
      colspec={Q[]Q[]Q[]Q[]},
      hline{2}={1-4}{solid, black, 0.05em},
      hline{4}={1-4}{solid, black, 0.05em},
      hline{1}={1-4}{solid, black, 0.08em},
      hline{9}={1-4}{solid, black, 0.08em},
      column{2-4}={}{halign=c},
      column{1}={}{halign=l},
      row{2}={belowsep=0pt},
      row{3}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) & (3) \\
      X & $-$1.910*** & $-$2.386*** & $-$2.387*** \\
      & (0.024) & (0.026) & (0.026) \\
      Country fixed effects &  & Yes & Yes \\
      Year fixed effects &  &  & Yes \\
      \emph{N} & 38,325 & 38,325 & 38,325 \\
      R² & 0.14 & 0.27 & 0.27 \\
      Log likelihood & $-$96,185.478 &  &  \\
      \end{talltblr}
      \end{table}

# models without R² show N only

    Code
      print(reg_table(logit, cars_labels["wt"]), output = "markdown")
    Output
      
      +--------------------+----------+
      |                    | (1)      |
      +====================+==========+
      | Weight (1,000 lbs) | −4.024** |
      +--------------------+----------+
      |                    | (1.436)  |
      +--------------------+----------+
      | *N*                | 32       |
      +====================+==========+
      | \* *p* < .05; \*\* *p* <      |
      | .01; \*\*\* *p* < .001        |
      | (two-tailed)                  |
      +====================+==========+ 

# labels and rows in no model are named in a message

    Code
      . <- reg_table(model, cars_labels)
    Message
      i Not in any model: `hp`. [unused-label]
    Code
      . <- reg_table(model, cars_labels, rows = c(`FE: country` = "Countries"))
    Message
      i Not in any model: `hp` and `FE: country`. [unused-label]

# a model without any label is named in the error

    Code
      reg_table(models, c(wt = "Weight"))
    Condition
      Error in `reg_table()`:
      ! None of the `labels` is in model "(2)".
      x Names in `labels`: "wt".
      i Names in the model: "(Intercept)" and "hp".
    Code
      reg_table(models[[1]], c(weight = "Weight"))
    Condition
      Error in `reg_table()`:
      ! None of the `labels` is in model "(1)".
      x Names in `labels`: "weight".
      i Names in the model: "(Intercept)" and "wt".

# wrong arguments say how to fix them

    Code
      reg_table(model)
    Condition
      Error in `reg_table()`:
      ! `labels` is missing: the names of the rows.
      i Start with these, and change the names:
      
      labels <- c(
        wt = "Wt"
      )
    Code
      reg_table(model, "Weight")
    Condition
      Error in `reg_table()`:
      ! `labels` must be text with names.
      i Write `labels = c(name_in_model = "Name in the table")`.
    Code
      reg_table(model, c(wt = "Weight"), rows = "Log likelihood")
    Condition
      Error in `reg_table()`:
      ! `rows` must be text with names.
      i Write `rows = c(aic = "AIC")`.
    Code
      reg_table(model, c(wt = "Weight"), digits = 1.5)
    Condition
      Error in `reg_table()`:
      ! `digits` must be a whole number, such as `digits = 3`.
    Code
      reg_table(model, c(wt = "Weight"), stars = TRUE)
    Condition
      Error in `reg_table()`:
      ! `stars` must be significance levels with names, or `FALSE`.
      i Write `stars = c("*" = 0.05, "**" = 0.01)`.
    Code
      reg_table(model, c(wt = "Weight"), compact = "yes")
    Condition
      Error in `reg_table()`:
      ! `compact` must be `TRUE` or `FALSE`.
    Code
      reg_table(model, c(wt = "Weight"), output = "table.tex")
    Condition
      Error in `reg_table()`:
      ! `reg_table()` has no argument `output`.
      i Save the table with `save_tex()` or `tinytable::save_tt()`.
    Code
      reg_table(model, c(wt = "Weight"), NULL, NULL, 3, FALSE, TRUE, NULL, FALSE,
      "HC2")
    Condition
      Error in `reg_table()`:
      ! Arguments for `modelsummary::modelsummary()` need a name.
      i Write, for example, `vcov = "HC2"`.
    Code
      reg_table(model, c(wt = "Weight"), vcov = "nonsense")
    Condition
      Error in `reg_table()`:
      ! `modelsummary::modelsummary()` could not make the table.
      Caused by error:
      ! The value of the `vcov` argument is invalid. Please refer to the documentation.

