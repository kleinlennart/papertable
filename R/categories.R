# One label for a whole categorical variable, such as region = "Region": the
# heading, the levels, and the reference are added to the models as rows, before
# modelsummary makes the table. A modelsummary_list is made for this: the
# results of a model, which modelsummary reads like the model itself

model_data <- function(model) {
  if (inherits(model, "fixest")) {
    return(tryCatch(fixest_model_data(model), error = \(cnd) list()))
  }
  # The rows the model used
  data <- tryCatch(stats::model.frame(model), error = \(cnd) NULL)
  if (!is.data.frame(data) || length(data) == 0) {
    data <- tryCatch(
      suppressWarnings(insight::get_data(model, verbose = FALSE)),
      error = \(cnd) NULL
    )
  }
  as.list(data)
}

# fixest models have no model frame, and insight::get_data() returns rows that
# weights or a subset left out. Then the reference could be the wrong level
fixest_model_data <- function(model) {
  data <- as.list(fixest::fixest_data(model))
  data <- data[intersect(all.vars(stats::formula(model)), names(data))]
  rows <- fixest::obs(model)
  lapply(data, \(x) structure(x[rows], label = attr(x, "label", exact = TRUE)))
}

read_categories <- function(model) {
  is_category <- \(x) is.factor(x) || is.character(x) || is.logical(x)
  lapply(Filter(is_category, model_data(model)), \(x) droplevels(as.factor(x)))
}

# Which levels have a coefficient, and which one is the reference? NULL if the
# coefficients of the variable are not differences from one level
match_levels <- function(name, category, terms, contrasts = NULL) {
  levels <- levels(category)
  found <- NULL
  for (between in c("", "::")) {
    # fixest::i() writes region::North
    names <- paste0(name, between, levels)
    if (any(names %in% terms)) {
      found <- names
      break
    }
  }
  if (is.null(found) || !is_treatment(contrasts)) {
    return(NULL)
  }
  has_term <- found %in% terms
  list(
    levels = levels,
    terms = rlang::set_names(found, levels)[has_term],
    reference = utils::head(levels[!has_term], 1),
    reference_term = utils::head(found[!has_term], 1)
  )
}

is_treatment <- function(contrasts) {
  if (is.matrix(contrasts)) {
    return(all(contrasts %in% 0:1) && all(colSums(contrasts) == 1))
  }
  is.null(contrasts) || all(contrasts %in% c("contr.treatment", "contr.SAS"))
}

model_contrasts <- function(model, name) {
  tryCatch(model$contrasts[[name]], error = \(cnd) NULL)
}

# Terms such as regionNorth:sexM for the label region:sex
interaction_terms <- function(name, terms) {
  parts <- strsplit(name, ":", fixed = TRUE)[[1]]
  if (length(parts) < 2) {
    return(character())
  }
  Filter(
    \(term) {
      pieces <- strsplit(gsub("::", "\u001f", term, fixed = TRUE), ":")[[1]]
      length(pieces) == length(parts) && all(startsWith(pieces, parts))
    },
    terms
  )
}

# The categorical variables of each model, or NULL if no label needs them
find_categories <- function(models, labels) {
  panels <- has_panels(models)
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  if (panels) {
    models <- unlist(models, recursive = FALSE)
  }
  categories <- lapply(models, read_categories)
  variables <- unlist(lapply(categories, names))
  terms <- unlist(lapply(categories, \(category) {
    Map(paste0, names(category), lapply(category, levels))
  }))
  needs <- names(labels) %in%
    c(variables, terms) |
    grepl(":", names(labels), fixed = TRUE)
  if (panels) {
    # With shape = "rbind" or "cbind"
    hint_panels(intersect(names(labels), variables))
    return(NULL)
  }
  if (any(needs)) categories
}

category_names <- function(panels) {
  unlist(lapply(unlist(panels, recursive = FALSE), \(model) {
    names(read_categories(model))
  }))
}

has_panels <- function(models) {
  rlang::is_bare_list(models) && any(vapply(models, rlang::is_bare_list, NA))
}

# Changes the results of the models, and says which rows belong to what:
#   coef_map: as in modelsummary, but with the new rows
#   text:     what the new rows show
add_categories <- function(results, models, categories, labels, reference) {
  if (!rlang::is_bare_list(models)) {
    models <- list(models)
  }
  terms <- lapply(results, \(result) unique(result$tidy$term))
  rows <- list(
    coef_map = character(),
    text = character(),
    headings = character(),
    levels = character(),
    single = labels
  )

  for (name in names(labels)) {
    label <- labels[[name]]
    if (name %in% unlist(terms)) {
      rows$coef_map[[name]] <- label
      # A label for one level, which is the reference in another model
      if (reference) {
        results <- add_level_reference(results, models, categories, terms, name)
      }
      next
    }

    matches <- Map(
      \(model, category, terms) {
        if (!is.null(category[[name]])) {
          contrasts <- model_contrasts(model, name)
          match_levels(name, category[[name]], terms, contrasts)
        }
      },
      models,
      categories,
      terms
    )
    has <- which(lengths(matches) > 0)

    if (length(has) == 0) {
      others <- other_terms(name, categories, terms)
      if (length(others) > 0) {
        rows$coef_map[others] <- others
        rows$text[others] <- escape_markdown(others)
        rows$single <- rows$single[names(rows$single) != name]
        first <- Position(\(x) any(others %in% x), terms)
        hint_no_reference(name, others, categories, data_of(models[[first]]))
      } else {
        rows$coef_map[[name]] <- label
        if (reference) {
          results <- add_level_reference(
            results,
            models,
            categories,
            terms,
            name
          )
        }
      }
      next
    }

    group <- describe_levels(name, label, matches[has], reference)
    for (i in has) {
      results[[i]]$tidy <- add_rows(results[[i]]$tidy, matches[[i]], group)
    }
    rows$coef_map[group$ids] <- group$ids
    rows$text[group$ids] <- group$text
    rows$headings <- c(rows$headings, group$heading)
    rows$levels <- c(rows$levels, group$indented)
    rows$single <- rows$single[names(rows$single) != name]

    hint_references(name, matches[has])
    first <- has[[1]]
    hint_levels(
      name,
      categories[[first]][[name]],
      matches[[first]],
      data_of(models[[first]])
    )
  }
  hint_interactions(names(labels), categories, terms)
  list(results = results, rows = rows)
}

describe_levels <- function(name, label, matches, show_reference) {
  levels <- unique(unlist(lapply(matches, \(x) x$levels)))
  references <- unique(unlist(lapply(matches, \(x) x$reference)))
  shown <- union(
    if (show_reference) references,
    unlist(lapply(matches, \(x) names(x$terms)))
  )
  shown <- levels[levels %in% shown]
  one <- length(references) == 1

  if (one && length(levels) == 2) {
    level <- setdiff(levels, references)
    id <- level_id(name, level)
    text <- sprintf(
      "%s: %s (ref. %s)",
      label,
      level_text(level),
      level_text(references)
    )
    return(list(name = name, ids = id, text = text, add_reference = FALSE))
  }

  heading <- paste0("heading: ", name)
  if (one && !show_reference) {
    label <- sprintf("%s (reference: %s)", label, level_text(references))
  }
  text <- level_text(shown)
  if (one) {
    text[shown == references] <- paste(level_text(references), "(reference)")
  }
  list(
    name = name,
    ids = c(heading, level_id(name, shown)),
    text = c(label, text),
    heading = heading,
    indented = level_id(name, shown),
    add_reference = show_reference
  )
}

level_id <- function(name, level) {
  if (length(level) == 0) character() else paste0(name, ": ", level)
}

# TRUE and FALSE are the levels of a yes/no variable
level_text <- function(level) {
  level[level == "TRUE"] <- "yes"
  level[level == "FALSE"] <- "no"
  escape_markdown(level)
}

# The levels come from the data, so they are not Markdown: 1. is no list
escape_markdown <- function(x) {
  x <- gsub("([\\\\`*_\\[\\]<>#~^$|])", "\\\\\\1", x, perl = TRUE)
  x <- sub("^([-+])", "\\\\\\1", x)
  sub("^([0-9]+)([.)])", "\\1\\\\\\2", x)
}

add_rows <- function(tidy, match, group) {
  new <- c(
    group$heading,
    if (group$add_reference) level_id(group$name, match$reference)
  )
  new <- lapply(new, \(id) empty_row(tidy, match, id))

  is_level <- match(tidy$term, match$terms)
  tidy$term <- ifelse(
    is.na(is_level),
    tidy$term,
    level_id(group$name, names(match$terms)[is_level])
  )
  do.call(rbind, c(list(tidy), new))
}

# An estimate of 0 without a standard error is how modelsummary finds the
# reference. The heading is written in the same way, and its cells are emptied
empty_row <- function(tidy, match, id) {
  row <- tidy[tidy$term == match$terms[[1]], , drop = FALSE]
  row[vapply(row, is.numeric, NA)] <- NA_real_
  row$estimate <- 0
  row$term <- id
  row
}

add_level_reference <- function(results, models, categories, terms, name) {
  for (i in seq_along(results)) {
    if (name %in% terms[[i]]) {
      next
    }
    for (variable in names(categories[[i]])) {
      match <- match_levels(
        variable,
        categories[[i]][[variable]],
        terms[[i]],
        model_contrasts(models[[i]], variable)
      )
      if (identical(match$reference_term, name)) {
        tidy <- results[[i]]$tidy
        results[[i]]$tidy <- rbind(tidy, empty_row(tidy, match, name))
      }
    }
  }
  results
}

# Coefficients of an ordered factor, of other contrasts, or of an interaction
other_terms <- function(name, categories, terms) {
  unique(unlist(Map(
    \(category, terms) {
      if (!is.null(category[[name]])) {
        terms <- terms[startsWith(terms, name)]
        terms[!grepl("(?<!:):(?!:)", terms, perl = TRUE)]
      } else {
        interaction_terms(name, terms)
      }
    },
    categories,
    terms
  )))
}

show_categories <- function(table, rows) {
  ids <- table@data[[1]]
  # The standard error below a coefficient has no name of its own
  owner <- ids[pmax(cummax(seq_along(ids) * (ids != "")), 1)]
  headings <- which(ids %in% rows$headings)
  numbers <- seq_len(ncol(table))[-1]

  if (length(headings) > 0) {
    table <- tinytable::format_tt(
      table,
      i = headings,
      j = numbers,
      fn = \(x) rep("", length(x))
    )
  }
  # The APSA manual (p. 59) has an em dash for empty cells
  table <- tinytable::format_tt(
    table,
    i = setdiff(seq_along(ids), headings),
    j = numbers,
    replace = list("\u2014" = "-") # new = old
  )
  if (length(rows$text) > 0) {
    table <- tinytable::format_tt(
      table,
      j = 1,
      replace = as.list(rlang::set_names(names(rows$text), rows$text))
    )
  }
  indented <- which(owner %in% rows$levels)
  if (length(indented) > 0) {
    table <- tinytable::style_tt(table, i = indented, j = 1, indent = 1)
  }
  table
}
