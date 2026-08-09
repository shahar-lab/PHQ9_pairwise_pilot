#### PLOT CLINICAL REPORT (COMBINED TIME 1 / TIME 2 PER PARTICIPANT) ####

pages <- list()

for (pid in df_subject_lookup$participant) {
  col_t1 <- build_wave_column(pid, ladder_wave1, severity_wave1, consistency_wave1,
                               burden_wave1, perseveration_wave1)
  col_t2 <- build_wave_column(pid, ladder_wave2, severity_wave2, consistency_wave2,
                               burden_wave2, perseveration_wave2)

  pages[[pid]] <- (col_t1 | col_t2) +
    plot_annotation(tag_levels = "A") &
    theme(plot.tag = element_text(face = "bold", size = 14))
}

pdf(file.path(output_dir, "clinical_report.pdf"), width = 16, height = 9)
for (pid in names(pages)) print(pages[[pid]])
dev.off()

for (pid in names(pages)) {
  ggsave(file.path(output_dir, paste0("clinical_report_", pid, ".png")),
         plot = pages[[pid]], width = 16, height = 9, dpi = 300, bg = "white")
}
