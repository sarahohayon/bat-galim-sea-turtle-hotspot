# 03_figure4_size_sex.R ----------------------------------------------------
# Sections 2.3.3 / 3.1 / 3.3 and Figure 4: species composition of encounters and
# identified individuals, size distribution and sex ratio (photo-ID catalogue).
source("R/00_setup.R")
INK <- "grey15"; TTL <- 9.6; AX <- 7.4; TK <- 6.6
pt <- function(x) x / .pt          # geom_text sizes are in mm
pid <- load_encounters() %>%
  mutate(species = recode(species, "Loggerhead turtle" = "Loggerhead turtles", "Green turtle" = "Green turtles"))
panel_theme <- theme(
  text = element_text(family = FONT, colour = INK, size = AX),
  plot.title.position = "plot",
  plot.title = element_text(family = FONT, size = TTL, colour = INK, hjust = 0, vjust = 1, margin = margin(t = 0, b = 6)),
  plot.margin = margin(4, 6, 4, 4))

# ---- Catalogue summary (Section 3.1) ----
all_enc <- load_encounters(identified_only = FALSE)
cat("Encounters:", nrow(all_enc), " days with encounters:", n_distinct(all_enc$date),
    " identifiable encounters:", nrow(pid), " individuals:", n_distinct(pid$turtle_id), "\n")
print(pid %>% group_by(species) %>% summarise(encounters = n(), individuals = n_distinct(turtle_id)))

lv <- c("Loggerhead turtles", "Green turtles")
cols <- c("Green turtles" = "#3B7C70", "Loggerhead turtles" = "#8b634b")

ttl <- function(letter, title) bquote(bold(.(letter)) * "    " * .(title) * phantom("Apg"))
panel_theme <- theme(
  text = element_text(family = FONT, colour = INK, size = AX),
  plot.title.position = "plot",
  plot.title = element_text(family = FONT, size = TTL, colour = INK, hjust = 0, vjust = 1, margin = margin(t = 0, b = 6)),
  plot.margin = margin(4, 6, 4, 4))

# ---- a: species composition ----
comp <- bind_rows(
  pid %>% count(species) %>% mutate(set = "Encounters"),
  pid %>% distinct(species, turtle_id) %>% count(species) %>% mutate(set = "Identified individuals")) %>%
  group_by(set) %>% mutate(N = sum(n), pct = 100 * n / N) %>% ungroup() %>%
  mutate(species = factor(species, levels = lv),
         set = factor(paste0(set, " (N = ", N, ")"), levels = unique(paste0(set, " (N = ", N, ")"))))
pa <- ggplot(comp, aes(x = "", y = pct, fill = species)) +
  geom_col(width = 1, colour = "white", linewidth = 0.3) + coord_polar("y", direction = -1) +
  geom_text(aes(label = paste0(round(pct), "%\n(n = ", n, ")")), position = position_stack(vjust = 0.5),
            size = pt(5.8), colour = "white", family = FONT, lineheight = 0.9) +
  facet_wrap(~ set, ncol = 1) +
  scale_fill_manual(values = cols, guide = "none") +
  theme_void(base_family = FONT) + panel_theme +
  theme(strip.text = element_text(family = FONT, size = AX, colour = INK, margin = margin(b = 1, t = 1)),
        panel.spacing = unit(0.15, "lines"), strip.clip = "off", plot.margin = margin(10, 10, 0, 0))

# ---- b: size distribution ----
mode1 <- function(x) { x <- x[!is.na(x)]; if (!length(x)) NA_character_ else names(sort(table(x), decreasing = TRUE))[1] }
ind <- pid %>% group_by(species, turtle_id) %>%
  summarise(size = mode1(size_class),
            sex = { s <- setdiff(unique(na.omit(sex)), "I don't know"); if (length(s) == 1) s else if (length(s) > 1) "Conflict" else "Unknown" },
            .groups = "drop") %>%
  mutate(size = recode(size, "Smaller than 30 cm" = "< 30 cm"))
lev <- c("< 30 cm", "30-50 cm", "50-70 cm", "70+ cm")
st <- ind %>% mutate(size = if_else(size %in% c("70-90 cm","90-110 cm","110-150 cm"), "70+ cm", size)) %>%
  filter(!is.na(size)) %>% count(species, size) %>%
  complete(species, size = lev, fill = list(n = 0)) %>% group_by(species) %>%
  mutate(N = sum(n), percent = 100 * n / N) %>% ungroup() %>%
  mutate(size = factor(size, levels = lev), species = factor(species, levels = lv),
         lab = ifelse(n > 0, paste0(round(percent, 1), "%\n(n = ", n, ")"), ""))
Nl <- st$N[st$species == lv[1]][1]; Ng <- st$N[st$species == lv[2]][1]
pb <- ggplot(st, aes(size, percent, fill = species)) +
  geom_col(position = position_dodge(width = 0.92), width = 0.9) +
  geom_text(aes(label = lab), position = position_dodge(width = 0.92), vjust = -0.25,
            size = pt(6.2), family = FONT, colour = INK, lineheight = 0.9) +
  scale_fill_manual(values = cols, name = NULL,
                    labels = c(paste0("Loggerhead turtles (N = ", Nl, ")"), paste0("Green turtles (N = ", Ng, ")"))) +
  scale_y_continuous(limits = c(0, 115), breaks = seq(0, 100, 25), expand = expansion(mult = c(0, 0))) +
  labs(x = "Estimated carapace length class", y = "Identified individuals (%)") +
  theme_classic(base_family = FONT) + panel_theme +
  theme(axis.title = element_text(size = AX, colour = INK), axis.title.x = element_text(margin = margin(t = 7)), axis.text = element_text(size = TK, colour = INK),
        axis.line = element_line(linewidth = 0.3), axis.ticks = element_line(linewidth = 0.3),
        legend.position = c(0.02, 0.99), legend.justification = c(0, 1),
        legend.text = element_text(size = TK, colour = INK), legend.key.size = unit(0.55, "lines"),
        legend.background = element_blank())

# ---- c: sex of adult-sized loggerheads ----
sex_tab <- ind %>% filter(species == lv[1], size %in% c("70-90 cm","90-110 cm","110-150 cm")) %>% count(sex) %>%
  mutate(sex = factor(sex, levels = c("Male","Female","Unknown"))) %>% arrange(sex)
lab_sex <- subset(sex_tab, n > 2)
pc <- ggplot(sex_tab, aes(x = "", y = n, fill = sex)) +
  geom_col(width = 1, colour = "white", linewidth = 0.3) + coord_polar("y", direction = -1) +
  geom_text(data = lab_sex, aes(label = paste0(sex, "\n(n = ", n, ")"), colour = sex), position = position_stack(vjust = 0.5),
            size = pt(6.2), family = FONT, lineheight = 0.9) +
  scale_colour_manual(values = c("Male" = "white", "Female" = "grey15"), guide = "none") +
  scale_fill_manual(values = c("Male" = "#8b634b", "Female" = "#c7a79a", "Unknown" = "lightblue"), guide = "none") +
  labs(subtitle = paste0("Adult-sized loggerheads (N = ", sum(sex_tab$n), ")")) +
  theme_void(base_family = FONT) + panel_theme +
  theme(plot.subtitle = element_text(family = FONT, hjust = 0.5, size = AX, colour = INK, lineheight = 1.1))

W <- 7.4; H <- 3.4
SIDE <- 0.25   # blank margin on each side (in)
wd <- c(1.5, 2, 1); win <- (W - 2 * SIDE) * wd / sum(wd)
LET <- 11.5   # panel letter, a bit larger than the title (TTL)
header <- function(letter, title, width_in) {
  ggplot() +
    annotate("text", x = 0, y = 0, label = letter, hjust = 0, vjust = 0, family = FONT, fontface = "bold",
             size = pt(LET), colour = INK) +
    annotate("text", x = 0.20 / width_in, y = 0, label = title, hjust = 0, vjust = 0, family = FONT,
             size = pt(TTL), colour = INK) +
    scale_x_continuous(limits = c(0, 1), expand = c(0, 0)) + scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) +
    coord_cartesian(clip = "off") + theme_void() + theme(plot.margin = margin(2, 0, 0, 4))
}
ha <- header("a", "Species composition", win[1]); hb <- header("b", "Size distribution", win[2]) + theme(plot.margin = margin(2, 0, 0, 10)); hc <- header("c", "Sex", win[3])
pb <- pb + theme(plot.margin = margin(4, 14, 4, 8))
fig <- ha + hb + hc + wrap_elements(full = pa) + pb + wrap_elements(full = pc) + plot_layout(ncol = 3, widths = wd, heights = c(0.07, 1)) +
  plot_annotation(theme = theme(plot.margin = margin(6, SIDE * 72, 6, SIDE * 72)))
ggsave("output/figures/Figure4_composition_size_sex.png", fig, width = W, height = H, dpi = 600, bg = "white")
ggsave("output/figures/Figure4_composition_size_sex.pdf", fig, width = W, height = H, device = cairo_pdf)

# ---- Tables behind Figure 4 and Section 3.3 ----
save_table(comp %>% select(set, species, n, pct), "Fig4a_species_composition")
save_table(st %>% select(species, size, n, percent), "Fig4b_size_distribution")
save_table(ind, "photoID_individuals_size_sex")
# Sex ratio of adult-sized loggerheads (proportion of males among known sex, Wilson 95% CI)
wilson <- function(x, n, z = 1.96) { p <- x / n; c <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n); c(p = p, lower = c - h, upper = c + h) }
males <- sum(sex_tab$n[sex_tab$sex == "Male"]); females <- sum(sex_tab$n[sex_tab$sex == "Female"])
sex_ratio <- tibble(adult_sized = sum(sex_tab$n), males = males, females = females,
                    prop_males = wilson(males, males + females)["p"],
                    ci_lower = wilson(males, males + females)["lower"],
                    ci_upper = wilson(males, males + females)["upper"],
                    males_per_female = males / females)
print(sex_ratio); save_table(sex_ratio, "sex_ratio_adult_loggerheads")
