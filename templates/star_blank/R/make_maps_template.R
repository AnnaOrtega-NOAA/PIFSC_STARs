# ==============================================================================
# R/make_maps_template.R
# Generate DPS boundary & nesting-site maps dynamically into figures/ at render
# time (do NOT commit .png files to Git). Coordinate GIS layers with Jennifer.
# ==============================================================================
generate_star_maps <- function(out_dir = "figures") {
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  # TODO: Add sf + rnaturalearth + ggplot2 map code for Fig1_DPS_Boundary.png
  # and Fig2_Nesting_Sites.png using relative paths.
}
