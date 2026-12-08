# 01_community_sightings.R ----------------------------------------------
# Sections 2.3.1 / 3.1 and 3.2 (behavior), Supplementary Table S1 (community
# columns), Supplementary Figs S1 and S2.
source("R/00_setup.R")
s <- load_sightings()

# ---- Data summary (Section 3.1) ----
summary_overall <- tibble(
  sightings = nrow(s),
  turtles = sum(s$number_of_individuals),
  reporters = n_distinct(s$observer_id),
  top_reporter_share = max(table(s$observer_id)) / nrow(s))
by_species <- s %>% group_by(species) %>%
  summarise(sightings = n(), turtles = sum(number_of_individuals), .groups = "drop") %>%
  mutate(pct_sightings = 100 * sightings / sum(sightings))
print(summary_overall); print(by_species)
save_table(summary_overall, "S_community_summary")
save_table(by_species, "S_community_by_species")

# ---- Annual reporting effort (Supplementary Table S1, community columns) ----
# reporter-day = a unique combination of observer and date with >= 1 turtle sighting
rd <- s %>% distinct(observer_id, date, year, species)
effort <- s %>% group_by(year) %>%
  summarise(turtle_sightings = n(),
            active_reporters = n_distinct(observer_id),
            reporter_days = n_distinct(paste(observer_id, date)),
            reef_sections = n_distinct(na.omit(reef_section)), .groups = "drop") %>%
  left_join(rd %>% filter(species == "Loggerhead turtle") %>% distinct(observer_id, date, year) %>%
              count(year, name = "reporter_days_loggerhead"), by = "year") %>%
  left_join(rd %>% filter(species == "Green turtle") %>% distinct(observer_id, date, year) %>%
              count(year, name = "reporter_days_green"), by = "year") %>%
  mutate(across(starts_with("reporter_days_"), ~ replace_na(.x, 0L)),
         green_pct_reporter_days = round(100 * reporter_days_green / reporter_days))
print(effort, width = Inf)
save_table(effort, "TableS1_community_effort")

# ---- Behavior (Section 3.2, Supplementary Fig. S2) ----
beh <- s %>% filter(species %in% SPECIES_LEVELS, !is.na(behavior), behavior != "") %>%
  mutate(behavior = vapply(strsplit(behavior, ",\\s*"),
                           function(x) paste(sort(trimws(x)), collapse = " + "), ""))
beh_tab <- beh %>% count(species, behavior) %>% group_by(species) %>%
  mutate(n_with_behavior = sum(n), percent = round(100 * n / n_with_behavior, 1)) %>%
  ungroup() %>% arrange(species, desc(n))
print(beh_tab, n = 40)
save_table(beh_tab, "S_behavior")
pS2 <- ggplot(beh_tab, aes(reorder(behavior, -n), n, fill = species)) +
  geom_col(position = position_dodge(0.9)) +
  geom_text(aes(label = paste0(percent, "%")), position = position_dodge(0.9), vjust = -0.3, size = 3) +
  scale_fill_manual(values = COL_SPECIES, name = NULL) +
  labs(x = "Behavior", y = "Number of sightings") +
  theme_classic(base_family = FONT) + theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figures/FigS2_behavior.png", pS2, width = 9, height = 5, dpi = 300)

# ---- Supplementary Fig. S1 panels ----
# (a) species composition of sightings; (b) observer contribution;
# (c) sightings per calendar month; (d) sightings per year
comp <- s %>% count(species) %>% mutate(pct = round(100 * n / sum(n)))
obs <- s %>% count(observer_id, sort = TRUE) %>% mutate(pct = 100 * n / sum(n))
mon <- s %>% filter(species %in% SPECIES_LEVELS) %>% count(species, month)
yr  <- s %>% filter(species %in% SPECIES_LEVELS) %>% count(species, year)
save_table(comp, "FigS1a_species_composition"); save_table(obs, "FigS1b_observer_contribution")
save_table(mon, "FigS1c_monthly"); save_table(yr, "FigS1d_annual")
f1a <- ggplot(comp, aes("", n, fill = species)) + geom_col(width = 1, colour = "white") +
  coord_polar("y") + geom_text(aes(label = paste0(pct, "%")), position = position_stack(vjust = 0.5)) +
  scale_fill_manual(values = c(COL_SPECIES, Unidentified = "grey70"), name = NULL) + theme_void(base_family = FONT)
f1b <- ggplot(head(obs, 10), aes(reorder(observer_id, n), pct)) + geom_col(fill = "grey40") + coord_flip() +
  labs(x = "Observer", y = "Percentage of total sightings") + theme_classic(base_family = FONT)
f1c <- ggplot(mon, aes(factor(month, 1:12, month.abb), n, fill = species)) + geom_col(position = "dodge") +
  scale_fill_manual(values = COL_SPECIES, guide = "none") + labs(x = "Month", y = "Number of sightings") +
  theme_classic(base_family = FONT)
f1d <- ggplot(yr, aes(factor(year), n, fill = species)) + geom_col(position = "dodge") +
  scale_fill_manual(values = COL_SPECIES, guide = "none") + labs(x = "Year", y = "Number of sightings") +
  theme_classic(base_family = FONT)
ggsave("output/figures/FigS1_community_overview.png",
       (f1a + f1b) / (f1c + f1d) + plot_annotation(tag_levels = "a"), width = 11, height = 8, dpi = 300)
