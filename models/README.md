# Mark-recapture models

`mark_recapture_models.Rmd` (Yaly Mevorach) reproduces the closure tests, goodness-of-fit tests, CJS and POPAN models (manuscript Sections 2.3.6 and 3.6, Table 2, Supplementary Tables S4–S5 and Supplementary Fig. S4) from `../data/photoID_encounters_2016_2025.csv`.

## Requirements

- R packages: `dplyr`, `tidyr`, `tibble`, `readr`, `lubridate`, `ggplot2`, `patchwork`, `secr` (closure tests), `R2ucare` (goodness of fit), `RMark` (CJS and POPAN).
- `RMark` calls Program MARK, which must be installed separately: http://www.phidot.org/software/mark/

## How to run

Open `mark_recapture_models.Rmd` from this folder and knit it (or run the chunks in order with the working directory set to `models/`). Tables are written to `../output/tables/` (`POPAN_parameters_all_species.csv`, `FigS4_annual_abundance.csv`, `Site_Fidelity_all.csv`) and the annual abundance figure to `../output/figures/FigS4_annual_abundance.png`.

## Notes

- Capture histories are annual: 10 occasions (2016–2025) for loggerheads (73 individuals) and 8 occasions (2018–2025) for green turtles (44 individuals). Encounters that could not be matched to an individual (`turtle_id` ending in "?") are excluded.
- Models with sex or size covariates are kept in the file but commented out; they were not used in the paper.
- The seasonal POPAN section is kept for future use and is not evaluated.
- The descriptive chunks near the start (discovery curves, monthly counts, fidelity) are exploratory. The versions reported in the paper are produced by the scripts in `../R/`.
