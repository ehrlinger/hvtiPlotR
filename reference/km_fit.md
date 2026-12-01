# Fit a Kaplan-Meier (survfit) model

Wraps
[`survival::survfit`](https://rdrr.io/pkg/survival/man/survfit.html)
using renamed local variables to avoid column-name clashes with the
formula interface.

## Usage

``` r
km_fit(
  data,
  time_col,
  event_col,
  group_col,
  conf_level,
  method,
  weights = NULL
)
```

## Arguments

- data:

  A data frame.

- time_col:

  Name of the time column.

- event_col:

  Name of the event indicator column.

- group_col:

  Name of an optional stratification column, or `NULL`.

- conf_level:

  Confidence level for the CI band (default 0.95).

- method:

  Method for survival curve estimation: `"kaplan-meier"` uses
  product-limit S(t) with logit CI (matches SAS `%kaplan`), or
  `"nelson-aalen"` uses Fleming-Harrington H(t) with a log CI (matches
  SAS `%nelsont`). "Log" is on the survival scale: the interval for
  \\\log S(t) = -H(t)\\ is symmetric, so it is a plain Wald interval on
  \\H(t)\\, not one on \\\log H(t)\\.

- weights:

  Optional numeric vector of case weights, one per row of `data`, or
  `NULL`. When given, the fit uses robust standard errors, since
  weighted counts are not counts.

## Value

A `survfit` object.
