# run_all.R: reproduces all descriptive analyses, tables and figures.
# Run from the repository root:  Rscript R/run_all.R
for (f in c("R/01_community_sightings.R", "R/02_figure3_heatmaps.R", "R/03_figure4_size_sex.R",
            "R/04_discovery_site_fidelity.R", "R/05_seasonal_occurrence.R")) {
  message("\n==== ", f, " ===="); source(f, echo = FALSE, local = new.env())
}
sink("output/sessionInfo.txt"); print(sessionInfo()); sink()
