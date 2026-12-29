


# ------------------------------------------------------------------------------
# 7. LOGGERHEAD 4-PANEL SITE TRAJECTORIES (Fig3_LH_Yakushima_Trajectories)
# ------------------------------------------------------------------------------
lh_cache_rds <- "_archive/old_outputs/DPS_TechMemo_Stan_v8_Output/01_Summary_Tables/Stan_Trajectories_Cache.rds"
if (file.exists(lh_cache_rds)) {
  v8_cache <- readRDS(lh_cache_rds)
  fig3_lh <- (make_single_panel(v8_cache$lh$STAJ_Combined, "(A) Yakushima Combined (STAJ)", show_nt = TRUE) |
              make_single_panel(v8_cache$lh$Inakahama,     "(B) Inakahama",                 show_nt = TRUE, y_lab = NULL)) /
             (make_single_panel(v8_cache$lh$Maehama,       "(C) Maehama",                   show_nt = TRUE) |
              make_single_panel(v8_cache$lh$Yotsusehama,   "(D) Yotsusehama",               show_nt = TRUE, y_lab = NULL))
  save_pub_fig(fig3_lh, file.path(fig_dir_lh, "Fig3_LH_Yakushima_Trajectories"), width = 10.5, height = 7.6)
  file.copy(file.path(fig_dir_lh, "Fig3_LH_Yakushima_Trajectories.png"),
            "figures/Fig3_LH_Yakushima_Trajectories.png", overwrite = TRUE)
}

