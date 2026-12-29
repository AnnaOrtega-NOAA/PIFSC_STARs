# PIFSC Sea Turtle DPS Status & Trend Assessments

Code-only template for **Stan state-space trend modeling** and **NOAA/PIFSC Quarto Technical Memoranda** for ESA Distinct Population Segment (DPS) assessments.

> **Note:** This repository contains **code and templates only**—no nesting data, summary tables, figures, or rendered reports are included.

Currently includes Quarto templates for:
- **West Pacific Leatherback (*Dermochelys coriacea*)** — `quarto_dc/`
- **North Pacific Loggerhead (*Caretta caretta*)** — `quarto_cc/`

## One-Time Setup
1. **R** (>= 4.3) and **RStudio** (includes **Quarto**)
2. **CmdStanR + CmdStan**:
   ```r
   install.packages('cmdstanr', repos = c('https://stan-dev.r-universe.dev', getOption('repos')))
   cmdstanr::install_cmdstan()
   ```
3. **R packages**:
   ```r
   install.packages(c('dplyr', 'tidyr', 'ggplot2', 'patchwork', 'scales', 'flextable', 'officer', 'knitr'))
   ```

## Adapting for Another Species (e.g., CWP Green Turtles)
1. **Prepare your local nesting CSV** (keep locally; do not commit):
   - Columns: `Year` (nesting season), `Beach` (site/subregion), and `Nests` (`NA` for unmonitored years).
2. **Update & run the Stan batch script**:
   - Copy `DPS_batchprocess_20261228.R` (e.g., `DPS_batchprocess_CWP_Cm.R`).
   - Point to your local CSV and update species parameters: remigration interval (`RI`), clutch frequency (`CF`), and gap/eligibility rules.
   - Run `source('DPS_batchprocess_CWP_Cm.R')` to generate summary CSVs in `data/` and plots in `figures/`.
3. **Customize a Quarto folder**:
   - Copy `quarto_cc/` (annual series) or `quarto_dc/` (seasonal Mid/End pooling).
   - Update `_quarto.yml` (title, authors, date), `index.qmd`, `references.bib`, and the `.qmd` chapters.
4. **Render to Word (`.docx`)**:
   - Set your working directory to the new Quarto folder and run `quarto::quarto_render()`.
