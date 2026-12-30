suppressPackageStartupMessages({
  library(dplyr)
  library(knitr)
  library(flextable)
})

load_star_vars <- function(path = "_variables.yml") {
  if (file.exists(path) && requireNamespace("yaml", quietly = TRUE)) {
    yaml::read_yaml(path)
  } else list()
}

load_star_results <- function(data_dir = "data") {
  read_if <- function(f) {
    p <- file.path(data_dir, f)
    if (file.exists(p)) read.csv(p, stringsAsFactors = FALSE) else NULL
  }
  list(
    pooled_tab = read_if("Pooled_Full_vs_3RI_Summary.csv"),
    site_tab   = read_if("Trend_Abundance_All_Beaches.csv"),
    elig_tab   = read_if("Eligibility_Screen_3RI_1yrGap.csv")
  )
}

fmt_pifsc_table <- function(df, col_widths = NULL, align_right = NULL, font_size = 9.0) {
  ft <- flextable::flextable(df) |>
    flextable::font(fontname = "Calibri", part = "all") |>
    flextable::fontsize(size = font_size, part = "all") |>
    flextable::bold(part = "header") |>
    flextable::bg(bg = "#003087", part = "header") |>
    flextable::color(color = "white", part = "header") |>
    flextable::autofit()
  if (!is.null(col_widths) && length(col_widths) == ncol(df)) {
    for (i in seq_along(col_widths)) ft <- flextable::width(ft, j = i, width = col_widths[i])
  }
  if (!is.null(align_right)) ft <- flextable::align(ft, j = align_right, align = "right", part = "all")
  ft
}
