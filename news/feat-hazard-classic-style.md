* `plot.hv_hazard()` gains `ci_geom`. `"line"` draws the confidence limits as
  dashed lines, as the SAS manuscript figures do; the default `"ribbon"` is
  unchanged.
* `hv_hazard()` gains `bars`, a table of error bars drawn at chosen times only,
  the "locate the confidence bands" times of the SAS figures. It reads the
  empirical column names, and draws under either `emp_geom`, steps included.
* New `hv_axes_origin()` finishes a figure with axes that cross at (0, 0): no
  padding past the limits, axis lines drawn over `theme_hv_manuscript()`, which
  blanks them, and no clipping at the panel edge.
