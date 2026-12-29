# ==============================================================================
# R/load_dc_results.R
# Cache loader, inline formatting helpers, reproducible figure generator,
# and PIFSC flextable formatter for West Pacific Leatherback (Dc).
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(knitr)
  library(ggplot2)
  library(patchwork)
  library(scales)
})

load_dc_cache <- function(data_dir = "data") {
  rds_path <- file.path(data_dir, "Stan_Pooled_Cache.rds")
  if (!file.exists(rds_path)) {
    stop("Missing Stan cache: ", rds_path,
         ". Copy Stan_Pooled_Cache.rds from DPS_TechMemo_Stan_Final_Pooled/ into data/.")
  }
  cache <- readRDS(rds_path)

  pooled_csv <- file.path(data_dir, "Pooled_Full_vs_3RI_Summary.csv")
  site_csv   <- file.path(data_dir, "Site_Abundance_SI_CF74.csv")

  list(
    site_res   = cache$site_res,
    pooled_res = cache$pooled_res,
    pooled_tab = if (file.exists(pooled_csv)) read.csv(pooled_csv, stringsAsFactors = FALSE) else NULL,
    site_tab   = if (file.exists(site_csv))   read.csv(site_csv,   stringsAsFactors = FALSE) else NULL
  )
}

# PIFSC Publication Table Formatter (flextable with kable fallback) -------------

fmt_pifsc_table <- function(df, col_widths = NULL, align_right = NULL, font_size = 9.0, digits = NULL) {
  # Normalize dashes in Span to a clean en-dash (never mid-digit break)
  if ("Span" %in% names(df)) {
    df$Span <- gsub("-", "\u2013", as.character(df$Span))
  }

  # Respect requested font_size (default 9.0 pt for readability)
  effective_size <- font_size

  if (!requireNamespace("flextable", quietly = TRUE) || !requireNamespace("officer", quietly = TRUE)) {
    if (is.null(digits)) {
      return(knitr::kable(df))
    }
    return(knitr::kable(df, digits = digits))
  }

  ft <- flextable::flextable(df)
  ft <- flextable::font(ft, fontname = "Calibri", part = "all")
  ft <- flextable::fontsize(ft, size = effective_size, part = "body")
  ft <- flextable::fontsize(ft, size = effective_size, part = "header")
  ft <- flextable::bold(ft, part = "header")
  ft <- flextable::italic(ft, italic = FALSE, part = "all")
  ft <- flextable::bg(ft, bg = "transparent", part = "all")
  ft <- flextable::color(ft, color = "#111827", part = "all")

  # Balanced cell padding
  ft <- flextable::padding(ft, padding.top = 3, padding.bottom = 3,
                           padding.left = 2.5, padding.right = 2.5, part = "all")

  # Clean booktabs-style borders (no cell shading)
  b_thick  <- officer::fp_border(color = "#1F2937", width = 1.25)
  b_header <- officer::fp_border(color = "#374151", width = 0.75)
  b_row    <- officer::fp_border(color = "#E5E7EB", width = 0.4)

  ft <- flextable::border_remove(ft)
  ft <- flextable::hline_top(ft, border = b_thick, part = "header")
  ft <- flextable::hline_bottom(ft, border = b_header, part = "header")
  ft <- flextable::hline(ft, border = b_row, part = "body")
  ft <- flextable::hline_bottom(ft, border = b_thick, part = "body")

  # Alignment: left for text, right for numeric columns
  ft <- flextable::align(ft, align = "left", part = "all")
  if (!is.null(align_right) && length(align_right) > 0) {
    ft <- flextable::align(ft, j = align_right, align = "right", part = "all")
  }
  ft <- flextable::valign(ft, valign = "bottom", part = "header")
  ft <- flextable::valign(ft, valign = "top", part = "body")

  # Use explicit col_widths (scaled to full 6.5 in printable width), or autofit + scale
  target_width <- 6.5
  if (!is.null(col_widths) && length(col_widths) == ncol(df)) {
    w_use <- col_widths * (target_width / sum(col_widths))
    for (j in seq_along(w_use)) {
      ft <- flextable::width(ft, j = j, width = unname(w_use[j]))
    }
  } else {
    ft <- flextable::autofit(ft, part = "all")
    w <- flextable::dim(ft)$widths
    if (length(w) > 0 && sum(w) > 0) {
      w_scaled <- w * (target_width / sum(w))
      for (j in seq_along(w_scaled)) {
        ft <- flextable::width(ft, j = j, width = unname(w_scaled[j]))
      }
    }
  }

  ft <- flextable::set_table_properties(ft, layout = "fixed")
  ft <- flextable::paginate(ft, init = TRUE, hdr_ftr = TRUE)
  ft
}

# Reproducible Figure Generator ------------------------------------------------

ensure_dc_figures <- function(dc, fig_dir = "figures") {
  dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

  pal <- list(
    pt_obs   = "#003087",
    pt_excl  = "#8B95A5",
    line_med = "#1F2937",
    ci_fill  = "#64748B",
    ci_alpha = 0.22
  )

  theme_manuscript <- function(base_size = 10) {
    theme_classic(base_size = base_size) +
      theme(
        text              = element_text(color = "black"),
        axis.line         = element_line(color = "black", linewidth = 0.55),
        axis.ticks        = element_line(color = "black", linewidth = 0.45),
        axis.ticks.length = unit(3, "pt"),
        axis.text         = element_text(color = "black", size = base_size - 1),
        axis.title        = element_text(color = "black", size = base_size, face = "plain"),
        plot.title        = element_text(color = "black", size = base_size + 0.5, face = "bold",
                                         hjust = 0, margin = margin(b = 6)),
        strip.background  = element_blank(),
        strip.text        = element_text(color = "black", size = base_size, face = "bold",
                                         hjust = 0, margin = margin(b = 4)),
        panel.spacing     = unit(1.2, "lines"),
        plot.margin       = margin(8, 12, 8, 8),
        legend.position   = "bottom",
        legend.title      = element_blank(),
        legend.text       = element_text(size = base_size - 1, color = "black"),
        legend.key.width  = unit(1.4, "cm")
      )
  }

  make_single_panel <- function(res, panel_title = NULL, show_nt = TRUE, y_lab = "Annual Nests") {
    df <- res$traj
    st <- res$stats
    df_obs <- df %>% filter(is.finite(Obs) & Obs > 0)

    ann_txt <- sprintf("%s\nTrend: %+.2f%%/yr (%+.2f to %+.2f%%)",
                       st$span, st$pct_med, st$pct_lci, st$pct_uci)
    if (show_nt) {
      ann_txt <- paste0(ann_txt, sprintf("\nN[t]: %.0f females (95%% CI: %.0f\u2013%.0f)",
                                         st$nt_med, st$nt_lci, st$nt_uci))
    }

    p <- ggplot() +
      geom_ribbon(data = df, aes(x = Year, ymin = LCI, ymax = UCI),
                  fill = pal$ci_fill, alpha = pal$ci_alpha) +
      geom_line(data = df, aes(x = Year, y = Med),
                color = pal$line_med, linewidth = 0.85) +
      geom_point(data = df_obs, aes(x = Year, y = Obs),
                 color = pal$pt_obs, size = 1.9) +
      annotate("text", x = Inf, y = Inf, label = ann_txt,
               hjust = 1.03, vjust = 1.15, size = 2.9, color = "black", lineheight = 1.15) +
      scale_y_continuous(labels = label_comma(), expand = expansion(mult = c(0.04, 0.28))) +
      scale_x_continuous(breaks = pretty_breaks(n = 5)) +
      labs(title = panel_title, x = "Nesting Season", y = y_lab) +
      theme_manuscript()

    if (!is.null(res$raw_2021) && is.finite(res$raw_2021) && res$raw_2021 > 0 && 2021 %in% df$Year) {
      p <- p + geom_point(data = data.frame(Year = 2021, Obs = res$raw_2021),
                          aes(x = Year, y = Obs), shape = 2, size = 2.2,
                          color = pal$pt_excl, stroke = 0.9)
    }
    p
  }

  fig3_path <- file.path(fig_dir, "Fig3_LB_AllBeaches_Full_vs_3RI.png")
  if (!file.exists(fig3_path)) {
    p_lb_full <- make_single_panel(dc$pooled_res$LB_All8_Full, "(A) All Index Beaches \u2014 Full Series", show_nt = TRUE)
    p_lb_3ri  <- make_single_panel(dc$pooled_res$LB_All8_3RI,  "(B) All Index Beaches \u2014 Recent 3 RI", show_nt = TRUE, y_lab = NULL)
    ggsave(fig3_path, plot = p_lb_full | p_lb_3ri, width = 10.5, height = 4.4, dpi = 300, bg = "white")
  }

  fig_seas_path <- file.path(fig_dir, "Fig_LB_Seasonal_Pooled_Full_vs_3RI.png")
  if (!file.exists(fig_seas_path)) {
    p_m_full <- make_single_panel(dc$pooled_res$LB_Mid_Full, "(A) Pooled Mid-Year (Apr\u2013Sep) \u2014 Full", show_nt = TRUE)
    p_e_full <- make_single_panel(dc$pooled_res$LB_End_Full, "(B) Pooled End-Year (Oct\u2013Mar) \u2014 Full", show_nt = TRUE, y_lab = NULL)
    p_m_3ri  <- make_single_panel(dc$pooled_res$LB_Mid_3RI,  "(C) Pooled Mid-Year (Apr\u2013Sep) \u2014 Recent 3 RI", show_nt = TRUE)
    p_e_3ri  <- make_single_panel(dc$pooled_res$LB_End_3RI,  "(D) Pooled End-Year (Oct\u2013Mar) \u2014 Recent 3 RI", show_nt = TRUE, y_lab = NULL)
    ggsave(fig_seas_path, plot = (p_m_full | p_e_full) / (p_m_3ri | p_e_3ri),
           width = 10.5, height = 7.4, dpi = 300, bg = "white")
  }
}

# Inline formatting helpers ----------------------------------------------------

fmt_num <- function(x, digits = 0) {
  formatC(round(x, digits), format = "f", digits = digits, big.mark = ",")
}

fmt_trend <- function(res, include_ci = TRUE) {
  st <- res$stats
  med <- sprintf("%+.2f%%/yr", st$pct_med)
  if (!include_ci) return(med)
  sprintf("%s (95%% CI: %+.2f%% to %+.2f%%)", med, st$pct_lci, st$pct_uci)
}

fmt_nt <- function(res, digits = 0, include_ci = TRUE) {
  st <- res$stats
  med <- fmt_num(st$nt_med, digits = digits)
  if (!include_ci) return(med)
  sprintf("%s females (95%% CI: %s\u2013%s)",
          med, fmt_num(st$nt_lci, digits = digits), fmt_num(st$nt_uci, digits = digits))
}

fmt_final_nests <- function(res, digits = 0) {
  fmt_num(res$stats$final_nests_med, digits = digits)
}

fmt_final_nesters <- function(res, digits = 0) {
  fmt_num(res$stats$final_nesters_med, digits = digits)
}

fmt_rhat <- function(res) {
  sprintf("%.4f", res$stats$max_rhat)
}

get_site_share <- function(dc, target_names) {
  if (is.null(dc$site_tab)) stop("Site_Abundance_SI_CF74.csv not loaded.")
  sum(dc$site_tab$Abundance_Share_Pct[dc$site_tab$Target %in% target_names], na.rm = TRUE)
}
