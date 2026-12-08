# 00_setup.R -------------------------------------------------------------
# Shared settings and data loading for all analysis scripts.
# Run scripts from the repository root, e.g. source("R/run_all.R").
suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(readr); library(lubridate)
  library(stringr); library(ggplot2); library(patchwork)
})
dir.create("output", showWarnings = FALSE)
dir.create("output/tables", showWarnings = FALSE)
dir.create("output/figures", showWarnings = FALSE)

# Colours used in all figures
COL_SPECIES <- c("Loggerhead turtle" = "#8b634b", "Green turtle" = "#3B7C70")
SPECIES_LEVELS <- c("Loggerhead turtle", "Green turtle")
STUDY_YEARS <- 2016:2025

# Font: Helvetica-like. Uses TeX Gyre Heros if installed, otherwise the default sans font.
FONT <- if ("TeX Gyre Heros" %in% systemfonts::system_fonts()$family) "TeX Gyre Heros" else "sans"

# ---- Community-based sightings (dataset 1) -----------------------------
# One row per sea turtle sighting.
load_sightings <- function() {
  read_csv("data/community_sightings_2016_2025.csv", show_col_types = FALSE) %>%
    mutate(date = as_date(observation_date),
           year = year(date), month = month(date),
           species = recode(taxon, "Caretta caretta" = "Loggerhead turtle",
                            "Chelonia mydas" = "Green turtle",
                            .default = "Unidentified"))
}

# ---- Photo-identification catalogue (dataset 2) -------------------------
# One row per encounter. Encounters with turtle_id containing "?" could not be
# matched to an individual and are excluded from individual-based analyses.
load_encounters <- function(identified_only = TRUE) {
  d <- read_csv("data/photoID_encounters_2016_2025.csv", show_col_types = FALSE) %>%
    mutate(date = as_date(observation_date), year = year(date), month = month(date),
           species = recode(species, "Caretta caretta" = "Loggerhead turtle",
                            "Chelonia mydas" = "Green turtle"))
  if (identified_only) d <- d %>% filter(str_detect(turtle_id, "^[BG]T[0-9]+$"))
  d
}

season_of <- function(m) factor(case_when(m %in% 1:3 ~ "Winter", m %in% 4:6 ~ "Spring",
                                          m %in% 7:9 ~ "Summer", TRUE ~ "Autumn"),
                                levels = c("Winter", "Spring", "Summer", "Autumn"))

save_table <- function(x, name) write_csv(x, file.path("output/tables", paste0(name, ".csv")))
