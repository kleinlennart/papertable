# a hint shows how to fit the models to the same observations

    Code
      . <- reg_table(models, labels[1:2])
    Message
      ! The models don't use the same observations: 32 in "(1)"; 29 in "(2)". [different-samples]
      i Values are missing in: `wt` (3).
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(data, mpg, qsec, wt)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
    Code
      . <- reg_table(c(models, list(lm(mpg ~ qsec + hp + wt, data))), labels)
    Message
      ! The models don't use the same observations: 32 in "(1)"; 29 in "(2)"; 27 in "(3)". [different-samples]
      i Values are missing in: `wt` (3) and `hp` (2).
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(data, mpg, qsec, wt, hp)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)

# models with the same N can have different observations

    Code
      check_samples(list(lm(mpg ~ wt, data), lm(mpg ~ hp, data)))
    Message
      ! The models don't use the same observations: 29 in each, but not the same ones. [different-samples]
      i Values are missing in: `wt` (3) and `hp` (3).
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(data, mpg, wt, hp)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)

# the hint knows only what the models say

    Code
      check_samples(unnamed)
    Message
      ! The models don't use the same observations: 32 in "(1)"; 29 in "(2)". [different-samples]
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(<data>, mpg, hp, wt)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)
    Code
      check_samples(negative)
    Message
      ! The models don't use the same observations: 32 in "(1)"; 28 in "(2)". [different-samples]
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)

# the samples of fixest models are compared too

    Code
      check_samples(list(small, large))
    Message
      ! The models don't use the same observations: 32 in "(1)"; 29 in "(2)". [different-samples]
      i Values are missing in: `wt` (3).
      i So a coefficient can also change because of the sample, not only because of the other variables. If different samples are what you want, say why in the text.
      i To compare the models, fit all of them to the same data:
      
        model_data <- drop_na(data, mpg, hp, region, wt)
      
      i Read more: Know your sample (<https://kleinlennart.github.io/papertable/articles/know-your-sample.html>)

