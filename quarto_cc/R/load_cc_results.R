
suppressPackageStartupMessages({
  library(dplyr)
  library(knitr)
})

load_cc_results <- function(data_dir = "../data") {
  read_cc <- function(fname) {
    p <- file.path(data_dir, fname)
    if (file.exists(p)) read.csv(p, stringsAsFactors = FALSE) %>% filter(Species == "Loggerhead") else NULL
  }
  list(
    pooled_tab = read_cc("Pooled_Full_vs_3RI_Summary.csv"),
    site_tab   = read_cc("Trend_Abundance_All_Beaches.csv"),
    elig_tab   = read_cc("Eligibility_Screen_3RI_1yrGap.csv"),
    jags_tab   = read_cc("Comparison_JAGS_vs_Stan.csv"),
    marss_spat = read_cc("MARSS_Spatial_Pooling_Checks.csv")
  )
}

fmt_pifsc_table <- function(df, col_widths = NULL, align_right = NULL, font_size = 9.0, digits = NULL) {
  if ("Span" %in% names(df)) df$Span <- gsub("-", "–", as.character(df$Span))
  if (!requireNamespace("flextable", quietly = TRUE) || !requireNamespace("officer", quietly = TRUE)) {
    return(if (is.null(digits)) knitr::kable(df) else knitr::kable(df, digits = digits))
  }
  ft <- flextable::flextable(df)
  ft <- flextable::font(ft, fontname = "Calibri", part = "all")
  ft <- flextable::fontsize(ft, size = font_size, part = "all")
  ft <- flextable::bold(ft, part = "header")
  ft <- flextable::italic(ft, italic = FALSE, part = "all")
  ft <- flextable::bg(ft, bg = "transparent", part = "all")
  ft <- flextable::color(ft, color = "#111827", part = "all")
  ft <- flextable::padding(ft, padding.top = 3, padding.bottom = 3, padding.left = 2.5, padding.right = 2.5, part = "all")
  b_thick  <- officer::fp_border(color = "#1F2937", width = 1.25)
  b_header <- officer::fp_border(color = "#374151", width = 0.75)
  b_row    <- officer::fp_border(color = "#E5E7EB", width = 0.4)
  ft <- flextable::border_remove(ft)
  ft <- flextable::hline_top(ft, border = b_thick, part = "header")
  ft <- flextable::hline_bottom(ft, border = b_header, part = "header")
  ft <- flextable::hline(ft, border = b_row, part = "body")
  ft <- flextable::hline_bottom(ft, border = b_thick, part = "body")
  ft <- flextable::align(ft, align = "left", part = "all")
  if (!is.null(align_right) && length(align_right) > 0) ft <- flextable::align(ft, j = align_right, align = "right", part = "all")
  ft <- flextable::valign(ft, valign = "bottom", part = "header")
  ft <- flextable::valign(ft, valign = "top", part = "body")
  target_width <- 6.5
  if (!is.null(col_widths) && length(col_widths) == ncol(df)) {
    w_use <- col_widths * (target_width / sum(col_widths))
    for (j in seq_along(w_use)) ft <- flextable::width(ft, j = j, width = unname(w_use[j]))
  }
  ft <- flextable::set_table_properties(ft, layout = "fixed")
  flextable::paginate(ft, init = TRUE, hdr_ftr = TRUE)
}

fmt_num <- function(x, digits = 0) formatC(round(x, digits), format = "f", digits = digits, big.mark = ",")
fmt_trend_row <- function(row, include_ci = TRUE) {
  med <- sprintf("%+.2f%%/yr", row$Pct_Annual_Med)
  if (!include_ci) return(med)
  sprintf("%s (95%% CI: %+.2f%% to %+.2f%%)", med, row$Pct_Annual_LCI, row$Pct_Annual_UCI)
}
fmt_nt_row <- function(row, digits = 1, include_ci = TRUE) {
  med <- fmt_num(row$Nt_Med, digits = digits)
  if (!include_ci) return(med)
  sprintf("%s females (95%% CI: %s–%s)", med, fmt_num(row$Nt_LCI, digits = digits), fmt_num(row$Nt_UCI, digits = digits))
}

