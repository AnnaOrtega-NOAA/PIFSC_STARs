# ==============================================================================
# STAR Generic Trend & Abundance Pipeline (R/run_star_trends.R)
#
# Input:  A local CSV with columns: Year, Site, Count (use NA for unmonitored yrs)
# Output: data/Eligibility_Screen_3RI_1yrGap.csv
#         data/Pooled_Full_vs_3RI_Summary.csv
#         data/Trend_Abundance_All_Beaches.csv
#         figures/Fig_Pooled_Full_vs_3RI.(png|pdf)
#         figures/Fig_Site_Trends_Full_vs_3RI.(png|pdf)
# ==============================================================================

suppressPackageStartupMessages({
  library(cmdstanr)
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(scales)
})

# --- NOAA Deep Navy + Cool Slate Manuscript Theme ---
pal <- list(
  pt_obs   = "#003087",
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
      axis.text         = element_text(color = "black", size = base_size - 1),
      plot.title        = element_text(color = "black", size = base_size + 0.5, face = "bold", hjust = 0),
      strip.background  = element_blank(),
      strip.text        = element_text(color = "black", size = base_size, face = "bold", hjust = 0),
      legend.position   = "bottom",
      legend.title      = element_blank()
    )
}

beta_mom <- function(mean_val, sd_val) {
  if (is.na(sd_val) || sd_val <= 0) return(list(active = 0L, alpha = 1.0, beta = 1.0))
  v <- min(sd_val^2, 0.95 * mean_val * (1.0 - mean_val))
  common <- (mean_val * (1.0 - mean_val) / v) - 1.0
  list(active = 1L, alpha = mean_val * common, beta = (1.0 - mean_val) * common)
}

build_star_stan_data <- function(y_arr, lh, eta0_init = log(500.0)) {
  n_years <- dim(y_arr)[1]; n_months <- dim(y_arr)[2]; n_sites <- dim(y_arr)[3]
  scl_grid  <- seq(10.0, lh$linf_mean, by = 5.0)
  ref_fracs <- c(0.25, 0.50, 0.75, lh$theta_mat_mean, 0.99)
  b_theta <- beta_mom(lh$theta_mat_mean, lh$theta_mat_sd)
  b_d1    <- beta_mom(lh$phi_day1_mean, lh$phi_day1_sd)
  b_juv   <- beta_mom(lh$phi_juv_mean, lh$phi_juv_sd)
  b_ad    <- beta_mom(lh$phi_adult_mean, lh$phi_adult_sd)
  b_pf    <- beta_mom(lh$pf_mean, lh$pf_sd)
  b_em0   <- beta_mom(lh$em_0_mean, lh$em_0_sd)
  lift_m  <- (lh$em_1_mean - lh$em_0_mean) / (1.0 - lh$em_0_mean)
  b_lift  <- beta_mom(lift_m, lh$em_1_sd / (1.0 - lh$em_0_mean))
  list(
    n_years = n_years, n_months = n_months, n_sites = n_sites,
    y = y_arr, n_obs_total = as.integer(sum(y_arr > -900.0)),
    fix_period = 1L, eta0_mean = eta0_init, eta0_sd = 2.5,
    period_mean = 12.0, period_sd = 1.5, beta_sd = 1.0,
    sigma_X_scale = 0.25, sigma_y_scale = 0.50, sigma_proc_scale = 0.25, site_a_sd = 2.0,
    use_param_uncertainty = 1L,
    cf_mean = lh$cf_mean, cf_sd = lh$cf_sd, cs_mean = lh$cs_mean, cs_sd = lh$cs_sd,
    ri_mean = lh$ri_mean, ri_sd = lh$ri_sd, linf_mean = lh$linf_mean, linf_sd = lh$linf_sd,
    k_mean = lh$k_mean, k_sd = lh$k_sd, t0_mean = lh$t0_mean, t0_sd = lh$t0_sd,
    theta_mat_mean = lh$theta_mat_mean, theta_mat_active = b_theta$active,
    theta_mat_alpha = b_theta$alpha, theta_mat_beta = b_theta$beta,
    sig_mat_mean = lh$sig_mat_mean, sig_mat_sd = lh$sig_mat_sd, mat_p = 0.99,
    phi_day1_mean = lh$phi_day1_mean, phi_day1_active = b_d1$active,
    phi_day1_alpha = b_d1$alpha, phi_day1_beta = b_d1$beta,
    phi_day1_1_mean = lh$phi_day1_mean, phi_day1_1_active = b_d1$active,
    phi_day1_1_alpha = b_d1$alpha, phi_day1_1_beta = b_d1$beta,
    phi_juv_mean = lh$phi_juv_mean, phi_juv_active = b_juv$active,
    phi_juv_alpha = b_juv$alpha, phi_juv_beta = b_juv$beta,
    phi_adult_mean = lh$phi_adult_mean, phi_adult_active = b_ad$active,
    phi_adult_alpha = b_ad$alpha, phi_adult_beta = b_ad$beta,
    pf_mean = lh$pf_mean, pf_active = b_pf$active, pf_alpha = b_pf$alpha, pf_beta = b_pf$beta,
    em_0_mean = lh$em_0_mean, em_0_active = b_em0$active, em_0_alpha = b_em0$alpha, em_0_beta = b_em0$beta,
    lift_mean = lift_m, lift_active = b_lift$active, lift_alpha = b_lift$alpha, lift_beta = b_lift$beta,
    pathway_horizon = 50L, proj_horizon = 30L,
    n_scl_grid = length(scl_grid), scl_grid = scl_grid,
    n_ref_sizes = length(ref_fracs), ref_size_fracs = ref_fracs,
    adult_take_per_year = 0.0, stage_take_per_year = rep(0.0, length(ref_fracs)),
    stage_mort_prob = rep(1.0, length(ref_fracs)), benchmark_n0 = 500.0,
    take_density_dependent = 1L, carrying_capacity = 0.0, quasi_ext_threshold = 20.0
  )
}

run_star_trends <- function(
  csv_path,
  count_type   = c("nests", "females"),
  lh_priors    = list(
    cf_mean = 4.0, cf_sd = 0.8, cs_mean = 100.0, cs_sd = 12.0,
    ri_mean = 3.0, ri_sd = 0.5, linf_mean = 95.0, linf_sd = 5.0,
    k_mean = 0.12, k_sd = 0.02, t0_mean = -0.5, t0_sd = 0.1,
    theta_mat_mean = 0.90, theta_mat_sd = 0.02, sig_mat_mean = 4.5, sig_mat_sd = 0.75,
    phi_day1_mean = 0.30, phi_day1_sd = 0.04, phi_juv_mean = 0.82, phi_juv_sd = 0.03,
    phi_adult_mean = 0.88, phi_adult_sd = 0.015, pf_mean = 0.65, pf_sd = 0.05,
    em_0_mean = 0.60, em_0_sd = 0.05, em_1_mean = 0.75, em_1_sd = 0.05
  ),
  max_consec_gap = 1L,
  stan_path      = "../../stan/ane_common_currency.stan",
  data_dir       = "data",
  fig_dir        = "figures"
) {
  count_type <- match.arg(count_type)
  dir.create(data_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(fig_dir,  recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(data_dir, "checkpoints"), recursive = TRUE, showWarnings = FALSE)

  # If input counts are already nesting females, set cf_mean = 1 (no nest-to-female division)
  if (count_type == "females") { lh_priors$cf_mean <- 1.0; lh_priors$cf_sd <- 0.01 }

  raw <- read.csv(csv_path, stringsAsFactors = FALSE) |>
    transmute(Year = as.integer(Year), Site = trimws(as.character(Site)), Count = as.numeric(Count)) |>
    arrange(Site, Year)

  ri_yrs    <- ceiling(lh_priors$ri_mean)
  min_obs   <- 3L * ri_yrs
  max_yr    <- max(raw$Year, na.rm = TRUE)
  recent_st <- max_yr - min_obs + 1L

  # 1. Eligibility Screen
  elig <- raw |>
    group_by(Site) |>
    summarise(
      Span            = paste0(min(Year[!is.na(Count)]), "-", max(Year[!is.na(Count)])),
      Total_Obs_Years = sum(!is.na(Count)),
      Obs_Yrs_In_Span = sum(!is.na(Count) & Year >= recent_st),
      Missing_Yrs     = min_obs - Obs_Yrs_In_Span,
      Max_Consec_Gap  = {
        sub <- Count[Year >= recent_st]
        r <- rle(is.na(sub)); if (any(r$values)) max(r$lengths[r$values]) else 0L
      },
      Passes_Rule     = (Total_Obs_Years >= min_obs) & (Max_Consec_Gap <= max_consec_gap),
      .groups = "drop"
    )
  write.csv(elig, file.path(data_dir, "Eligibility_Screen_3RI_1yrGap.csv"), row.names = FALSE)

  mod <- cmdstanr::cmdstan_model(stan_path)

  fit_window <- function(df_sub, tag) {
    ckpt <- file.path(data_dir, "checkpoints", paste0(gsub("[^A-Za-z0-9_]", "_", tag), ".rds"))
    if (file.exists(ckpt)) return(readRDS(ckpt))
    yrs   <- seq(min(df_sub$Year), max(df_sub$Year))
    sites <- unique(df_sub$Site)
    y_arr <- array(-999.0, dim = c(length(yrs), 1L, length(sites)))
    for (k in seq_along(sites)) {
      d_k <- df_sub |> filter(Site == sites[k])
      idx <- match(d_k$Year, yrs)
      ok  <- !is.na(d_k$Count) & d_k$Count > 0
      y_arr[idx[ok], 1L, k] <- log(d_k$Count[ok])
    }
    eta0_guess <- mean(y_arr[y_arr > -900], na.rm = TRUE)
    sdata <- build_star_stan_data(y_arr, lh_priors, eta0_init = eta0_guess)
    fit <- mod$sample(data = sdata, chains = 4, parallel_chains = 4,
                      iter_warmup = 1000, iter_sampling = 2000,
                      adapt_delta = 0.95, max_treedepth = 12, refresh = 500)
    draws_r  <- as.numeric(fit$draws("r", format = "matrix"))
    draws_nt <- fit$draws("N_t", format = "matrix")
    traj <- tibble(
      Target = tag, Year = yrs,
      Nt_Med = apply(draws_nt, 2, median),
      Nt_Lo  = apply(draws_nt, 2, quantile, 0.025),
      Nt_Hi  = apply(draws_nt, 2, quantile, 0.975),
      Obs_Sum = sapply(yrs, function(y) sum(df_sub$Count[df_sub$Year == y], na.rm = TRUE) / lh_priors$cf_mean)
    )
    traj$Obs_Sum[sapply(yrs, function(y) all(is.na(df_sub$Count[df_sub$Year == y])))] <- NA_real_
    summ <- tibble(
      Target = tag, Span = paste0(min(yrs), "-", max(yrs)),
      r_Med = median(draws_r), r_Lo = quantile(draws_r, 0.025), r_Hi = quantile(draws_r, 0.975),
      Nt_Med = tail(traj$Nt_Med, 1), Nt_Lo = tail(traj$Nt_Lo, 1), Nt_Hi = tail(traj$Nt_Hi, 1),
      Max_Rhat = max(fit$summary()$rhat, na.rm = TRUE)
    )
    res <- list(traj = traj, summ = summ)
    saveRDS(res, ckpt)
    res
  }

  # 2. Fit Pooled (Full & 3-RI) and Site-Level Models
  elig_sites <- elig$Site[elig$Passes_Rule]
  df_elig <- raw |> filter(Site %in% elig_sites)
  pooled_full <- fit_window(df_elig, "Pooled_Full")
  pooled_3ri  <- fit_window(df_elig |> filter(Year >= recent_st), "Pooled_3RI")
  write.csv(bind_rows(pooled_full$summ, pooled_3ri$summ),
            file.path(data_dir, "Pooled_Full_vs_3RI_Summary.csv"), row.names = FALSE)

  site_fits <- lapply(elig_sites, function(s) fit_window(raw |> filter(Site == s), s))
  write.csv(bind_rows(lapply(site_fits, `[[`, "summ")),
            file.path(data_dir, "Trend_Abundance_All_Beaches.csv"), row.names = FALSE)

  # 3. Auto-Generate Publication Trend Plots
  plot_df <- bind_rows(
    pooled_full$traj |> mutate(Window = paste0("Full Series (", pooled_full$summ$Span, ")")),
    pooled_3ri$traj  |> mutate(Window = paste0("Recent 3-RI (", pooled_3ri$summ$Span, ")"))
  )
  p_pooled <- ggplot(plot_df, aes(x = Year)) +
    geom_ribbon(aes(ymin = Nt_Lo, ymax = Nt_Hi), fill = pal$ci_fill, alpha = pal$ci_alpha) +
    geom_line(aes(y = Nt_Med), color = pal$line_med, linewidth = 0.85) +
    geom_point(aes(y = Obs_Sum), color = pal$pt_obs, size = 1.8, na.rm = TRUE) +
    facet_wrap(~Window, scales = "free_x") +
    scale_y_continuous(labels = comma) +
    labs(x = "Nesting Season", y = "Adult Reproductive Females (N_t)") +
    theme_manuscript()
  ggsave(file.path(fig_dir, "Fig_Pooled_Full_vs_3RI.png"), p_pooled, width = 7.5, height = 3.8, dpi = 300, bg = "white")
  ggsave(file.path(fig_dir, "Fig_Pooled_Full_vs_3RI.pdf"), p_pooled, width = 7.5, height = 3.8, bg = "white")

  site_df <- bind_rows(lapply(site_fits, `[[`, "traj"))
  p_sites <- ggplot(site_df, aes(x = Year)) +
    geom_ribbon(aes(ymin = Nt_Lo, ymax = Nt_Hi), fill = pal$ci_fill, alpha = pal$ci_alpha) +
    geom_line(aes(y = Nt_Med), color = pal$line_med, linewidth = 0.8) +
    geom_point(aes(y = Obs_Sum), color = pal$pt_obs, size = 1.5, na.rm = TRUE) +
    facet_wrap(~Target, scales = "free_y") +
    scale_y_continuous(labels = comma) +
    labs(x = "Nesting Season", y = "Adult Reproductive Females (N_t)") +
    theme_manuscript()
  ggsave(file.path(fig_dir, "Fig_Site_Trends_Full_vs_3RI.png"), p_sites, width = 7.5, height = 5.0, dpi = 300, bg = "white")
  ggsave(file.path(fig_dir, "Fig_Site_Trends_Full_vs_3RI.pdf"), p_sites, width = 7.5, height = 5.0, bg = "white")

  message("Done! Summary CSVs saved to ", data_dir, " and figures saved to ", fig_dir)
}
