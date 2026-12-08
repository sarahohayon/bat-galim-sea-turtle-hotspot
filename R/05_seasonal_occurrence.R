# 05_seasonal_occurrence.R ------------------------------------------------
# Sections 2.3.5 / 3.5 and Supplementary Table S3: effort-corrected seasonal
# occurrence of identified individuals.
source("R/00_setup.R")
pid <- load_encounters() %>% mutate(season = season_of(month))
# seasonal effort = days with photo-ID encounters (all encounters, as in Supplementary Table S1)
# in each season, all years combined
effort <- load_encounters(identified_only = FALSE) %>% mutate(season = season_of(month)) %>%
  distinct(date, season) %>% count(season, name = "days")
occ <- pid %>% count(species, turtle_id, season, name = "detections") %>%
  complete(nesting(species, turtle_id), season, fill = list(detections = 0L)) %>%
  left_join(effort, by = "season") %>%
  mutate(rate = detections / days) %>%
  group_by(turtle_id) %>% mutate(prop = rate / sum(rate), prop_raw = detections / sum(detections)) %>% ungroup()
tS3 <- occ %>% group_by(species, season) %>%
  summarise(individuals = n_distinct(turtle_id), mean = round(mean(prop), 2), sd = round(sd(prop), 2),
            mean_uncorrected = round(mean(prop_raw), 2), sd_uncorrected = round(sd(prop_raw), 2),
            .groups = "drop") %>% left_join(effort, by = "season")
print(tS3); save_table(tS3, "TableS3_seasonal_occurrence")
save_table(occ, "seasonal_occurrence_individuals")
