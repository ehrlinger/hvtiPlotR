# cluster-sankey-plot.R
# `node` and `freq` are computed stats provided by ggsankey::StatSankey
# inside after_stat(); suppress R CMD check notes about global variables.
utils::globalVariables(c("node", "freq"))
#
# Cluster stability Sankey diagram.
# Ports the cluster assignment flow chart from the PAM clustering analysis,
# showing how patients move between labeled clusters as the number of
# clusters K increases from 2 to 9.
#
# Key differences from the original script:
#  - No hard-coded column names or ordering vectors; caller supplies
#    cluster_cols and node_levels
#  - Color palette is passed via node_colors (default: Paul Tol's muted nine)
#  - NSE-free internal reshape (.make_sankey_long) avoids ggsankey::make_long()
#    non-standard evaluation
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
#' Sample Cluster Stability Sankey Data
#'
#' Generates a synthetic dataset with one row per patient and columns
#' `C2`–`C9` holding letter-labeled cluster assignments at successive values
#' of K (number of clusters). The hierarchical merge structure follows the
#' pattern from the HVTI PAM clustering analysis:
#'
#' | C9 label | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 |
#' |---|---|---|---|---|---|---|---|---|
#' | A | A | A | A | A | A | A | A | A |
#' | B | B | B | B | B | B | B | B | B |
#' | C | A | C | C | C | C | C | C | C |
#' | D | B | B | D | D | D | D | D | D |
#' | E | A | C | C | E | E | E | E | E |
#' | F | B | B | B | B | F | F | F | F |
#' | G | A | A | A | A | A | G | G | G |
#' | H | B | B | B | B | F | F | H | H |
#' | I | B | B | D | D | D | D | D | I |
#'
#' @param n     Number of patients. Default `300`.
#' @param probs Named numeric vector of C9-level cluster probabilities (must
#'   sum to 1), in the order `c(B, F, H, D, I, C, E, G, A)`. Default uses
#'   approximate equal-area proportions.
#' @param seed  Random seed. Default `42L`.
#'   `NULL` uses the session's random-number stream and sets no seed.
#'
#' @return A data frame with `n` rows and columns `C2`–`C9`, each a factor
#'   ordered by the hierarchical cluster labels.
#'
#' @seealso [hv_sankey()]
#'
#' @examples
#' dta <- sample_cluster_sankey_data(n = 200, seed = 42)
#' head(dta)
#' table(dta$C9)
#' @importFrom stats runif
#' @export
sample_cluster_sankey_data <- function(
    n     = 300L,
    probs = c(B = 0.18, F = 0.12, H = 0.06, D = 0.12, I = 0.04,
              C = 0.14, E = 0.11, G = 0.08, A = 0.15),
    seed  = 42L) {

  .hv_local_seed(seed)

  # Hierarchical merge table: each row is C2:C3:C4:C5:C6:C7:C8:C9
  merge_tree <- list(
    A = c("A", "A", "A", "A", "A", "A", "A", "A"),
    B = c("B", "B", "B", "B", "B", "B", "B", "B"),
    C = c("A", "C", "C", "C", "C", "C", "C", "C"),
    D = c("B", "B", "D", "D", "D", "D", "D", "D"),
    E = c("A", "C", "C", "E", "E", "E", "E", "E"),
    F = c("B", "B", "B", "B", "F", "F", "F", "F"),
    G = c("A", "A", "A", "A", "A", "G", "G", "G"),
    H = c("B", "B", "B", "B", "F", "F", "H", "H"),
    I = c("B", "B", "D", "D", "D", "D", "D", "I")
  )

  # Factor level orderings at each K
  levels_list <- list(
    C2 = c("B", "A"),
    C3 = c("B", "C", "A"),
    C4 = c("B", "D", "C", "A"),
    C5 = c("B", "D", "C", "E", "A"),
    C6 = c("B", "F", "D", "C", "E", "A"),
    C7 = c("B", "F", "D", "C", "E", "G", "A"),
    C8 = c("B", "F", "H", "D", "C", "E", "G", "A"),
    C9 = c("B", "F", "H", "D", "I", "C", "E", "G", "A")
  )

  # Normalize probs
  probs <- probs[names(probs) %in% names(merge_tree)]
  probs <- probs / sum(probs)

  # Assign each patient to a C9 cluster
  c9_assign <- sample(names(probs), size = n, replace = TRUE, prob = probs)

  # Build the full matrix from the merge tree
  col_names <- paste0("C", 2:9)
  mat       <- matrix(NA_character_, nrow = n, ncol = 8L,
                      dimnames = list(NULL, col_names))
  for (i in seq_len(n)) {
    mat[i, ] <- merge_tree[[c9_assign[i]]]
  }

  out <- as.data.frame(mat, stringsAsFactors = FALSE)
  for (col in col_names) {
    out[[col]] <- factor(out[[col]], levels = levels_list[[col]])
  }
  out
}

# ---------------------------------------------------------------------------
# Internal: derive a lineage-preserving node order from the cluster columns.
#
# Returns a single character vector covering every cluster label observed in
# any `cluster_cols` column, ordered so that each child cluster sits next to
# its parent (the coarser-column cluster contributing the plurality of its
# members). Applied to both `node` and `next_node`, this keeps Sankey flows
# short and uncrossed and — because it spans the *union* of all labels —
# eliminates the spurious `NA` filler nodes that arise when an order covers
# only the first column's labels.
#
# Algorithm (incremental, equivalent to a depth-first leaf order):
#   1. Seed with the coarsest column's labels, largest cluster first.
#   2. For each finer column, take each genuinely new label and insert it
#      immediately to the right of its parent — or to the parent's left when
#      the parent is currently the rightmost element, so finer clusters fold
#      inward instead of crossing past the row's edge.
# Plurality ties are broken toward the parent appearing earliest in the order
# derived so far.
.derive_node_order <- function(data, cluster_cols) {
  k <- length(cluster_cols)
  col_chr <- lapply(cluster_cols, function(cc) as.character(data[[cc]]))

  size_at <- function(i, label) sum(col_chr[[i]] == label, na.rm = TRUE)

  # Parent of each level-i label = plurality level-(i-1) label, ties broken by
  # the parent's position in the order built so far.
  parent_of <- function(i, order_so_far) {
    tab <- table(child = col_chr[[i]], parent = col_chr[[i - 1L]])
    parents <- colnames(tab)
    rank <- match(parents, order_so_far)
    rank[is.na(rank)] <- length(order_so_far) + seq_len(sum(is.na(rank)))
    stats::setNames(
      vapply(seq_len(nrow(tab)), function(r) {
        counts <- tab[r, ]
        cand   <- which(counts == max(counts))
        parents[cand[which.min(rank[cand])]]
      }, character(1L)),
      rownames(tab)
    )
  }

  roots <- unique(col_chr[[1L]])
  roots <- roots[!is.na(roots)]             # NA is not a real cluster label
  ord   <- roots[order(vapply(roots, function(r) size_at(1L, r), 0),
                       decreasing = TRUE)]

  for (i in 2:k) {
    pm   <- parent_of(i, ord)               # table() already drops NA labels
    newl <- setdiff(names(pm), ord)
    if (length(newl))
      newl <- newl[order(vapply(newl, function(s) size_at(i, s), 0),
                         decreasing = TRUE)]
    for (ch in newl) {
      pos <- match(pm[[ch]], ord)
      ord <- if (pos == length(ord))
        append(ord, ch, after = pos - 1L)   # parent rightmost -> insert left
      else
        append(ord, ch, after = pos)        # otherwise -> insert right
    }
  }

  # Safety net: guarantee every observed (non-NA) label is covered, so
  # `hv_sankey()` can never coerce one to NA when factoring node/next_node.
  all_labels <- unique(unlist(col_chr, use.names = FALSE))
  all_labels <- all_labels[!is.na(all_labels)]
  c(ord, setdiff(all_labels, ord))
}

# ---------------------------------------------------------------------------
# Internal reshape helper — avoids ggsankey::make_long() NSE
.make_sankey_long <- function(data, cols) {
  k   <- length(cols)
  lst <- vector("list", k)
  for (i in seq_len(k)) {
    next_i    <- if (i < k) i + 1L else NA_integer_
    next_x    <- if (!is.na(next_i)) cols[next_i]                    else NA_character_
    next_node <- if (!is.na(next_i)) as.character(data[[cols[next_i]]]) else NA_character_
    lst[[i]] <- data.frame(
      x         = cols[i],
      node      = as.character(data[[cols[i]]]),
      next_x    = next_x,
      next_node = next_node,
      stringsAsFactors = FALSE
    )
  }
  out         <- do.call(rbind, lst)
  out$x       <- factor(out$x,       levels = cols)
  out$next_x  <- factor(out$next_x,  levels = cols)
  out
}

# ---------------------------------------------------------------------------
# Internal: flow stat that fills each ribbon by the node it enters.
#
# Mapping `fill = next_node` cannot work: ggsankey's flow stat collapses its
# input to one row per node with group_by_all(), so a fill that varies within
# a node would split the node into several stacked boxes. Instead this
# subclass keeps `fill = node` for the stat and replaces `fill` on its output.
# The parent drops `next_node`, but returns one row per distinct
# (x, node, next_x, next_node) flow, sorted by (x, next_x, next_node). Rows
# that tie on that key differ only in their source node and share the same
# next_node, so sorting the distinct flow keys the same way gives each output
# row its destination. The row count is checked so a change in ggsankey's
# output fails loudly rather than coloring ribbons wrongly.
.sankey_dest_flow_stat <- function(base) {
  ggplot2::ggproto("StatHvSankeyFlowDest", base,
    setup_data = function(self, data, params) {
      out  <- ggplot2::ggproto_parent(base, self)$setup_data(data, params)
      keep <- !is.na(data$node) & !is.na(data$next_x) & !is.na(data$next_node)
      keys <- unique(data[keep, c("PANEL", "x", "next_x", "node", "next_node"), drop = FALSE])
      keys <- keys[order(as.integer(keys$PANEL), as.numeric(keys$x), as.numeric(keys$next_x),
                         keys$next_node, method = "radix"), , drop = FALSE]
      if (nrow(keys) != nrow(out))
        stop("plot.hv_sankey(flow_fill = \"destination\"): ggsankey returned ",
             nrow(out), " flows for ", nrow(keys), " distinct transitions; ",
             "this ggsankey version is not supported.", call. = FALSE)
      out$fill <- keys$next_node
      out
    }
  )
}

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

#' Prepare cluster stability Sankey data for plotting
#'
#' Validates a wide cluster-assignment data frame, resolves node level
#' ordering, computes default node colors if not supplied, and pre-computes
#' the long-format Sankey data.  Call \code{\link{plot.hv_sankey}} on the
#' result to obtain a bare \code{ggplot2} Sankey diagram using
#' \pkg{ggsankey} geoms.
#'
#' @details
#' By default (\code{node_levels = NULL}) the node order is read from the data,
#' not from one column's factor levels. We take every label that appears in any
#' \code{cluster_cols} column, so no finer-K cluster is dropped to \code{NA},
#' and place each child next to its parent: the coarser-K cluster that
#' contributes most of its members. Siblings end up together, the way leaves
#' sit in a dendrogram, and the flows stay short and uncrossed. Pass
#' \code{node_levels} yourself to override this; it is then used as given, but
#' it must name every label in the data.
#'
#' @param data          Data frame; one row per patient. Must contain all
#'   columns named in \code{cluster_cols}.
#' @param cluster_cols  Character vector of column names giving the cluster
#'   assignments at each value of K, in ascending K order. Default
#'   \code{paste0("C", 2:9)}.
#' @param node_levels   Character vector giving the display order of node
#'   labels (bottom to top within each column). If \code{NULL} (default), a
#'   lineage-preserving order is derived from the data so each child cluster
#'   sits next to its parent and flows stay uncrossed (see Details). If
#'   supplied, it is used verbatim but must cover every observed cluster
#'   label.
#' @param node_colors   Named character vector mapping node labels to fill
#'   colors. If \code{NULL} (default), labels take Paul Tol's muted palette,
#'   nine colorblind-safe colors, in \code{node_levels} order. When there are
#'   more labels than palette colors the palette is recycled with a warning.
#'   A named vector that covers only some labels overrides those and leaves
#'   the rest at their default color, so \code{c(G = "#CC79A7")} recolors
#'   one node. An unnamed vector is used as given.
#' @param node_colours  The same as \code{node_colors}: an alias kept for
#'   existing code. Give one or the other; both with different values is an
#'   error.
#'
#' @return An object of class \code{c("hv_sankey", "hv_data")}:
#' \describe{
#'   \item{\code{$data}}{The long-format Sankey data frame (four columns:
#'     \code{x}, \code{node}, \code{next_x}, \code{next_node}).}
#'   \item{\code{$meta}}{Named list: \code{cluster_cols}, \code{node_levels},
#'     \code{node_colors} (also as \code{node_colours}, for existing code),
#'     \code{n_patients}, \code{n_k}.}
#'   \item{\code{$tables}}{Empty list.}
#' }
#'
#' @seealso Worked recipe with rendered output:
#'   \url{https://ehrlinger.github.io/hvtiGraphics/sankey.html}.
#' @seealso \code{\link{plot.hv_sankey}},
#'   \code{\link{sample_cluster_sankey_data}}
#'
#' @examples
#' dta <- sample_cluster_sankey_data(n = 300, seed = 42)
#'
#' if (requireNamespace("ggsankey", quietly = TRUE)) {
#'   # 1. Build data object
#'   sn <- hv_sankey(dta)
#'   sn  # prints cluster cols and node count
#'
#'   # 2. Bare plot -- undecorated ggplot returned by plot.hv_sankey
#'   p <- plot(sn)
#'
#'   # 3. Decorate: axis labels and theme
#'   p +
#'     ggplot2::labs(x = NULL, title = "Cluster Stability: K = 2 to 9") +
#'     theme_hv_poster()
#' }
#'
#' @importFrom rlang .data
#' @export
hv_sankey <- function(data,
                         cluster_cols = paste0("C", 2:9),
                         node_levels  = NULL,
                         node_colours = NULL,
                         node_colors  = node_colours) {
  .check_spelling_pair("node_colors", "node_colours", !missing(node_colors), !missing(node_colours),
                       node_colors, node_colours)
  if (!is.data.frame(data))
    stop("`data` must be a data frame.", call. = FALSE)
  missing_cols <- setdiff(cluster_cols, names(data))
  if (length(missing_cols) > 0L)
    stop("Column(s) not found in `data`: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  if (length(cluster_cols) < 2L)
    stop("`cluster_cols` must name at least two columns.", call. = FALSE)

  # Observed labels across every cluster column (the union that node_levels
  # must cover so no label is coerced to NA).
  observed <- unique(unlist(
    lapply(cluster_cols, function(cc) as.character(data[[cc]])),
    use.names = FALSE
  ))
  observed <- observed[!is.na(observed)]

  # Node ordering
  if (is.null(node_levels)) {
    node_levels <- .derive_node_order(data, cluster_cols)
  } else {
    missing_lab <- setdiff(observed, node_levels)
    if (length(missing_lab) > 0L)
      stop("`node_levels` must cover all observed cluster labels; missing: ",
           paste(missing_lab, collapse = ", "), call. = FALSE)
  }

  # Default colors: Tol muted in node_levels order, recycled (with warning)
  # when there are more labels than palette colors. A named node_colors
  # overrides the default only for the labels it names; one that names every
  # label, or an unnamed one, is used as given.
  if (is.null(node_colors) ||
      (!is.null(names(node_colors)) && !all(node_levels %in% names(node_colors)))) {
    n_nodes <- length(node_levels)
    given   <- intersect(names(node_colors), node_levels)
    if (n_nodes > length(.HV_TOL_MUTED_9))
      warning("More node labels (", n_nodes, ") than default colors (",
              length(.HV_TOL_MUTED_9), "); colors will repeat.", call. = FALSE)
    defaults        <- stats::setNames(rep_len(.HV_TOL_MUTED_9, n_nodes), node_levels)
    defaults[given] <- node_colors[given]
    node_colors     <- c(defaults, node_colors[setdiff(names(node_colors), node_levels)])
  }

  # Reshape to long format
  san_dta           <- .make_sankey_long(data, cluster_cols)
  san_dta$node      <- factor(san_dta$node,      levels = node_levels)
  san_dta$next_node <- factor(san_dta$next_node, levels = node_levels)

  new_hv_data(
    data = san_dta,
    meta = .mark_spelling_pairs(list(
      cluster_cols = cluster_cols,
      node_levels  = node_levels,
      node_colors  = node_colors,
      node_colours = node_colors,
      n_patients   = nrow(data),
      n_k          = length(cluster_cols)
    )),
    tables   = list(),
    subclass = "hv_sankey"
  )
}


#' Print an hv_sankey object
#'
#' @param x   An \code{hv_sankey} object from \code{\link{hv_sankey}}.
#' @param ... Ignored.
#' @return \code{x}, invisibly.
#' @export
print.hv_sankey <- function(x, ...) {
  m <- x$meta
  cat("<hv_sankey>\n")
  cat(sprintf("  Patients    : %d\n", m$n_patients))
  cat(sprintf("  K values    : %d  (%s)\n",
              m$n_k, paste(m$cluster_cols, collapse = ", ")))
  cat(sprintf("  Nodes       : %d  (%s)\n",
              length(m$node_levels), paste(m$node_levels, collapse = " ")))
  invisible(x)
}


#' Plot an hv_sankey object
#'
#' Draws a cluster stability Sankey diagram using \pkg{ggsankey} geoms.
#' \strong{Requires the \pkg{ggsankey} package.}  Install with:
#' \preformatted{remotes::install_github("davidsjoberg/ggsankey")}
#'
#' @param x           An \code{hv_sankey} object.
#' @param flow_alpha  Transparency of the flow bands and the dashed column
#'   guides, \eqn{[0, 1]}. Default \code{0.5}.
#' @param label_alpha Transparency of the node-label fill, \eqn{[0, 1]}.
#'   Default \code{0.3} (a light tint behind black text).
#' @param label_size  Font size for node labels in points. Default \code{8}.
#' @param label_hjust Horizontal justification offset for node labels.
#'   Default \code{-0.05}.
#' @param group_labels Optional named character vector mapping a
#'   \code{cluster_cols} value to a milestone label. When supplied, that
#'   column's x-axis tick shows \code{"<col>\\n<label>"}; unlisted columns
#'   show the bare column name. Default \code{NULL} (bare column names).
#' @param alpha       \strong{Deprecated.} If supplied, sets both
#'   \code{flow_alpha} and \code{label_alpha} (back-compatibility) and emits a
#'   message steering you to the two new arguments. Default \code{NULL}.
#' @param flow_fill   Which cluster colors a flow ribbon. `"source"` (the
#'   default) fills each ribbon with the color of the node it leaves, as
#'   earlier releases did. `"destination"` fills it with the color of the node
#'   it enters, so a ribbon arriving at cluster A at K = 7 reads as A rather
#'   than as the K = 6 cluster it came from. Node boxes and labels keep their
#'   own color either way.
#' @param ...         Ignored; present for S3 consistency.
#'
#' @details The x scale leaves extra room right of the last column, where its
#'   node labels hang. The room grows with the number of columns and with
#'   \code{label_size}, sized for a figure about 6.5 in wide; a much narrower
#'   figure may need a larger \code{expand} on the x scale. The y axis (text, ticks, line and title) is dropped:
#'   the vertical position is ggsankey's stacking coordinate and has no
#'   meaning for a reader. It is removed with \code{guides(y = "none")}, so it
#'   stays off when a complete theme such as \code{\link{theme_hv_manuscript}}
#'   is added afterwards.
#'
#' @return A \code{\link[ggplot2]{ggplot}} object using \pkg{ggsankey} geoms.
#'   Compose with \code{scale_fill_manual()}, \code{labs()}, \code{theme()},
#'   and \code{\link{theme_hv_manuscript}}.
#'
#' @seealso \code{\link{hv_sankey}}, \code{\link{theme_hv_manuscript}}
#'
#' @examples
#' dta <- sample_cluster_sankey_data(n = 300, seed = 42)
#'
#' if (requireNamespace("ggsankey", quietly = TRUE)) {
#'   plot(hv_sankey(dta)) +
#'     ggplot2::labs(x = NULL, title = "Cluster Stability: K = 2 to 9") +
#'     theme_hv_poster()
#'
#'   # Subset to K = 2 to 6
#'   plot(hv_sankey(dta, cluster_cols = paste0("C", 2:6))) +
#'     ggplot2::labs(x = NULL) +
#'     theme_hv_poster()
#'
#'   # Color each ribbon by the cluster it flows into
#'   plot(hv_sankey(dta), flow_fill = "destination") +
#'     ggplot2::labs(x = NULL) +
#'     theme_hv_poster()
#' }
#'
#' @importFrom ggplot2 ggplot aes geom_vline labs scale_fill_manual scale_x_discrete theme element_blank
#' @importFrom rlang .data
#' @export
plot.hv_sankey <- function(x,
                              flow_alpha   = 0.5,
                              label_alpha  = 0.3,
                              label_size   = 8,
                              label_hjust  = -0.05,
                              group_labels = NULL,
                              alpha        = NULL,
                              flow_fill    = c("source", "destination"),
                              ...) {
  if (!requireNamespace("ggsankey", quietly = TRUE)) {
    stop(
      "Package 'ggsankey' is required for plot.hv_sankey().\n",
      "Install it with: remotes::install_github(\"davidsjoberg/ggsankey\")",
      call. = FALSE
    )
  }

  if (!is.null(alpha)) {
    .check_alpha(alpha)
    .hv_deprecate("plot.hv_sankey:alpha", sprintf(paste0(
      "plot.hv_sankey(): `alpha` is deprecated; use `flow_alpha` and `label_alpha`. ",
      "Setting both to %s. The old name works until hvtiPlotR %s."), alpha, .hv_removal_version))
    flow_alpha  <- alpha
    label_alpha <- alpha
  }
  .check_alpha(flow_alpha)
  .check_alpha(label_alpha)
  flow_fill <- match.arg(flow_fill)

  if (!is.null(group_labels)) {
    if (!(is.character(group_labels) && !is.null(names(group_labels))))
      stop("`group_labels` must be a named character vector keyed by ",
           "`cluster_cols` values.", call. = FALSE)
    unmatched <- setdiff(names(group_labels), x$meta$cluster_cols)
    if (length(unmatched) > 0L)
      warning("`group_labels` name(s) match no cluster column and are ",
              "ignored: ", paste(unmatched, collapse = ", "), call. = FALSE)
  }

  san_dta      <- x$data
  node_colors <- .meta_spelling(x$meta, "node_colors", "node_colours")

  # x-axis tick labels: milestone annotation for listed columns, bare name else
  cluster_cols <- x$meta$cluster_cols
  x_labels <- vapply(cluster_cols, function(cc) {
    if (!is.null(group_labels) && cc %in% names(group_labels))
      paste0(cc, "\n", group_labels[[cc]])
    else cc
  }, character(1L))

  # Node labels hang right of their column (hjust < 0), so the last column's
  # labels need room past the panel edge or they are clipped. A label is a
  # fixed physical width while the column spacing shrinks as columns are
  # added, so the pad, in column units, grows with the column count and the
  # label size: about 0.9 for eight columns at 8 pt on a 6.5 in figure, and
  # never below 0.3 so a two-column plot is not mostly empty space.
  right_pad <- max(0.3, 0.12 * (label_size / 8) * (length(cluster_cols) - 0.7))

  # geom_sankey() returns a flow layer and a node layer that share one
  # mapping, so the destination color is set after the flow stat runs.
  sankey_layers <- ggsankey::geom_sankey(alpha = flow_alpha)
  if (flow_fill == "destination")
    sankey_layers$flow$stat <- .sankey_dest_flow_stat(sankey_layers$flow$stat)

  p <- ggplot2::ggplot(
    san_dta,
    ggplot2::aes(
      x         = .data$x,
      next_x    = .data$next_x,
      node      = .data$node,
      next_node = .data$next_node,
      fill      = .data$node
    )
  ) +
    ggplot2::geom_vline(
      ggplot2::aes(xintercept = as.numeric(.data$x)),
      linetype = "dashed",
      alpha    = flow_alpha
    ) +
    sankey_layers +
    ggsankey::geom_sankey_label(
      ggplot2::aes(
        label = ggplot2::after_stat(
          paste0(node, "\nn = ", freq)
        ),
        fill  = .data$node
      ),
      alpha  = label_alpha,
      hjust  = label_hjust,
      size   = label_size / ggplot2::.pt,
      color = "black"
    ) +
    # ggsankey::theme_sankey() calls element_rect(size = ), deprecated in
    # ggplot2 3.4.0 in favor of linewidth. The warning is raised inside
    # ggsankey and there is nothing to fix on our side, so it is muffled
    # here rather than left to fire on every hv_sankey() call. Scoped to
    # this one call and to lifecycle warnings only -- any other warning
    # ggsankey raises still surfaces.
    .suppress_deprecation(ggsankey::theme_sankey(base_size = 12)) +
    # a palette deleted from meta leaves ggplot2's default fills (#187)
    (if (!is.null(node_colors)) ggplot2::scale_fill_manual(values = node_colors)) +
    ggplot2::scale_x_discrete(
      labels = x_labels,
      expand = ggplot2::expansion(add = c(0.3, right_pad))
    ) +
    # The y position is ggsankey's stacking coordinate, centered on zero, and
    # carries no meaning for a reader. Dropped through the guide and the
    # label rather than theme(), so a complete theme added afterwards
    # (theme_hv_manuscript() and friends) cannot bring it back.
    ggplot2::guides(y = "none") +
    ggplot2::theme(legend.position = "none") +
    ggplot2::labs(x = NULL, y = NULL)

  p
}
