# Prepare cluster stability Sankey data for plotting

Validates a wide cluster-assignment data frame, resolves node level
ordering, computes default node colors if not supplied, and pre-computes
the long-format Sankey data. Call
[`plot.hv_sankey`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
on the result to obtain a bare `ggplot2` Sankey diagram.

## Usage

``` r
hv_sankey(
  data,
  cluster_cols = paste0("C", 2:9),
  node_levels = NULL,
  node_colours = NULL,
  node_colors = node_colours
)
```

## Arguments

- data:

  Data frame; one row per patient. Must contain all columns named in
  `cluster_cols`.

- cluster_cols:

  Character vector of column names giving the cluster assignments at
  each value of K, in ascending K order. Default `paste0("C", 2:9)`.

- node_levels:

  Character vector giving the display order of node labels (bottom to
  top within each column). If `NULL` (default), a lineage-preserving
  order is derived from the data so each child cluster sits next to its
  parent and flows stay uncrossed (see Details). If supplied, it is used
  verbatim but must cover every observed cluster label.

- node_colours:

  The same as `node_colors`: an alias kept for existing code. Give one
  or the other; both with different values is an error.

- node_colors:

  Named character vector mapping node labels to fill colors. If `NULL`
  (default), labels take Paul Tol's muted palette, nine colorblind-safe
  colors, in `node_levels` order. When there are more labels than
  palette colors the palette is recycled with a warning. A named vector
  that covers only some labels overrides those and leaves the rest at
  their default color, so `c(G = "#CC79A7")` recolors one node. An
  unnamed vector is used as given.

## Value

An object of class `c("hv_sankey", "hv_data")`:

- `$data`:

  The long-format Sankey data frame (four columns: `x`, `node`,
  `next_x`, `next_node`).

- `$meta`:

  Named list: `cluster_cols`, `node_levels`, `node_colors` (also as
  `node_colours`, for existing code), `n_patients`, `n_k`.

- `$tables`:

  Empty list.

## Details

By default (`node_levels = NULL`) the node order is read from the data,
not from one column's factor levels. We take every label that appears in
any `cluster_cols` column, so no finer-K cluster is dropped to `NA`, and
place each child next to its parent: the coarser-K cluster that
contributes most of its members. Siblings end up together, the way
leaves sit in a dendrogram, and the flows stay short and uncrossed. Pass
`node_levels` yourself to override this; it is then used as given, but
it must name every label in the data.

## See also

Worked recipe with rendered output:
<https://ehrlinger.github.io/hvtiGraphics/sankey.html>.

[`plot.hv_sankey`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md),
[`sample_cluster_sankey_data`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_cluster_sankey_data.md)

## Examples

``` r
dta <- sample_cluster_sankey_data(n = 300, seed = 42)

# 1. Build data object
sn <- hv_sankey(dta)
sn  # prints cluster cols and node count
#> <hv_sankey>
#>   Patients    : 300
#>   K values    : 8  (C2, C3, C4, C5, C6, C7, C8, C9)
#>   Nodes       : 9  (B F H D I C E G A)

# 2. Bare plot -- undecorated ggplot returned by plot.hv_sankey
p <- plot(sn)

# 3. Decorate: axis labels and theme
p +
  ggplot2::labs(x = NULL, title = "Cluster Stability: K = 2 to 9") +
  theme_hv_poster()

```
