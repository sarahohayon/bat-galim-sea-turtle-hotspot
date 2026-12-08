# 02_figure3_heatmaps.R ---------------------------------------------------
# Section 2.3.2 / 3.2, Figure 3: monthly persistence, maximum reported count
# and spatial distribution of community sightings, by species.
source("R/00_setup.R")
s <- load_sightings() %>% filter(species %in% SPECIES_LEVELS)

# Persistence: number of ISO weeks per month with >= 1 sighting
persistence <- s %>% mutate(week = isoweek(date)) %>%
  distinct(species, year, month, week) %>% count(species, year, month, name = "weeks_with_sightings")
# Maximum reported count: turtles reported by one observer on one day,
# summed over that observer's sightings that day; maximum per month
maxcount <- s %>% group_by(species, observer_id, date, year, month) %>%
  summarise(daily_sum = sum(number_of_individuals), .groups = "drop") %>%
  group_by(species, year, month) %>% summarise(max_reported_count = max(daily_sum), .groups = "drop")
# Spatial distribution: sightings per reef section
spatial <- s %>% filter(!is.na(reef_section)) %>% count(species, reef_section, name = "sightings")
save_table(persistence, "Fig3ab_persistence"); save_table(maxcount, "Fig3cd_max_reported_count")
save_table(spatial, "Fig3ef_sightings_per_section")
print(spatial %>% group_by(species) %>% slice_max(sightings, n = 3))

heat <- function(d, value, sp, lab, high) {
  ggplot(filter(d, species == sp), aes(factor(month, 1:12, month.abb), factor(year, rev(STUDY_YEARS)), fill = .data[[value]])) +
    geom_tile(colour = "grey90") + geom_text(aes(label = .data[[value]]), size = 3) +
    scale_fill_gradient(low = "white", high = high, name = lab) +
    labs(x = "Month", y = "Year", title = sp) + theme_minimal(base_family = FONT) + theme(panel.grid = element_blank())
}
bars <- function(sp) ggplot(filter(spatial, species == sp), aes(factor(reef_section), sightings)) +
  geom_col(fill = COL_SPECIES[sp]) + labs(x = "Reef section", y = "Number of sightings") + theme_classic(base_family = FONT)
fig3 <- (heat(persistence, "weeks_with_sightings", "Loggerhead turtle", "Weeks", COL_SPECIES[1]) |
           heat(persistence, "weeks_with_sightings", "Green turtle", "Weeks", COL_SPECIES[2])) /
  (heat(maxcount, "max_reported_count", "Loggerhead turtle", "Turtles", COL_SPECIES[1]) |
     heat(maxcount, "max_reported_count", "Green turtle", "Turtles", COL_SPECIES[2])) /
  (bars("Loggerhead turtle") | bars("Green turtle")) + plot_annotation(tag_levels = "a")
ggsave("output/figures/Figure3_heatmaps_spatial.png", fig3, width = 12, height = 14, dpi = 300)
