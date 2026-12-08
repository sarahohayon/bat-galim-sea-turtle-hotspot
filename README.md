# Bat Galim sea turtles: data and code

Data and R code for:

> Ohayon S., Biran N., Raz T., Rilov G. & Mevorach Y. Long-term citizen science identifies an urban Mediterranean reef as a hotspot for loggerhead and green turtles. *Aquatic Conservation: Marine and Freshwater Ecosystems* (under review).

The repository contains the two datasets analysed in the study (2016–2025, Bat Galim reef, Haifa, Israel) and the R scripts that reproduce all descriptive analyses, tables and figures. The mark-recapture models (Section 2.3.6) are in `models/` and need Program MARK.

## Repository structure

```
data/
  community_sightings_2016_2025.csv    community-based sea turtle sightings (1,360 rows)
  photoID_encounters_2016_2025.csv     photo-identification encounters (719 rows)
R/
  00_setup.R                           packages, colours, data loading
  01_community_sightings.R             data summary, reporting effort, behavior
  02_figure3_heatmaps.R                persistence, maximum reported count, reef sections
  03_figure4_size_sex.R                species composition, size distribution, sex ratio
  04_discovery_site_fidelity.R         photo-ID effort, discovery curves, site fidelity
  05_seasonal_occurrence.R             effort-corrected seasonal occurrence
  run_all.R                            runs scripts 01-05
models/
  mark_recapture_models.Rmd            closure tests, goodness of fit, CJS and POPAN models (needs Program MARK)
output/                                created when the scripts run (tables/ and figures/)
```

## How to run

Requires R (≥ 4.1) with the packages `dplyr`, `tidyr`, `readr`, `lubridate`, `stringr`, `ggplot2`, `patchwork` and `systemfonts`. From the repository root:

```r
source("R/run_all.R")
```

or `Rscript R/run_all.R`. Each script can also be run on its own. Tables are written to `output/tables/` and figures to `output/figures/`. Figures use TeX Gyre Heros (a Helvetica clone) if installed, otherwise the default sans-serif font.

## Where each result comes from

| Manuscript item | Script | Output |
|---|---|---|
| Section 3.1: sightings, turtles, reporters, species composition | 01 | `S_community_summary.csv`, `S_community_by_species.csv` |
| Section 3.1: photo-ID encounters, days, identified individuals | 03 | printed to console |
| Supplementary Table S1 (reporting and photo-ID effort per year) | 01, 04 | `TableS1_community_effort.csv`, `TableS1_photoID_effort.csv` |
| Supplementary Fig. S1 | 01 | `FigS1_community_overview.png` |
| Section 3.2 behavior, Supplementary Fig. S2 | 01 | `S_behavior.csv`, `FigS2_behavior.png` |
| Figure 3 (persistence, maximum reported count, reef sections) | 02 | `Fig3*.csv`, `Figure3_heatmaps_spatial.png` |
| Figure 4, Section 3.3 (composition, size, sex ratio with 95% Wilson CI) | 03 | `Fig4*.csv`, `sex_ratio_adult_loggerheads.csv`, `Figure4_composition_size_sex.png/.pdf` |
| Supplementary Fig. S3 (discovery curves) | 04 | `FigS3_discovery_curves.csv/.png` |
| Table 1 (site fidelity) and sensitivity analyses | 04 | `Table1_site_fidelity.csv`, `site_fidelity_sensitivity.csv`, `site_fidelity_individuals.csv` |
| Supplementary Table S2 (residents) | 04 | `TableS2_residents.csv` |
| Section 3.5, Supplementary Table S3 (seasonal occurrence) | 05 | `TableS3_seasonal_occurrence.csv` |
| Section 3.6, Table 2, Supplementary Tables S4–S5, Supplementary Fig. S4 (mark-recapture models) | `models/mark_recapture_models.Rmd` | see `models/README.md` |

Figures produced here have the same data as the published figures; final layout and styling of Figures 1–3 were edited for publication.

## Data

Observer names and contact details were replaced with anonymous codes (`Observer_01`, `Observer_02`, ..., ordered by number of sightings; the same code is used in both files). Photographs are not included. Sightings of rays collected through the same reporting form are not part of this study and are not included.

### `community_sightings_2016_2025.csv`

One row per sea turtle sighting submitted through the reporting form.

| Column | Description |
|---|---|
| `obs_number` | Sighting number |
| `observation_date` | Date of sighting (YYYY-MM-DD) |
| `observation_time` | Time of sighting (HH:MM:SS; 00:00:00 = not reported) |
| `observer_id` | Anonymous observer code |
| `location_method` | How the location was reported (reef section map, approximate coordinate, or GPS/camera coordinate) |
| `lat`, `lon` | Coordinates (WGS84, decimal degrees), when reported |
| `reef_section` | Reef section (1–15) on the numbered reef map (Fig. 1b) |
| `taxon` | *Caretta caretta*, *Chelonia mydas*, or "Unable to identify the species" |
| `sex` | As reported by the observer (male, female, don't know; 0 = not reported) |
| `depth` | Depth class (m) |
| `size_class` | Estimated carapace length class, as reported |
| `number_of_individuals` | Number of turtles in the sighting |
| `behavior` | Behavior(s) reported (swimming, resting, eating, sleeping, courtship); comma-separated if more than one |

### `photoID_encounters_2016_2025.csv`

One row per photo-identification encounter (one turtle photographed on one date).

| Column | Description |
|---|---|
| `encounter_number` | Encounter number |
| `observation_date`, `observation_time` | Date and time of the encounter |
| `observer_id` | Anonymous observer code |
| `species` | *Caretta caretta* or *Chelonia mydas* |
| `turtle_id` | Individual identity (BT = loggerhead, GT = green turtle). Values containing "?" are encounters that could not be matched to an individual (photo quality); they are excluded from individual-based analyses |
| `turtle_name` | Name given to the individual in the catalogue (blank if the individual has no name or the encounter could not be matched) |
| `lat`, `lon` | Coordinates (WGS84), when available |
| `reef_section` | Reef section (Fig. 1b) |
| `sex` | Male, Female, or "I don't know" (sex assigned from tail length in adult-sized turtles) |
| `size_class` | Carapace length class estimated visually by the observer after the encounter |

## Definitions used in the scripts

- **Reporter-day**: a unique combination of observer and date with at least one sea turtle sighting.
- **Persistence**: number of ISO weeks in a month with at least one sighting.
- **Maximum reported count**: largest number of turtles reported by one observer on one day in a month (sum of that observer's sightings on that day).
- **Size class of an individual**: most frequent size class across its encounters; classes 70–90, 90–110 and 110–150 cm are combined as ≥ 70 cm (adult-sized).
- **Site fidelity**: years in which an individual was resighted after its first year / years remaining until 2025. Individuals first identified in 2023–2025 (< 3 years available) are "recently identified"; others are residents (fidelity > 0.4) or transients (≤ 0.4). The effort-weighted index weights each year by the number of days with photo-ID encounters.
- **Seasons**: winter January–March, spring April–June, summer July–September, autumn October–December.
- **Seasonal occurrence**: an individual's detections per season divided by the number of days with photo-ID encounters in that season (all years), rescaled to sum to 1 per individual, then averaged across individuals.

## License

Code: MIT License (see `LICENSE`). Data: Creative Commons Attribution 4.0 International (CC BY 4.0).

## Repository

https://github.com/sarahohayon/bat-galim-sea-turtle-hotspot

## Contact

Sarah Ohayon (saraorca@gmail.com)
