# Extract the underlying data frame from an hv_data object

Returns the `$data` slot, the tidy data frame each hv_data subclass
carries for ggplot2 consumption. Lets callers use the standard
[`base::as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) /
[`base::data.frame()`](https://rdrr.io/r/base/data.frame.html) coercion
in tidyverse pipelines instead of reaching for the `$data` accessor.

## Usage

``` r
# S3 method for class 'hv_data'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- x:

  An `hv_data` object.

- row.names:

  Ignored; present for base-method-signature consistency.

- optional:

  Ignored; present for base-method-signature consistency.

- ...:

  Ignored.

## Value

The `data.frame` stored in `x$data`.

## Examples

``` r
cm <- hv_correlation_matrix(sample_correlation_data(), c("a1c", "glucose"))
head(as.data.frame(cm))
#>   col_var row_var   x   y
#> 1     a1c glucose 8.1 162
#> 2     a1c glucose 5.8 135
#> 3     a1c glucose 6.9 139
#> 4     a1c glucose 7.3 164
#> 5     a1c glucose 7.0 136
#> 6     a1c glucose 6.4 127
```
