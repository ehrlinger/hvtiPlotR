# sankey-vendored.R
#
# The Sankey layers plot.hv_sankey() draws, vendored from ggsankey
# (https://github.com/davidsjoberg/ggsankey, commit b675d0d, 2024-04-04),
# Copyright (c) 2021 David Sjoberg, MIT license; see inst/COPYRIGHTS.
#
# ggsankey is not on CRAN, and as a strong dependency it failed
# R CMD check --as-cran's incoming-feasibility check. Only what
# plot.hv_sankey() uses is here: geom_sankey(), geom_sankey_label(),
# theme_sankey(), their three stats and their helpers. The alluvial, bump and
# make_long() parts of ggsankey are not. Nothing here is exported.
#
# Changes from upstream, none of which alters the computed layer data
# (test_sankey_vendored.R compares against ggsankey's own output):
#   - magrittr's %>% is the native |> pipe;
#   - purrr::map_dfr() is dplyr::bind_rows(lapply()), purrr::flatten() is c(),
#     tidyr::drop_na() is a dplyr::filter() on the same columns, and the
#     stringr calls in prepare_params() are their base-R regex equivalents;
#   - theme_sankey() passes linewidth, not the size argument ggplot2 3.4.0
#     deprecated in element_rect();
#   - the type = "alluvial" branches, which plot.hv_sankey() never takes, are
#     dropped; type is fixed to "sankey".

utils::globalVariables(c(
  "x", "next_x", "next_node", "n_x", "n_next_x", "PANEL", "value", "shift",
  "flow_freq", "ymin", "ymax", "xmin", "xmax", "ymin_end", "ymax_end",
  "xmin_end", "xmax_end", "cum_flow_freq", "cum_flow_freq_end",
  "flow_start_ymax", "flow_end_ymax", "r"
))

# ** Support functions ----------

# Split `...` into flow-layer and node-layer parameters: `flow.<aes>` goes to
# the flow layer only, `node.<aes>` to the node layer only, a bare `<aes>` to
# both.
.sankey_prepare_params <- function(...) {
  split_for <- function(keep, drop) {
    aes <- list(...)
    nms <- names(aes)
    m   <- regexpr(paste0("(?<=", keep, ".).*"), nms, perl = TRUE)
    removes  <- regmatches(nms, m)
    removes2 <- grep(drop, nms, value = TRUE)
    aes[c(removes, removes2)] <- NULL
    names(aes) <- gsub(paste0(keep, "."), "", names(aes))
    aes
  }
  list(split_for("flow", "node"), split_for("node", "flow"))
}

.sankey_default_space <- function(.df) {
  .df |>
    dplyr::group_by(.data$n_x) |>
    dplyr::summarize(n_groups = dplyr::n_distinct(.data$node),
                     freq = sum(.data$freq, na.rm = TRUE)) |>
    dplyr::mutate(v = .data$freq / .data$n_groups / 4) |>
    dplyr::pull(.data$v) |>
    max()
}

.sankey_sigmoid <- function(x_from, x_to, y_from, y_to, smooth = 5, n = 300) {
  x <- seq(-smooth, smooth, length = n)
  y <- exp(x) / (exp(x) + 1)
  data.frame(x = (x + smooth) / (smooth * 2) * (x_to - x_from) + x_from,
             y = y * (y_to - y_from) + y_from)
}

# Node frequencies and stacked positions for one panel: shared by the node
# and label stats, and the first half of the flow stat. Upstream repeats this
# block in each stat.
.sankey_stack_nodes <- function(data, params, drop_next_x = TRUE) {
  if (!("value" %in% names(data))) {
    data <- data |>
      dplyr::mutate(group = 1) |>
      dplyr::select(-n_next_x, -next_node, -next_x) |>
      dplyr::group_by_all() |>
      dplyr::summarize(freq = dplyr::n(), .groups = "keep") |>
      dplyr::ungroup()
  } else {
    drop <- if (drop_next_x) c("n_next_x", "next_node", "next_x")
            else c("n_next_x", "next_node")
    data <- data |>
      dplyr::mutate(group = 1) |>
      dplyr::select(-dplyr::all_of(drop)) |>
      dplyr::group_by_at(dplyr::vars(dplyr::everything(), -value)) |>
      dplyr::summarize(freq = sum(value, na.rm = TRUE), .groups = "keep") |>
      dplyr::ungroup()
  }

  if (is.null(params$space)) {
    params$space <- .sankey_default_space(data)
  }

  data <- data |>
    dplyr::group_by(n_x) |>
    dplyr::mutate(ymax = cumsum(freq) + (dplyr::row_number() - 1) * params$space,
                  ymin = ymax - freq) |>
    dplyr::ungroup()

  data <- data |>
    dplyr::group_by(n_x) |>
    dplyr::mutate(ymin = ymin - max(ymax) / 2,
                  ymax = ymax - max(ymax) / 2) |>
    dplyr::ungroup()

  data |>
    dplyr::mutate(xmin = n_x - params$width / 2,
                  xmax = n_x + params$width / 2)
}

.sankey_numeric_x <- function(data) {
  dplyr::mutate(data, dplyr::across(c(x, next_x), ~ as.numeric(.),
                                    .names = "n_{.col}"))
}

.sankey_shift <- function(data) {
  if ("shift" %in% names(data)) {
    data <- dplyr::mutate(data, dplyr::across(dplyr::contains("y"), ~ . + shift))
  }
  data
}

# Each stat lays out every panel on its own.
.sankey_by_panel <- function(data, f) {
  dplyr::bind_rows(lapply(unique(data$PANEL), function(p) {
    f(dplyr::filter(data, PANEL == p))
  }))
}

# FLOW LAYER ---------
# The three .StatSankey* objects are ggproto classes, CamelCase by ggplot2
# convention, hence their object_name nolint.
.StatSankeyFlow <- ggplot2::ggproto("StatSankeyFlow", ggplot2::Stat, # nolint: object_name_linter.
  extra_params = c("n_grid", "na.rm", "type", "width", "space", "smooth"),

  setup_data = function(data, params) {
    .sankey_by_panel(data, function(data) {
      data <- .sankey_numeric_x(data)

      flow_data <- data |>
        dplyr::mutate(group = 1) |>
        dplyr::group_by(n_x, node, n_next_x, next_node)
      flow_data <- if (!("value" %in% names(data))) {
        dplyr::summarize(flow_data, flow_freq = dplyr::n(), .groups = "keep")
      } else {
        dplyr::summarize(flow_data, flow_freq = sum(value, na.rm = TRUE),
                         .groups = "keep")
      }
      flow_data <- dplyr::ungroup(flow_data)

      data <- .sankey_shift(.sankey_stack_nodes(data, params))

      df <- data |>
        dplyr::left_join(flow_data, by = c("n_x", "node"))

      flows <- df |>
        dplyr::left_join(
          df |>
            dplyr::select(n_x, node, ymin_end = ymin, ymax_end = ymax,
                          xmin_end = xmin, xmax_end = xmax) |>
            dplyr::distinct(),
          by = c("n_next_x" = "n_x", "next_node" = "node")
        ) |>
        dplyr::filter(dplyr::if_all(
          c(n_x, node, next_node, n_next_x, ymax_end, ymin_end, xmax_end, xmin_end),
          ~ !is.na(.x)
        )) |>
        dplyr::mutate(r = dplyr::row_number()) |>
        dplyr::arrange(n_x, -r) |>
        dplyr::select(-r) |>
        dplyr::group_by(n_x, node) |>
        dplyr::mutate(cum_flow_freq = cumsum(flow_freq) - flow_freq) |>
        dplyr::ungroup() |>
        dplyr::group_by(n_x, n_next_x, node, next_node) |>
        dplyr::mutate(flow_start_ymax = ymax - cum_flow_freq,
                      flow_start_ymin = flow_start_ymax - flow_freq)

      flows <- flows |>
        dplyr::arrange(n_x, n_next_x, next_node) |>
        dplyr::group_by(n_next_x, next_node) |>
        dplyr::mutate(cum_flow_freq_end = cumsum(flow_freq) - flow_freq) |>
        dplyr::mutate(flow_end_ymax = ymax_end - cum_flow_freq_end,
                      flow_end_ymin = flow_end_ymax - flow_freq) |>
        dplyr::ungroup()

      flows <- flows |>
        dplyr::select(-n_x, -node, -freq, -ymax, -ymin, -xmin, -n_next_x,
                      -next_node, -flow_freq, -ymin_end, -ymax_end, -xmax_end,
                      -cum_flow_freq, -cum_flow_freq_end) |>
        dplyr::mutate(group = dplyr::row_number())

      flows |>
        dplyr::mutate(smooth = params$smooth) |>
        as.data.frame()
    })
  },

  compute_group = function(data, scales) {
    out1 <- .sankey_sigmoid(data$xmax, data$xmin_end, data$flow_start_ymax,
                            data$flow_end_ymax, smooth = data$smooth)
    out2 <- .sankey_sigmoid(data$xmin_end, data$xmax, data$flow_end_ymin,
                            data$flow_start_ymin, smooth = data$smooth)
    dplyr::bind_rows(out1, out2)
  }
)

# LABEL LAYER ---------
.StatSankeyText <- ggplot2::ggproto("StatSankeyText", ggplot2::Stat, # nolint: object_name_linter.
  extra_params = c("n_grid", "na.rm", "type", "width", "space"),

  setup_data = function(data, params) {
    .sankey_by_panel(data, function(data) {
      data <- .sankey_stack_nodes(.sankey_numeric_x(data), params,
                                  drop_next_x = FALSE)
      data <- data |>
        dplyr::mutate(x = n_x,
                      y = ymin + (ymax - ymin) / 2)
      as.data.frame(.sankey_shift(data))
    })
  },

  compute_group = function(data, scales) {
    data
  }
)

# NODE LAYER -------
.StatSankeyNode <- ggplot2::ggproto("StatSankeyNode", ggplot2::Stat, # nolint: object_name_linter.
  extra_params = c("n_grid", "na.rm", "type", "width", "space", "smooth"),

  setup_data = function(data, params) {
    .sankey_by_panel(data, function(data) {
      data <- .sankey_stack_nodes(.sankey_numeric_x(data), params)
      as.data.frame(.sankey_shift(data))
    })
  },

  compute_group = function(data, scales) {
    data
  }
)

# geom_sankey(): a flow layer and a node layer that share one mapping.
# na.rm, show.legend and inherit.aes are ggplot2's own layer argument names.
.geom_sankey <- function(mapping = NULL, data = NULL, position = "identity",
                         na.rm = FALSE, show.legend = NA, space = NULL, # nolint: object_name_linter.
                         width = .1, smooth = 8, inherit.aes = TRUE, ...) { # nolint: object_name_linter.
  params_list <- .sankey_prepare_params(...)
  shared <- list(na.rm = na.rm, width = width, space = space,
                 smooth = smooth, type = "sankey")

  list(
    flow = ggplot2::layer(
      stat = .StatSankeyFlow, data = data, mapping = mapping,
      geom = "polygon", position = position, show.legend = show.legend,
      inherit.aes = inherit.aes, params = c(shared, params_list[[1]])
    ),
    node = ggplot2::layer(
      stat = .StatSankeyNode, data = data, mapping = mapping,
      geom = ggplot2::GeomRect, position = position,
      show.legend = show.legend, inherit.aes = inherit.aes,
      params = c(shared, params_list[[2]])
    )
  )
}

# geom_sankey_label(): node labels, centered on each node. Needs the same
# aesthetics as the .geom_sankey() call it labels.
.geom_sankey_label <- function(mapping = NULL, data = NULL,
                               position = "identity", na.rm = FALSE, # nolint: object_name_linter.
                               show.legend = NA, space = NULL, width = .1, # nolint: object_name_linter.
                               inherit.aes = TRUE, ...) { # nolint: object_name_linter.
  list(
    label = ggplot2::layer(
      stat = .StatSankeyText, data = data, mapping = mapping,
      geom = "label", position = position, show.legend = show.legend,
      inherit.aes = inherit.aes,
      params = c(list(na.rm = na.rm, width = width, space = space,
                      type = "sankey"), list(...))
    )
  )
}

# theme_sankey(): theme_bw() without borders, grid lines or a y axis.
.theme_sankey <- function(base_size = 11, base_family = "",
                          base_line_size = base_size / 22,
                          base_rect_size = base_size / 22) {
  ggplot2::theme_bw(
    base_size = base_size,
    base_family = base_family,
    base_line_size = base_line_size,
    base_rect_size = base_rect_size
  ) %+replace%
    ggplot2::theme(
      panel.border = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      axis.line = ggplot2::element_line(color = "black",
                                        linewidth = ggplot2::rel(1)),
      legend.key = ggplot2::element_blank(),
      strip.background = ggplot2::element_rect(
        fill = "white",
        color = "transparent",
        linewidth = ggplot2::rel(2)
      ),
      complete = TRUE,
      axis.line.y = ggplot2::element_blank(),
      axis.line.x = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_blank(),
      axis.ticks.y = ggplot2::element_blank(),
      axis.ticks.x = ggplot2::element_blank()
    )
}
