<div align="center">

# 🐢 PIFSC Sea Turtle Assessment Reports (STARs)

**Reproducible Bayesian state-space trend modeling & multi-format NOAA/PIFSC Quarto Technical Memoranda**

![NOAA PIFSC]([suspicious link removed])
![Quarto]([suspicious link removed])
![Stan]([suspicious link removed])
![Code Only]([suspicious link removed])

</div>

---

> [!IMPORTANT]
> **Data & Privacy Policy:** This repository contains **code, Stan models, and Quarto templates only**. Nesting CSVs, `.rds` model caches, `.png` figures/maps, and rendered `.docx`/`.pdf` reports are **never** committed to GitHub (enforced via `.gitignore`). Keep all data and generated outputs local.

---

## ✨ What Is STAR?

**STAR (Sea Turtle Assessment Report)** is a standardized, species-agnostic framework for Endangered Species Act (ESA) Distinct Population Segment (DPS) status and trend assessments. Built for **Word (`.docx`), HTML, and PDF** from a single Quarto source, it pairs:

- **Single-source metadata (`_variables.yml`)** — update species, DPS, year, authors, and release version once at the top; every chapter, caption, and citation updates automatically.
- **Bayesian state-space modeling (`stan/`)** — unified Stan model (Ortega et al. 2026) estimating adult female abundance (\(N_t\)) and long-term vs. recent 3-RI trends.
- **Dynamic tables, citations & acronyms** — `flextable` summaries pulled directly from model CSVs, automated `references.bib` bibliography, and an auto-rendered `acronyms.csv` table.
- **Section 508 accessibility** — native Quarto `#| fig-alt:` hooks and structured headings/tables across all output formats.

---

## 📂 Repository Structure

```text
PIFSC_STARs/
├── templates/
│   └── star_blank/                 # ⭐ START HERE for any new DPS (blank outline + multi-format)
│       ├── _variables.yml          #    Single-source species, DPS, year, authors & release tag
│       ├── _quarto.yml             #    Multi-format config (docx, html, pdf)
│       ├── acronyms.csv            #    Auto-rendered Abbreviations & Acronyms table
│       ├── index.qmd               #    Preface, Suggested Citation, Seal & Acronyms
│       ├── ExecutiveSummary.qmd    #    Structured Executive Summary outline
│       ├── MainBodyText.qmd        #    Sections 1–5 with DPS add/remove guidance
│       ├── LiteratureCited.qmd     #    Auto-generated from references.bib
│       ├── Appendix.qmd            #    Statistical methods & diagnostics outline
│       └── R/                      #    Relative-path helpers, flextable styling & map template
├── quarto_cc/                      # Reference: North Pacific Loggerhead (annual nesting series)
├── quarto_dc/                      # Reference: West Pacific Leatherback (Mid/End-year seasonal)
├── stan/
│   └── ane_common_currency.stan    # Unified Bayesian state-space Stan model
└── DPS_batchprocess_20261228.R     # Main R driver (screening, Stan fitting, checkpoints, plots)
```

---

## 🧭 Choosing Your Starting Template

| Template | Best For | Key Features |
|---|---|---|
| **`templates/star_blank/`** | **Any new DPS** (e.g., Honu / CWP Green) | Clean headers & outlines, `_variables.yml`, `acronyms.csv`, `docx`/`html`/`pdf`, 508 alt-text |
| `quarto_cc/` | Single annual nesting season | Reference example for **North Pacific Loggerhead** (*Caretta caretta*) |
| `quarto_dc/` | Dual-season (Mid/End-year) & subregions | Reference example for **West Pacific Leatherback** (*Dermochelys coriacea*) |

---

## 🛠️ One-Time Setup (Windows / NOAA Machines)

> [!TIP]
> **Do not clone or render inside Google Drive (`My Drive`).** Google Drive locks `_book/` and `.git/` files on Windows and causes `Access is denied` errors. Always clone to a local `C:\` folder (e.g., `C:\Users\<name>\Documents\GitHub\PIFSC_STARs`).

<details>
<summary><strong>Click to expand installation steps (R, RStudio, CmdStan, and packages)</strong></summary>

1. **Install R (>= 4.3) and RStudio** (recent versions include **Quarto**).
2. **Install CmdStanR + CmdStan** (requires RTools on Windows):
   ```r
   install.packages("cmdstanr", repos = c("https://stan-dev.r-universe.dev", getOption("repos")))
   cmdstanr::install_cmdstan()
   ```
3. **Install required R packages:**
   ```r
   install.packages(c("dplyr", "tidyr", "ggplot2", "patchwork", "scales", "flextable", "officer", "knitr", "yaml"))
   ```

</details>

---

## 🚀 Quickstart: Creating a New DPS Assessment

### 1. Copy & Parameterize `star_blank/`
1. Duplicate `templates/star_blank/` into a new local folder (e.g., `quarto_cm_honu/`). Keep all paths relative (`data/`, `figures/`, `R/`).
2. Edit **`_variables.yml`** once at the top (`species_common`, `species_latin`, `dps_name`, `esa_status`, `assessment_year`, `release_version`, `authors_citation`).
3. Update **`acronyms.csv`** and **`references.bib`** for your species.

### 2. Run the Trend & Abundance Model *(Local Data Only)*
1. Format your local nesting CSV (do **not** commit) with `Year`, `Beach`/site, and `Nests` (`NA` for unmonitored years).
2. Copy `DPS_batchprocess_20261228.R`, point to your local CSV, and update `get_stan_lh_params()` with your species priors:
   - **Remigration interval (`ri`)** — sets the recent `3RI` trend window.
   - **Clutch frequency (`cf`)** — converts nests to annual nesting females ($N_t$); site-specific overrides supported.
   - **Eligibility & gap rules** — minimum series length and max consecutive missing years.
3. Run `source("your_batch_script.R")`. Built-in `.rds` checkpoints let interrupted runs resume automatically.
4. Place generated summary CSVs in `<your_folder>/data/` and generated plots/maps in `<your_folder>/figures/`.

### 3. Write Narrative & Generate Maps Dynamically
- Fill in `ExecutiveSummary.qmd`, `MainBodyText.qmd`, and `Appendix.qmd` using the inline outline comments.
- Check `<!-- OPTIONAL (add/remove by DPS): ... -->` tags to tailor subsections to your species.
- Add map scripts to `R/make_maps_template.R` so maps render dynamically into `figures/` (no static `.png`s in Git).
- Keep `#| fig-alt:` descriptions updated on every figure for **Section 508 compliance**.

### 4. Render to Word, HTML, or PDF
Set your RStudio working directory to your assessment folder and run:
```r
quarto::quarto_render()                       # All formats (docx, html, pdf)
quarto::quarto_render(output_format = "docx") # PIFSC Word Tech Memo only
quarto::quarto_render(output_format = "html") # Standalone HTML only
quarto::quarto_render(output_format = "pdf")  # PDF only
```
Rendered files appear in `_book/` (automatically ignored by Git).

---

## 🤝 Collaboration & Release Versioning

- **Branches & Pull Requests:** Create a branch for a new DPS or revision and open a PR to `main` when ready for review.
- **Assessment Releases:** When a DPS report is finalized, set `release_version` in `_variables.yml` and create a **GitHub Release / Tag** (e.g., `cwp-cm-2027.1`) to archive the exact code and template state.
