# PIFSC Sea Turtle Assessment Reports (STARs)

Code-only template repository for **Bayesian state-space trend modeling** and **multi-format NOAA/PIFSC Quarto Technical Memoranda** (`docx`, `html`, `pdf`) for Endangered Species Act (ESA) Distinct Population Segment (DPS) assessments.

> **Data & File Policy:** This repository contains **code, Stan models, and Quarto templates only**. Nesting CSVs, `.rds` model caches, `.png` figures/maps, and rendered `.docx`/`.pdf` reports are **never** committed to GitHub (enforced by `.gitignore`). Keep all data and generated outputs local.

---

## Repository Layout
- `templates/star_blank/` — **Start here for a new DPS.** Blanked-out, multi-format (`docx`, `html`, `pdf`) starter template with section outlines, `_variables.yml` parameterization, `acronyms.csv`, and Section 508 `#| fig-alt:` placeholders.
- `quarto_cc/` — Completed reference template for an **annual** nesting series (North Pacific Loggerhead DPS).
- `quarto_dc/` — Completed reference template for a **seasonal (Mid/End-year)** and subregional pooled series (West Pacific Leatherback DPS).
- `stan/ane_common_currency.stan` — Unified Bayesian state-space Stan model (Ortega et al. 2026) for adult female abundance ($N_t$) and trend.
- `DPS_batchprocess_20261228.R` — Main R driver for data screening, CmdStanR fitting with `.rds` checkpointing, summary CSV export, and figure generation.

---

## 1. One-Time Setup (Windows / NOAA Machines)
1. **Clone to a local `C:\` folder** (e.g., `C:\Users\<name>\Documents\GitHub\PIFSC_STARs`):
   - *Important:* Do **not** clone or render inside Google Drive (`My Drive`). Google Drive locks `_book/` and `.git/` files on Windows and causes `Access is denied` errors.
2. **Install R (>= 4.3) and RStudio** (recent RStudio includes **Quarto**).
3. **Install CmdStanR + CmdStan** (requires RTools on Windows):
   ```r
   install.packages('cmdstanr', repos = c('https://stan-dev.r-universe.dev', getOption('repos')))
   cmdstanr::install_cmdstan()
   ```
4. **Install required R packages**:
   ```r
   install.packages(c('dplyr', 'tidyr', 'ggplot2', 'patchwork', 'scales', 'flextable', 'officer', 'knitr', 'yaml'))
   ```

---

## 2. Starting a New DPS Assessment (e.g., Honu / Green Turtle)

### Step A: Copy the Blank STAR Template
1. Copy `templates/star_blank/` to a new folder (e.g., `quarto_cm_cwp/` or `assessments/cwp_green/`).
   - Keep all paths relative (`data/`, `figures/`, `R/`) so anyone on the team can render.
2. Open **`_variables.yml`** and update the metadata **once** at the top:
   - `species_common`, `species_latin`, `dps_name`, `dps_abbrev`, `esa_status`
   - `assessment_year`, `release_version` (e.g., `v1.0.0-draft`), `authors_citation`, `tech_memo_num`
   - These variables automatically populate the book title, Suggested Citation, and chapter text.
3. Update **`acronyms.csv`** (rendered automatically as a table in `index.qmd`) and **`references.bib`**.

### Step B: Run the Trend & Abundance Model (Local Data Only)
1. Prepare your local nesting CSV (do not commit to Git) with columns for `Year`, `Beach`/site, and `Nests` (use `NA` for unmonitored years).
2. Copy `DPS_batchprocess_20261228.R` (e.g., `DPS_batchprocess_CWP_Cm.R`), point it to your local CSV, and update `get_stan_lh_params()` with species-specific priors:
   - **Remigration interval (`ri`)** — also defines the recent `3RI` trend window.
   - **Clutch frequency (`cf`)** — converts nests to annual nesting females ($N_t$); site-specific `cf` overrides are supported.
   - **Eligibility & gap rules** — set minimum series length and max consecutive missing years.
3. Run `source('DPS_batchprocess_CWP_Cm.R')`. Models save `.rds` checkpoints so interrupted runs resume automatically.
4. Place your locally generated summary CSVs in `<your_quarto_folder>/data/` and figures in `<your_quarto_folder>/figures/`.

### Step C: Write & Customize Sections
- Edit `ExecutiveSummary.qmd`, `MainBodyText.qmd`, and `Appendix.qmd` following the built-in outline comments.
- Look for `<!-- OPTIONAL (add/remove by DPS): ... -->` notes to drop or add DPS-specific subsections (e.g., remove dual-season Mid/End-year pooling if your species nests in a single annual season).
- **Maps & Figures (No Static PNGs in Git):** Put map-generation code in `R/make_maps_template.R` (or similar) so maps are generated dynamically into `figures/` at render time.
- **Section 508 Accessibility:** Include `#| fig-alt:` descriptions on every figure chunk and clear captions on every `flextable` table.

### Step D: Render to Word, HTML, or PDF
Set your RStudio working directory to your new assessment folder and render any format:
```r
quarto::quarto_render()                      # renders all formats (docx, html, pdf)
quarto::quarto_render(output_format = 'docx') # PIFSC Word Tech Memo only
quarto::quarto_render(output_format = 'html') # standalone HTML only
quarto::quarto_render(output_format = 'pdf')  # PDF only
```
Outputs are written to `_book/` (gitignored).

---

## 3. Collaboration & Release Versioning
- **Branches & PRs:** Work on a branch for a new DPS or revision and open a Pull Request to `main` when ready for review.
- **Releases:** When a DPS assessment is finalized, update `release_version` in `_variables.yml` and create a **GitHub Release / Tag** (e.g., `cwp-cm-2027.1`) so the exact code and template state for that assessment is permanently archived.
