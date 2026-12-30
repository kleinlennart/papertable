# numbers and categories have their own part

    Code
      text(desc_table(gaps(), gaps_labels))
    Message
      i 5 of 32 observations have a missing value. [missing-values]
      i A model with all of these variables would use 27. To compare them with the sample:
      
        desc_table(<data>, labels, models = <models>)
    Output
      
      +------------------+-----+--------+-------+-------+-------+
      |                  | *n* | Mean   | SD    | Min   | Max   |
      +==================+=====+========+=======+=======+=======+
      | Miles per gallon | 32  | 20.09  | 6.03  | 10.40 | 33.90 |
      +------------------+-----+--------+-------+-------+-------+
      | Horsepower       | 32  | 146.69 | 68.56 | 52    | 335   |
      +------------------+-----+--------+-------+-------+-------+
      | Weight           | 29  | 3.28   | 1.01  | 1.51  | 5.42  |
      +------------------+-----+--------+-------+-------+-------+
      |                  | *n* | %      |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      | Region           |     |        |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      |  North           | 11  | 36.7   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      |  East            | 6   | 20.0   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      |  South           | 13  | 43.3   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      | Gender           |     |        |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      |  Female          | 19  | 59.4   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      |  Male            | 13  | 40.6   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      | Member           | 14  | 43.8   |       |       |       |
      +------------------+-----+--------+-------+-------+-------+
      | *N*              | 32  |        |       |       |       |
      +------------------+-----+--------+-------+-------+-------+ 

# with one kind of variable, there is only one part

    Code
      text(desc_table(data, gaps_labels[1:3]))
    Output
      
      +------------------+--------+-------+-------+-------+
      |                  | Mean   | SD    | Min   | Max   |
      +==================+========+=======+=======+=======+
      | Miles per gallon | 20.09  | 6.03  | 10.40 | 33.90 |
      +------------------+--------+-------+-------+-------+
      | Horsepower       | 146.69 | 68.56 | 52    | 335   |
      +------------------+--------+-------+-------+-------+
      | Weight           | 3.22   | 0.98  | 1.51  | 5.42  |
      +------------------+--------+-------+-------+-------+
      | *N*              | 32     |       |       |       |
      +------------------+--------+-------+-------+-------+ 
    Code
      text(desc_table(data, gaps_labels[4:6]))
    Output
      
      +---------+-----+------+
      |         | *n* | %    |
      +=========+=====+======+
      | Region  |     |      |
      +---------+-----+------+
      |  North  | 11  | 34.4 |
      +---------+-----+------+
      |  East   | 7   | 21.9 |
      +---------+-----+------+
      |  South  | 14  | 43.8 |
      +---------+-----+------+
      | Gender  |     |      |
      +---------+-----+------+
      |  Female | 19  | 59.4 |
      +---------+-----+------+
      |  Male   | 13  | 40.6 |
      +---------+-----+------+
      | Member  | 14  | 43.8 |
      +---------+-----+------+
      | *N*     | 32  |      |
      +---------+-----+------+ 

# statistics can be chosen

    Code
      text(desc_table(gaps(), gaps_labels[3:4], statistics = c("median", "missing"),
      digits = 1))
    Message
      i 5 of 32 observations have a missing value. [missing-values]
      i A model with all of these variables would use 27. To compare them with the sample:
      
        desc_table(<data>, labels, models = <models>)
    Output
      
      +----------+-----+--------+---------+
      |          | *n* | Median | Missing |
      +==========+=====+========+=========+
      | Weight   | 29  | 3.4    | 3       |
      +----------+-----+--------+---------+
      |          | *n* | %      |         |
      +----------+-----+--------+---------+
      | Region   |     |        |         |
      +----------+-----+--------+---------+
      |  North   | 11  | 36.7   |         |
      +----------+-----+--------+---------+
      |  East    | 6   | 20.0   |         |
      +----------+-----+--------+---------+
      |  South   | 13  | 43.3   |         |
      +----------+-----+--------+---------+
      |  Missing | 2   |        |         |
      +----------+-----+--------+---------+
      | *N*      | 32  |        |         |
      +----------+-----+--------+---------+ 

# the sample and the models stand side by side

    Code
      text(desc_table(data, gaps_labels[1:4], models = models[2]))
    Message
      ! The observations in the models differ from the sample: [different-people]
        region: 20.0% East, but 14.8% in the models.
      i So the results may not hold for the whole sample. Say in the text who is missing, and why.
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
    Output
      +------------------+--------+-------+--------+-------+
      |                  | Sample         | In the models  |
      +------------------+--------+-------+--------+-------+
      |                  | Mean   | SD    | Mean   | SD    |
      +==================+========+=======+========+=======+
      | Miles per gallon | 20.09  | 6.03  | 19.93  | 6.31  |
      +------------------+--------+-------+--------+-------+
      | Horsepower       | 146.69 | 68.56 | 151.07 | 70.61 |
      +------------------+--------+-------+--------+-------+
      | Weight           | 3.28   | 1.01  | 3.28   | 1.01  |
      +------------------+--------+-------+--------+-------+
      |                  | *n*    | %     | *n*    | %     |
      +------------------+--------+-------+--------+-------+
      | Region           |        |       |        |       |
      +------------------+--------+-------+--------+-------+
      |  North           | 11     | 36.7  | 10     | 37.0  |
      +------------------+--------+-------+--------+-------+
      |  East            | 6      | 20.0  | 4      | 14.8  |
      +------------------+--------+-------+--------+-------+
      |  South           | 13     | 43.3  | 13     | 48.1  |
      +------------------+--------+-------+--------+-------+
      | *N*              | 32     |       | 29     |       |
      +------------------+--------+-------+--------+-------+ 
    Code
      text(desc_table(models, gaps_labels[1:3]))
    Message
      ! The models don't use the same observations: 32 in "(1)"; 29 in "(2)". [different-samples]
      i Values are missing in: `wt` (3).
      i The table describes everyone who is in at least one of them. For a single model: `desc_table(models[1], labels)`.
    Output
      
      +------------------+-----+--------+-------+-------+-------+
      |                  | *n* | Mean   | SD    | Min   | Max   |
      +==================+=====+========+=======+=======+=======+
      | Miles per gallon | 32  | 20.09  | 6.03  | 10.40 | 33.90 |
      +------------------+-----+--------+-------+-------+-------+
      | Horsepower       | 32  | 146.69 | 68.56 | 52    | 335   |
      +------------------+-----+--------+-------+-------+-------+
      | Weight           | 29  | 3.28   | 1.01  | 1.51  | 5.42  |
      +------------------+-----+--------+-------+-------+-------+
      | *N*              | 32  |        |       |       |       |
      +------------------+-----+--------+-------+-------+-------+ 

# groups have their own columns

    Code
      text(desc_table(survey(), gaps_labels[c(1, 4)], by = "gender"))
    Output
      +------------------+-------+------+-------+------+-------+------+
      |                  | Female       | Male         | Total        |
      +------------------+-------+------+-------+------+-------+------+
      |                  | Mean  | SD   | Mean  | SD   | Mean  | SD   |
      +==================+=======+======+=======+======+=======+======+
      | Miles per gallon | 17.15 | 3.83 | 24.39 | 6.17 | 20.09 | 6.03 |
      +------------------+-------+------+-------+------+-------+------+
      |                  | *n*   | %    | *n*   | %    | *n*   | %    |
      +------------------+-------+------+-------+------+-------+------+
      | Region           |       |      |       |      |       |      |
      +------------------+-------+------+-------+------+-------+------+
      |  North           | 3     | 15.8 | 8     | 61.5 | 11    | 34.4 |
      +------------------+-------+------+-------+------+-------+------+
      |  East            | 4     | 21.1 | 3     | 23.1 | 7     | 21.9 |
      +------------------+-------+------+-------+------+-------+------+
      |  South           | 12    | 63.2 | 2     | 15.4 | 14    | 43.8 |
      +------------------+-------+------+-------+------+-------+------+
      | *N*              | 19    |      | 13    |      | 32    |      |
      +------------------+-------+------+-------+------+-------+------+ 

# hints say who is missing

    Code
      . <- desc_table(data, gaps_labels)
    Message
      i 5 of 32 observations have a missing value. [missing-values]
      i A model with all of these variables would use 27. To compare them with the sample:
      
        desc_table(data, labels, models = <models>)
    Code
      . <- desc_table(model, gaps_labels[3])
    Message
      ! The outcome is not in the table: `mpg`. [missing-outcome]
      i Readers need it to understand the size of the coefficients. Add to `labels`:
      
        mpg = <label>,
      i 3 of 32 observations are in none of the models, because of missing values. [left-out-observations]
      i To show who is left out, compare the models with the data:
      
        desc_table(data, labels, models = <models>)
    Code
      . <- desc_table(uneven, gaps_labels[c(1, 4)], models = lm(mpg ~ hp, uneven))
    Message
      ! The observations in the models differ from the sample: [different-people]
        mpg: mean 20.09, but 16.65 in the models.
        region: 34.4% North, but 0.0% in the models.
      i So the results may not hold for the whole sample. Say in the text who is missing, and why.
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
    Code
      . <- desc_table(data, gaps_labels[1], by = "region")
    Message
      ! 2 observations without a value for `region` are not in the table. [missing-group]

# hints say when the table could be misread

    Code
      . <- desc_table(data, c(labels, day = "Day", nope = "Nope"))
    Message
      ! `day` is not in the table: it is a <Date> object. [unsupported-type]
      i Make it a number or a category first, such as a year for a date.
      i Not in the data: `nope`. [unused-label]
    Code
      . <- desc_table(lm(mpg ~ wt, data, weights = w), labels)
    Message
      i The models have weights, but this table is not weighted: it shows who took part. [unweighted-table]
      i To describe the population instead, with survey weights:
      
        weights = "w"
    Code
      . <- desc_table(lm(mpg ~ log(wt), data), c(mpg = "Miles", `log(wt)` = "Log"))
    Message
      i `log(wt)` is described as in the model. [transformed-variable]
      i Readers understand the original unit better. To show it, use this label instead:
      
        wt = <label>,
    Code
      . <- desc_table(models, labels)
    Message
      ! The models come from different data, so the table describes only the largest one: "(1)". [different-data]
      i For another model, make a table of its own: `desc_table(models[2], labels)`.
    Code
      . <- desc_table(other, labels, models = models[1])
    Message
      ! The models don't seem to come from this data, or it has changed since. [wrong-data]
      i Compare the models only with the data that they were made from.
    Code
      . <- desc_table(data, labels, by = "carb")
    Message
      ! The table has 14 columns of numbers and may be too wide for one page. [table-too-wide]
      i It gets narrower with `total = FALSE`, or with `statistics = "mean"`.

# without labels, the error suggests some

    Code
      desc_table(lm(mpg ~ wt * region, data))
    Condition
      Error in `desc_table()`:
      ! `labels` is missing: the names of the variables.
      i Start with these, and change the names:
      
      labels <- c(
        mpg = "Mpg",
        wt = "Wt",
        region = "Region"  # 3 levels, reference: North
      )
    Code
      desc_table(data[c("wt", "region", "gender")])
    Condition
      Error in `desc_table()`:
      ! `labels` is missing: the names of the variables.
      i Start with these, and change the names:
      
      labels <- c(
        wt = "Wt",
        region = "Region",  # 3 levels
        gender = "Gender"   # 2 levels
      )
    Code
      desc_table(large)
    Condition
      Error in `desc_table()`:
      ! `labels` is missing: the names of the variables.
      i Start with these, and change the names:
      
      labels <- c(
        V1 = "V1",
        V2 = "V2",
        V3 = "V3",
        V4 = "V4",
        V5 = "V5",
        V6 = "V6",
        V7 = "V7",
        V8 = "V8",
        V9 = "V9",
        V10 = "V10",
        V11 = "V11",
        V12 = "V12",
        V13 = "V13",
        V14 = "V14",
        V15 = "V15"
        # and 25 more: choose what your paper needs
      )

# errors name the fix

    Code
      desc_table(data, "mpg")
    Condition
      Error in `desc_table()`:
      ! `labels` must be text with names.
      i Write `labels = c(name_in_data = "Name in the table")`.
    Code
      desc_table(data, c(nope = "Nope"))
    Message
      i Not in the data: `nope`. [unused-label]
    Condition
      Error in `desc_table()`:
      ! None of the `labels` is a variable in the data.
      x Names in `labels`: "nope".
    Code
      desc_table(data, label, by = "nope")
    Condition
      Error in `desc_table()`:
      ! `by`: "nope" is not in the data.
    Code
      desc_table(data, label, by = c("gender", "region"))
    Condition
      Error in `desc_table()`:
      ! `by` must be the name of one variable.
      i Write `by = "gender"`.
    Code
      desc_table(model, label, by = "nope")
    Condition
      Error in `desc_table()`:
      ! "nope" is not in the data of the models.
    Code
      desc_table(data, label, statistics = "mode")
    Condition
      Error in `desc_table()`:
      ! `statistics` must be some of "n", "mean", "sd", "median", "min", "max", and "missing".
      i For others, use `modelsummary::datasummary()`.
    Code
      desc_table(model, label, models = model)
    Condition
      Error in `desc_table()`:
      ! With `models`, `x` must be a data frame.
    Code
      desc_table(data, label, models = model, by = "gender")
    Condition
      Error in `desc_table()`:
      ! `by` and `models` don't work together.
      i Make one table for the comparison, and one for the groups.
    Code
      desc_table(data[0, ], label)
    Condition
      Error in `desc_table()`:
      ! The data has no rows.
    Code
      desc_table("cars", label)
    Condition
      Error in `desc_table()`:
      ! Can't read the data of "(1)".
      i Give the data itself: `desc_table(<data>, labels)`.
    Code
      desc_table(data, label, total = "yes")
    Condition
      Error in `desc_table()`:
      ! `total` must be `TRUE` or `FALSE`.

