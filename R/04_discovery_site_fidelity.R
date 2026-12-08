# 04_discovery_site_fidelity.R --------------------------------------------
# Sections 2.3.4 / 3.4: photo-ID effort (Supplementary Table S1, photo-ID columns),
# discovery curves (Supplementary Fig. S3), site fidelity (Table 1), sensitivity
# analyses, and individual metrics of residents (Supplementary Table S2).
source("R/00_setup.R")
pid <- load_encounters()
END_YEAR <- max(STUDY_YEARS)

# ---- Photo-ID effort per year (Supplementary Table S1) ----
all_enc <- load_encounters(identified_only = FALSE)
firsts <- pid %>% group_by(species, turtle_id) %>% summarise(first = min(date), .groups = "drop") %>%
  mutate(first_year = year(first))
pid_effort <- all_enc %>% group_by(year) %>%
  summarise(days_with_encounters = n_distinct(date), encounters = n(), .groups = "drop") %>%
  left_join(firsts %>% count(year = first_year, species) %>%
              pivot_wider(names_from = species, values_from = n, names_prefix = "new_", values_fill = 0), by = "year")
print(pid_effort); save_table(pid_effort, "TableS1_photoID_effort")
cat("First identified in 2024-2025:\n"); print(firsts %>% group_by(species) %>%
  summarise(n = n(), new_2024_2025 = sum(first_year >= 2024), pct = round(100 * new_2024_2025 / n)))

# ---- Discovery curves (Supplementary Fig. S3) ----
# cumulative number of individuals identified by each encounter date
disc <- pid %>% distinct(species, date) %>% arrange(species, date) %>% rowwise() %>%
  mutate(cumulative = sum(firsts$species == species & firsts$first <= date)) %>% ungroup() %>%
  mutate(species = factor(species, levels = SPECIES_LEVELS))
save_table(disc, "FigS3_discovery_curves")
pS3 <- ggplot(disc, aes(date, cumulative, colour = species)) + geom_line(linewidth = 1.1) +
  scale_colour_manual(values = COL_SPECIES, name = NULL) +
  scale_x_date(breaks = seq(as.Date("2017-01-01"), as.Date("2026-01-01"), by = "year"), date_labels = "%Y",
               limits = c(min(disc$date), as.Date("2026-01-01")), expand = expansion(mult = c(0, 0.01))) +
  scale_y_continuous(breaks = seq(0, 80, 20)) +
  labs(x = "Year", y = "Number of identified individuals") +
  theme_classic(base_size = 15, base_family = FONT) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = c(0.05, 0.98),
        legend.justification = c(0, 1), legend.background = element_blank())
ggsave("output/figures/FigS3_discovery_curves.png", pS3, width = 6.5, height = 4.0, dpi = 600, bg = "white")

# ---- Site fidelity (Table 1) ----
# fidelity = years resighted after first detection / years remaining until END_YEAR
# Effort-weighted fidelity: each year weighted by the number of days with photo-ID encounters.
year_effort <- all_enc %>% distinct(year, date) %>% count(year, name = "days") %>%
  right_join(tibble(year = STUDY_YEARS), by = "year") %>% mutate(days = replace_na(days, 0L))
det <- pid %>% distinct(turtle_id, year) %>% mutate(detected = 1L)
fid <- firsts %>%
  left_join(pid %>% group_by(turtle_id) %>% summarise(encounters = n(), years_seen = n_distinct(year),
                                                      last = max(date)), by = "turtle_id") %>%
  crossing(year = STUDY_YEARS) %>% filter(year > first_year) %>%
  left_join(det, by = c("turtle_id", "year")) %>% left_join(year_effort, by = "year") %>%
  mutate(detected = replace_na(detected, 0L)) %>%
  group_by(species, turtle_id, first, last, first_year, encounters, years_seen) %>%
  summarise(years_available = n(), years_resighted = sum(detected),
            fidelity = years_resighted / years_available,
            fidelity_effort_weighted = sum(days * detected) / sum(days), .groups = "drop") %>%
  right_join(firsts %>% select(species, turtle_id, first, first_year), by = c("species", "turtle_id", "first", "first_year")) %>%
  mutate(years_available = END_YEAR - first_year)
classify <- function(f, thr) case_when(END_YEAR - fid$first_year < 3 ~ "Recently identified",
                                       f > thr ~ "Resident", TRUE ~ "Transient")
fid <- fid %>% mutate(class = classify(fidelity, 0.4),
                      class_effort_weighted = classify(fidelity_effort_weighted, 0.4),
                      class_thr_0.3 = classify(fidelity, 0.3),
                      class_thr_0.5 = classify(fidelity, 0.5))
save_table(fid, "site_fidelity_individuals")
table1 <- fid %>% group_by(species, class) %>%
  summarise(n = n(), mean_fidelity = mean(fidelity), sd_fidelity = sd(fidelity), .groups = "drop_last") %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>% ungroup() %>%
  mutate(across(c(mean_fidelity, sd_fidelity), ~ if_else(class == "Recently identified", NA_real_, round(.x, 2))))
print(table1); save_table(table1, "Table1_site_fidelity")

# ---- Sensitivity analyses (Section 3.4) ----
sens <- bind_rows(
  fid %>% filter(class_effort_weighted == "Resident") %>% group_by(species) %>%
    summarise(method = "effort-weighted, threshold 0.4", residents = n(),
              mean = round(mean(fidelity_effort_weighted), 2), sd = round(sd(fidelity_effort_weighted), 2)),
  fid %>% filter(class_thr_0.3 == "Resident") %>% count(species, name = "residents") %>% mutate(method = "threshold 0.3"),
  fid %>% filter(class_thr_0.5 == "Resident") %>% count(species, name = "residents") %>% mutate(method = "threshold 0.5"))
print(sens); save_table(sens, "site_fidelity_sensitivity")

# ---- Residents (Supplementary Table S2) ----
seasons_seen <- pid %>% mutate(season = season_of(month)) %>% distinct(turtle_id, year, season) %>%
  count(turtle_id, name = "season_units_seen")
tS2 <- fid %>% filter(class == "Resident") %>% left_join(seasons_seen, by = "turtle_id") %>%
  transmute(species, turtle_id, first_seen = first, last_seen = last, encounters, years_seen, years_available,
            season_units_seen, fidelity = round(fidelity, 2),
            fidelity_effort_weighted = round(fidelity_effort_weighted, 2)) %>%
  arrange(species, desc(fidelity))
print(tS2, n = 30); save_table(tS2, "TableS2_residents")
