# Descriptive tables

What should a table look like that describes the sample or the variables of a paper, and which R package makes it? Researched on December 30, 2026, for a possible new function of papertable.

**Short answer:** no guide prescribes one layout, but the sample tables of APA fit almost every case. Two forms are enough: one column for each statistic (N, mean, SD, minimum, maximum), and *n* and % for the levels of a categorical variable. No package makes this in the style of `reg_table()` without extra work. {report} is good for a quick look, but not as a base.

## What the guides say

| Guide | Rule |
| --- | --- |
| APSA Style Manual, 2023 | No rule for descriptive tables. The general rules apply (pp. 59-60): sentence case, empty cells blank, italic *N* for the total and *n* for a part |
| [APSR](https://www.cambridge.org/core/journals/american-political-science-review/information/author-instructions/preparing-your-materials) | Variables in tables must be described "in appropriate detail in the text or appendices". Nothing on statistics |
| [JOP](https://www.journals.uchicago.edu/journals/jop/style) | Descriptive tables usually go into the online appendix, unless the values matter for the argument. Only from a search excerpt |
| APSA section on experiments, [Gerber et al. 2014](https://researchonline.lse.ac.uk/id/eprint/84986/1/04_GerberEtAl2014-ReportingStandards-Main%26Appendix1_final.pdf) | A table with means and standard deviations of demographic and other pretreatment variables, by experimental group, in the text or appendix. The authors discuss the objection of Mutz to tests of balance, and keep the table |
| APA manual, 7th edition | Sample tables 7.2, 7.3, 7.6, and 7.10, see below |
| [Psychological Science](https://www.psychologicalscience.org/publications/psychological_science/ps-submissions) (APS) | No rule for descriptive tables. The abstract names sample sizes and populations |
| American Sociological Association | An older [checklist](https://www.asanet.org/wp-content/uploads/preparation_checklist_for_asa_manuscripts.pdf) puts the standard deviation in parentheses below the mean. Only from a search excerpt, and it may not be about descriptive tables |

### APA in detail

| Sample table | What it shows | Layout |
| --- | --- | --- |
| 7.2 | who is in the sample | *n* and % in their own columns, for each group and the full sample. Variables as headings, levels indented. A yes/no variable takes one row. Age is only in the note |
| 7.3 | properties of the variables | a column each for *M*, *SD*, range, and Cronbach's α |
| 7.6 | means by group | *M* (*SD*) in one cell, and an exact *p* |
| 7.10 | variables and correlations | *n*, *M*, *SD*, then the correlations |

- Parentheses are for short tables: "In most tables, different indices should be presented in different rows or columns" (Table 7.6).
- The percent sign goes into the heading, not into the cells (7.12). Levels are indented, not in a column of their own (7.12).
- No columns that readers can easily calculate from others (7.13).
- *M*, *SD*, *n*, and % need no explanation in the note (7.15).
- Two decimals are usually enough. Means and standard deviations of whole-number scales, such as survey items, get one (6.36).
- No zero before the decimal point if a statistic can't be larger than 1, such as a proportion (6.36). APSA keeps the zero (p. 29).
- The frequency or percentage of missing data must be reported (Chapter 3). A column with the *n* of each variable does this.

## What the packages do

Tried on `carData::Chile`: 2,700 people, with missing values in five of the seven variables used.

| Package | Good | Not good for us |
| --- | --- | --- |
| [report](https://easystats.github.io/report/) 0.6.4, `report_sample()` | numbers and categories in one call, groups, survey weights | one column of text, "Mean age (SD)" and "sex [M], %". No minimum or maximum, ignores labels of variables, stops at `TRUE`/`FALSE`. Missing values are left out without a word, unless `n = TRUE` |
| [datawizard](https://easystats.github.io/datawizard/) 1.5.0 | real numbers, not text: `describe_distribution()` with *n* and missing values, `weighted_mean()`, `weighted_sd()` | only numbers, no finished table. `describe_distribution()` has no weights |
| [modelsummary](https://modelsummary.com) 2.6.0 | `datasummary()` can build almost every table, through tinytable | needs a formula for each table. `datasummary_skim()` wrote a maximum of 70 as `7e+01`, and its percentages include missing values without showing them |
| [gtsummary](https://www.danieldsjoberg.com/gtsummary/) 2.7.0 | the most complete, common in medicine | shows median and quartiles by default. Took income, which has 7 values, for a categorical variable. Brings {gt}, {dplyr}, and many more |
| [apa7](https://wjschne.github.io/apa7/) 0.4.0, `apa_descriptives()` | the closest to our idea: named `labels`, indented levels, missing values in the note, *N* in the heading | made for Word, through {flextable}. *M* (*SD*) in one cell |
| [spicy](https://amaltawfik.github.io/spicy/) 0.14.1 | clean columns, and a note that names missing values for each variable | numbers and categories in two tables. New, and changing fast |
| [vtable](https://nickch-k.github.io/vtable/) 1.4.8, `sumtable()` | the layout of economics: N, mean, SD, min, max, with categories as shares in the same columns | "... A" for levels, a mean of `-0.000000011`. Last commit in 2024 |
| [table1](https://github.com/benjaminrich/table1), [tableone](https://github.com/kaz-yos/tableone) | the classic Table 1 of medicine | table1 repeats "Mean (SD)" below each variable. The last commit of tableone is from 2022 |
| [papaja](https://github.com/crsh/papaja) 0.1.5, `apa_table()` | indents, column spanners, and notes in APA style | formats a finished table, but calculates nothing |

easystats is actively maintained: {report} had 92 commits in 2026, {datawizard} 116, and {insight} 341. {datawizard} is already installed with modelsummary. {report} would add two packages, itself and {effectsize}.

## What no package does

The descriptive table in a paper should describe the people in the models. All packages above start from a data frame, so rows that a model dropped are easily counted: 2,700 people in `Chile`, but 2,581 in a model with income. papertable already reads the data a model used, also for fixest models, and already has the labels:

```r
reg_table(models, labels)
desc_table(models, labels) # planned, not built
```

The rows would have the same names and the same order in both tables, and *N* would match.

## Recommendation

1. One new function with the look, labels, and notes of `reg_table()`, made with tinytable.
2. Statistics in their own columns: *N*, mean, SD, minimum, maximum. Categorical variables as in APA Table 7.2, with a heading and indented levels.
3. Calculate with base R, and with {datawizard} for weights. No new packages to install.
4. No tests between groups. A table by group can come later.
5. {report} stays in the articles, for a first look at the data.

## Decided

- The first argument is a data frame or models. With both, the sample and the people in the models stand side by side: `desc_table(Chile, labels, models = models)`. Hints name the people a model dropped.
- Numbers and categories are two parts of one table, each with its own headings. With only one kind of variable, there is only that part.
- "Mean" and "SD" as words, *n* in italics for a variable or category, *N* for the total.
- If the models use different people: everyone in at least one of them, and a hint.
- A transformed variable, such as `log(income)`, is described as it is in the model, with a hint.
- Survey weights only with an argument, and a hint if a model has them.

## How well this was checked

APSA, APA, Gerber et al., and Psychological Science were read at the source, only the parts on tables, statistics, and samples. APSR was read through a summary made by a language model. The pages of JOP, the American Sociological Association, and the American Sociological Review refused automatic downloads, so nothing from them should be quoted before reading it. The packages were run, except for papaja and apa7, whose code was read. Published articles were not compared.
