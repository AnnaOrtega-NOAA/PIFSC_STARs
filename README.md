# PIFSC Sea Turtle DPS Status & Trend Assessments

Code-only template for **Stan state-space trend modeling** and **NOAA/PIFSC Quarto Technical Memoranda** for Endangered Species Act (ESA) Distinct Population Segment (DPS) assessments.

> **Data Policy:** This repository contains **code, Stan models, and Quarto templates only**. No nesting data, summary CSVs, figures, or rendered Word reports are tracked (enforced via `.gitignore`). Keep all data files local.

---

## Repository Structure
- `stan/ane_common_currency.stan` — Unified Bayesian state-space Stan model (supports single-site and multi-site pooled series).
- `DPS_batchprocess_20261228.R` — Main R driver: screens data, runs CmdStanR models with `.rds` checkpointing, exports summary CSVs, and generates publication figures.
- `quarto_cc/` — Quarto book template for **annual** nesting series (North Pacific Loggerhead).
- `quarto_dc/` — Quarto book template for **seasonal (Mid/End-year)** and subregional pooled series (West Pacific Leatherback).

---

## One-Time Setup (Windows / NOAA Machines)
1. **Clone to a local `C:\` folder** (e.g., `C:\Users\<name>\Documents\GitHub\PIFSC_SeaTurtle_DPS_Assessments`).
   - *Important:* Do **not** clone or render inside Google Drive (`My Drive`); Google Drive locks `_book/` and `.git/` files and causes `Access is denied` errors.
2. **Install R (>= 4.3) and RStudio** (recent RStudio includes **Quarto**).
3. **Install CmdStanR + CmdStan** (requires RTools on Windows):
   ```r
   install.packages('cmdstanr', repos = c('https://stan-dev.r-universe.dev', getOption('repos')))
   cmdstanr::install_cmdstan()
   ```
4. **Install required R packages**:
   ```r
   install.packages(c('dplyr', 'tidyr', 'ggplot2', 'patchwork', 'scales', 'flextable', 'officer', 'knitr'))
   ```

---

## Adapting for Another Species (e.g., Green Turtle DPSs)

### 1. Prepare Local Nesting Data (Do Not Commit)
Format your index-beach time series as a local CSV with columns for:
- `Year` — nesting season
- `Beach` (or site/subregion) — nesting beach identifier
- `Nests` — annual nest count (or seasonal counts if modeling Mid/End-year separately; use `NA` for unmonitored years)

### 2. Configure Species Parameters & Run Stan
1. Copy `DPS_batchprocess_20261228.R` (e.g., `DPS_batchprocess_CWP_Cm.R`).
2. Point the input CSV path to your local nesting file.
3. Update `get_stan_lh_params()` for your species/DPS:
   - **Remigration interval (`ri`)** — also defines the recent `3RI` trend window.
   - **Clutch frequency (`cf`)** — converts nests to annual nesting females ($N_t$); site-specific `cf` overrides are supported.
   - **Demographic priors** (`cs`, `phi_juv`, `phi_adult`, `linf`, `k`, `theta_mat`) if computing ANE.
4. Set your **eligibility & gap-tolerance rules** (e.g., minimum series length and max consecutive missing years).
5. Run `source('DPS_batchprocess_CWP_Cm.R')`.
   - Each model saves a checkpoint in `DPS_TechMemo_Stan_Final_Pooled/checkpoints/`, so interrupted runs resume without refitting completed models.
   - Outputs summary CSVs (`Pooled_Full_vs_3RI_Summary.csv`, `Trend_Abundance_All_Beaches.csv`, etc.) and 300-dpi PNG/PDF figures.

### 3. Customize a Quarto Tech Memo Folder
1. Duplicate `quarto_cc/` (for annual series) or `quarto_dc/` (for seasonal/subregional series), e.g., `quarto_cm_cwp/`.
2. Copy your locally generated summary CSVs into `<quarto_folder>/data/` and figures into `<quarto_folder>/figures/`.
3. Update:
   - `_quarto.yml` — report title, author list, and date
   - `index.qmd` — Preface and Suggested Citation
   - `R/load_*_results.R` — filter or point to your new species/CSV filenames
   - `ExecutiveSummary.qmd`, `MainBodyText.qmd`, `Appendix.qmd` — update species narrative (tables and inline numbers update automatically from the CSVs)
   - `references.bib` — add species-specific BibTeX citations

### 4. Render to a PIFSC-Formatted Word Document (`.docx`)
In RStudio, set your working directory to the new Quarto folder and run:
```r
quarto::quarto_render()
```
Your formatted NOAA Technical Memorandum `.docx` will be created in `_book/` using `OFFICIAL_PIFSC_Tech_Memo_Template_Apr_2025.docx`.
