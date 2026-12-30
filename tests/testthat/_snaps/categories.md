# one label makes a heading, the levels, and the reference

    Code
      text(table)
    Output
      
      +----------------------------+------------+----------+
      |                            | (1)        | (2)      |
      +============================+============+==========+
      | Region                     |            |          |
      +----------------------------+------------+----------+
      |  North (reference)         | —          | —        |
      +----------------------------+------------+----------+
      |  East                      | −6.921***  | −3.733*  |
      +----------------------------+------------+----------+
      |                            | (1.558)    | (1.638)  |
      +----------------------------+------------+----------+
      |  South                     | −11.564*** | −4.748   |
      +----------------------------+------------+----------+
      |                            | (1.299)    | (2.657)  |
      +----------------------------+------------+----------+
      | Gender: Male (ref. Female) |            | 0.623    |
      +----------------------------+------------+----------+
      |                            |            | (1.501)  |
      +----------------------------+------------+----------+
      | Member: yes (ref. no)      |            | 1.242    |
      +----------------------------+------------+----------+
      |                            |            | (1.904)  |
      +----------------------------+------------+----------+
      | Weight                     |            | −3.106** |
      +----------------------------+------------+----------+
      |                            |            | (0.920)  |
      +----------------------------+------------+----------+
      | *N*                        | 32         | 32       |
      +----------------------------+------------+----------+
      | R²                         | 0.73       | 0.84     |
      +============================+============+==========+
      | \* *p* < .05; \*\* *p* < .01; \*\*\* *p* < .001    |
      | (two-tailed)                                       |
      +============================+============+==========+ 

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
      colspec={Q[]Q[]Q[]},
      hline{2}={1-3}{solid, black, 0.05em},
      hline{14}={1-3}{solid, black, 0.05em},
      hline{1}={1-3}{solid, black, 0.08em},
      hline{16}={1-3}{solid, black, 0.08em},
      column{2-3}={}{halign=c},
      cell{1-2,8-15}{1}={}{halign=l},
      cell{3-7}{1}={}{halign=l, preto={\hspace{1em}}},
      row{4,6,8,10,12}={belowsep=0pt},
      row{5,7,9,11,13}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) & (2) \\
      Region &  &  \\
      North (reference) & --- & --- \\
      East & $-$6.921*** & $-$3.733* \\
      & (1.558) & (1.638) \\
      South & $-$11.564*** & $-$4.748 \\
      & (1.299) & (2.657) \\
      Gender: Male (ref. Female) &  & 0.623 \\
      &  & (1.501) \\
      Member: yes (ref. no) &  & 1.242 \\
      &  & (1.904) \\
      Weight &  & $-$3.106** \\
      &  & (0.920) \\
      \emph{N} & 32 & 32 \\
      R² & 0.73 & 0.84 \\
      \end{talltblr}
      \end{table}

# the heading can name the reference instead

    Code
      text(table)
    Output
      
      +----------------------------+------------+
      |                            | (1)        |
      +============================+============+
      | Region (reference: North)  |            |
      +----------------------------+------------+
      |  East                      | −6.156***  |
      +----------------------------+------------+
      |                            | (1.536)    |
      +----------------------------+------------+
      |  South                     | −10.068*** |
      +----------------------------+------------+
      |                            | (1.452)    |
      +----------------------------+------------+
      | Gender: Male (ref. Female) | 2.560      |
      +----------------------------+------------+
      |                            | (1.298)    |
      +----------------------------+------------+
      | *N*                        | 32         |
      +----------------------------+------------+
      | R²                         | 0.77       |
      +============================+============+
      | \* *p* < .05; \*\* *p* < .01; \*\*\*    |
      | *p* < .001 (two-tailed)                 |
      +============================+============+ 

# a label for one level still works, also for the reference

    Code
      text(reg_table(model, labels))
    Output
      
      +-------------------+-----------+
      |                   | (1)       |
      +===================+===========+
      | North (reference) | —         |
      +-------------------+-----------+
      | East              | −6.921*** |
      +-------------------+-----------+
      |                   | (1.558)   |
      +-------------------+-----------+
      | *N*               | 32        |
      +-------------------+-----------+
      | R²                | 0.73      |
      +===================+===========+
      | \* *p* < .05; \*\* *p* <      |
      | .01; \*\*\* *p* < .001        |
      | (two-tailed)                  |
      +===================+===========+ 

# levels are not read as Markdown, and can have the same name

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
      hline{14}={1-2}{solid, black, 0.05em},
      hline{1}={1-2}{solid, black, 0.08em},
      hline{16}={1-2}{solid, black, 0.08em},
      column{2}={}{halign=c},
      cell{1-2,8,14-15}{1}={}{halign=l},
      cell{3-7,9-13}{1}={}{halign=l, preto={\hspace{1em}}},
      row{4,6,10,12}={belowsep=0pt},
      row{5,7,11,13}={abovesep=0pt},
      }                     %% tabularray inner close
      & (1) \\
      Region &  \\
      1. A\_b (reference) & --- \\
      - \textless{}c\textgreater{} & $-$6.656*** \\
      & (1.629) \\
      Other & $-$10.542*** \\
      & (1.958) \\
      Party &  \\
      Left (reference) & --- \\
      Right & 1.324 \\
      & (1.928) \\
      Other & 1.500 \\
      & (1.855) \\
      \emph{N} & 32 \\
      R² & 0.74 \\
      \end{talltblr}
      \end{table}

# models with different references each show their own

    Code
      text(reg_table(models, survey_labels["region"]))
    Message
      ! The models have different references for `region`: "North" and "East". [different-references]
      i Their coefficients can't be compared with each other.
    Output
      
      +--------+------------+----------+
      |        | (1)        | (2)      |
      +========+============+==========+
      | Region |            |          |
      +--------+------------+----------+
      |  North | —          | 6.921*** |
      +--------+------------+----------+
      |        |            | (1.558)  |
      +--------+------------+----------+
      |  East  | −6.921***  | —        |
      +--------+------------+----------+
      |        | (1.558)    |          |
      +--------+------------+----------+
      |  South | −11.564*** | −4.643** |
      +--------+------------+----------+
      |        | (1.299)    | (1.492)  |
      +--------+------------+----------+
      | *N*    | 32         | 32       |
      +--------+------------+----------+
      | R²     | 0.73       | 0.73     |
      +========+============+==========+
      | \* *p* < .05; \*\* *p* < .01;  |
      | \*\*\* *p* < .001              |
      | (two-tailed)                   |
      +========+============+==========+ 

# without a reference, the rows show anyway, with a hint

    Code
      . <- text(reg_table(lm(mpg ~ region, ordered), survey_labels["region"]))
    Message
      ! `region` is ordered, so the model has trends instead of a reference. [ordered-factor]
      i To compare the levels with a reference, change it, and fit the model again:
      
        ordered <- ordered |>
          mutate(region = factor(region, ordered = FALSE))
    Output
      
      +----------+-----------+
      |          | (1)       |
      +==========+===========+
      | region.L | −8.177*** |
      +----------+-----------+
      |          | (0.918)   |
      +----------+-----------+
      | region.Q | 0.930     |
      +----------+-----------+
      |          | (1.127)   |
      +----------+-----------+
      | *N*      | 32        |
      +----------+-----------+
      | R²       | 0.73      |
      +==========+===========+
      | \* *p* < .05; \*\*   |
      | *p* < .01; \*\*\*    |
      | *p* < .001           |
      | (two-tailed)         |
      +==========+===========+ 

---

    Code
      . <- reg_table(model, labels)
    Message
      ! The models have an interaction that is not in the table. [missing-interaction]
      i Without it, the rows of its variables are easy to misread. Add to `labels`:
      
        "regionEast:genderMale" = <label>,
        "regionSouth:genderMale" = <label>,
    Code
      . <- text(reg_table(model, c(labels, `region:gender` = "Both")))
    Message
      ! `region:gender` is an interaction, so one label is not enough. [interaction-label]
      i The rows have the names from the model. Give each one a label in `labels`:
      
        "regionEast:genderMale" = <label>,
        "regionSouth:genderMale" = <label>,
    Output
      
      +----------------------------+-----------+
      |                            | (1)       |
      +============================+===========+
      | Region                     |           |
      +----------------------------+-----------+
      |  North (reference)         | —         |
      +----------------------------+-----------+
      |  East                      | −3.775    |
      +----------------------------+-----------+
      |                            | (2.316)   |
      +----------------------------+-----------+
      |  South                     | −7.850*** |
      +----------------------------+-----------+
      |                            | (1.957)   |
      +----------------------------+-----------+
      | Gender: Male (ref. Female) | 5.175*    |
      +----------------------------+-----------+
      |                            | (2.053)   |
      +----------------------------+-----------+
      | regionEast:genderMale      | −3.733    |
      +----------------------------+-----------+
      |                            | (3.095)   |
      +----------------------------+-----------+
      | regionSouth:genderMale     | −4.825    |
      +----------------------------+-----------+
      |                            | (3.095)   |
      +----------------------------+-----------+
      | *N*                        | 32        |
      +----------------------------+-----------+
      | R²                         | 0.79      |
      +============================+===========+
      | \* *p* < .05; \*\* *p* < .01; \*\*\*   |
      | *p* < .001 (two-tailed)                |
      +============================+===========+ 

# panels ask for a label for each level

    Code
      . <- reg_table(models, labels, shape = "rbind")
    Message
      ! In a table with several panels, one label for `region` is not enough. [panel-categories]
      i Give each level a label, such as `regionNorth = "North"`.

