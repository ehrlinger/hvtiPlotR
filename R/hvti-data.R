###############################################################################
## hvti-data.R
##
## Base class infrastructure for hvtiPlotR data objects.
##
## Every hvtiPlotR data-preparation function returns an object of a specific
## subclass (e.g. "hv_survival", "hv_mirror_hist") that also inherits from the
## common base class "hv_data".  This file defines:
##
##   new_hv_data()     -- internal constructor used by every hv_*() function
##   print.hv_data()   -- default print for any hv_data subclass
##   plot.hv_data()    -- fallback that gives a clear error instead of
##                          silently calling plot.default()
##   is_hv_data()      -- lightweight predicate for user code and tests
##
## Object structure (guaranteed for every hv_data subclass):
##
##   $data    <data.frame>  Primary tidy data frame ready for ggplot2.
##   $meta    <list>        Column names used, method parameters, computed
##                          statistics -- anything needed to reconstruct or
##                          describe the object without re-running the model.
##   $tables  <list>        Auxiliary objects (risk tables, report tables,
##                          named vectors, etc.).  May be an empty list.
##
## Individual subclasses may add further named elements beyond these three,
## but $data, $meta, and $tables are always present.
##
###############################################################################


# ---------------------------------------------------------------------------
# Internal constructor
# ---------------------------------------------------------------------------

#' Construct a validated hv_data object
#'
#' This is the single internal entry point used by every `hv_*()` function
#' to create its return value.  It enforces the three-slot contract
#' (`$data`, `$meta`, `$tables`) and attaches the two-level S3 class vector.
#'
#' @param data     A data frame holding the primary tidy data ready for ggplot2.
#' @param meta     A named list of metadata (column names, method choices,
#'   computed statistics, etc.).
#' @param tables   A named list of auxiliary objects, typically data frames
#'   (risk tables, report tables, etc.) but may also contain vectors or other
#'   R objects (e.g. named integer vectors for set counts).  May be `list()`.
#' @param subclass A single string naming the specific subclass
#'   (e.g. `"hv_survival"`).
#'
#' @return A named list of class `c(subclass, "hv_data")`.
#' @keywords internal
new_hv_data <- function(data, meta, tables = list(), subclass) {
  stopifnot(is.data.frame(data))
  stopifnot(is.list(meta))
  stopifnot(is.list(tables))
  stopifnot(is.character(subclass), length(subclass) == 1L, nzchar(subclass))

  structure(
    list(data = data, meta = meta, tables = tables),
    class = c(subclass, "hv_data")
  )
}


# ---------------------------------------------------------------------------
# Base class S3 methods
# ---------------------------------------------------------------------------

#' Print an hv_data object
#'
#' Default print method for any `hv_data` subclass.  Subclasses may
#' override this with a more informative implementation (see
#' `print.hv_survival()` for an example), but all fall back to this when
#' no specific method is registered.
#'
#' @param x   An `hv_data` object.
#' @param ... Ignored; present for S3 consistency.
#'
#' @return `x`, invisibly.
#' @keywords internal
#' @export
print.hv_data <- function(x, ...) {
  cat(sprintf("<%s>\n", class(x)[1L]))
  cat(sprintf("  rows \u00d7 cols : %d \u00d7 %d\n",
              nrow(x$data), ncol(x$data)))
  if (length(x$meta) > 0L)
    cat(sprintf("  meta        : %s\n",
                paste(names(x$meta), collapse = ", ")))
  if (length(x$tables) > 0L)
    cat(sprintf("  tables      : %s\n",
                paste(names(x$tables), collapse = ", ")))
  invisible(x)
}


#' Plot fallback for hv_data objects
#'
#' Called when `plot()` is dispatched to an `hv_data` subclass that has no
#' registered `plot.<subclass>()` method.  Issues a clear error rather than
#' silently falling through to [graphics::plot.default()].
#'
#' @param x   An `hv_data` object.
#' @param ... Ignored.
#'
#' @return Does not return; always signals an error.
#' @keywords internal
#' @export
plot.hv_data <- function(x, ...) {
  stop(
    sprintf(
      "No plot() method is registered for class '%s'.\n",
      class(x)[1L]
    ),
    "This is likely a bug in hvtiPlotR -- please file an issue.",
    call. = FALSE
  )
}


#' Summarize an hv_data object
#'
#' Prints the standard one-screen header (via [print.hv_data()] or the
#' subclass override) and then walks the object's `$tables` slot, printing
#' each named auxiliary table with a header. Lets callers see the underlying
#' risk tables, report tables, diagnostics, etc. without having to know the
#' `$tables` accessor path.
#'
#' Subclasses can override this with a more curated layout, but the default
#' implementation is enough for every shipping hv_data subclass.
#'
#' @param object An `hv_data` object.
#' @param ...    Forwarded to the underlying `print()` method.
#'
#' @return `object`, invisibly.
#' @examples
#' cm <- hv_correlation_matrix(sample_correlation_data(), c("a1c", "glucose"))
#' summary(cm)
#'
#' @export
summary.hv_data <- function(object, ...) {
  print(object, ...)
  for (nm in names(object$tables)) {
    cat(sprintf("\n--- $tables$%s ---\n", nm))
    print(object$tables[[nm]])
  }
  invisible(object)
}


#' Produce a ggplot from an hv_data object (`autoplot` generic)
#'
#' Re-exports ggplot2's [ggplot2::autoplot()] for `hv_data` objects so callers
#' who prefer the ggplot2-ecosystem verb (`broom` / `ggfortify` / `ggsurvfit`
#' all use it) can write `autoplot(km)` interchangeably with `plot(km)`.
#'
#' Dispatches to the registered `plot.<subclass>()` method, so any args
#' that work with `plot()` work with `autoplot()`.
#'
#' @param object An `hv_data` object.
#' @param ...    Forwarded to the subclass's `plot()` method.
#'
#' @return A `ggplot` object (or a `patchwork` composite when the underlying
#'   `plot()` method returns one, e.g. for `hv_upset`).
#'
#' @importFrom ggplot2 autoplot
#' @examples
#' cm <- hv_correlation_matrix(sample_correlation_data(), c("a1c", "glucose"))
#' ggplot2::autoplot(cm)
#'
#' @export
autoplot.hv_data <- function(object, ...) {
  plot(object, ...)
}

# Re-export ggplot2's autoplot() generic so callers who load only
# hvtiPlotR (without library(ggplot2)) can still write `autoplot(km)`.
# The S3 method registration above isn't enough on its own — without
# this re-export, the generic isn't visible in the hvtiPlotR namespace,
# and the test suite would be order-dependent on whether ggplot2 was
# previously attached.

#' @importFrom ggplot2 autoplot
#' @export
ggplot2::autoplot


#' Extract the underlying data frame from an hv_data object
#'
#' Returns the `$data` slot, the tidy data frame each hv_data subclass
#' carries for ggplot2 consumption. Lets callers use the standard
#' [base::as.data.frame()] / [base::data.frame()] coercion in tidyverse
#' pipelines instead of reaching for the `$data` accessor.
#'
#' @param x         An `hv_data` object.
#' @param row.names Ignored; present for base-method-signature consistency.
#' @param optional  Ignored; present for base-method-signature consistency.
#' @param ...       Ignored.
#'
#' @return The `data.frame` stored in `x$data`.
#' @examples
#' cm <- hv_correlation_matrix(sample_correlation_data(), c("a1c", "glucose"))
#' head(as.data.frame(cm))
#'
#' @export
# row.names is dictated by the as.data.frame generic, not chosen here. Renaming
# it would break the signature match that S3 dispatch relies on.
as.data.frame.hv_data <- function(x, row.names = NULL, optional = FALSE, ...) { # nolint: object_name_linter.
  x$data
}


# ---------------------------------------------------------------------------
# Predicate
# ---------------------------------------------------------------------------

#' Test whether an object is an hvtiPlotR data object
#'
#' @param x Any R object.
#' @return `TRUE` if `x` inherits from `"hv_data"`, `FALSE` otherwise.
#' @seealso [summary.hv_data()], [autoplot.hv_data()], [as.data.frame.hv_data()]
#' @examples
#' d <- sample_correlation_data(n = 50)
#' is_hv_data(hv_correlation_matrix(d, c("a1c", "glucose")))
#' is_hv_data(d)
#' @export
is_hv_data <- function(x) inherits(x, "hv_data")
