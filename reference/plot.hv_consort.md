# Render a CONSORT flow diagram

Draws the grid-based diagram stored in an `hv_consort` object on a new
graphics page.

## Usage

``` r
# S3 method for class 'hv_consort'
plot(x, ...)
```

## Arguments

- x:

  An `hv_consort` from
  [`hv_consort()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort.md).

- ...:

  Ignored; present for S3 consistency.

## Value

`x`, invisibly.

## See also

[`hv_consort()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort.md),
[`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)

## Examples

``` r
cohort <- data.frame(
  mrn = paste0("P", 1:50),
  age = c(rep(12, 5), rep(60, 45))
)
tracker <- hv_consort_start(cohort, patient_id_col = "mrn") |>
  hv_consort_exclude(label = "Analyzed", col = "excl_age",
                     age < 18 ~ "Age < 18")
plot(hv_consort(tracker))

```
