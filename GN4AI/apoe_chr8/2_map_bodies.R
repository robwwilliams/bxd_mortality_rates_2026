#
# 2_map_bodies.R
#
# copyright (c) 2026 - Rob Williams
#
# Step 2 of 4. Builds the three mapping requests that 3_map.sh sends to GeneNetwork for the APOE peptide LQAEIFQAR:
#   1. GEMMA per mouse, raw values:            value ~ genotype + kinship (leave one chromosome out), 196 mice
#   2. GEMMA per mouse, adjusted values:       adjusted ~ genotype + kinship, where adjusted = residual of
#                                              value ~ 1 + age.days + high.fat, plus the grand mean
#      (GN4AI's /compute/gemma refuses covariates, so age and diet are removed first)
#   3. R/qtl (Haley-Knott) on strain means of the adjusted values, group BXD, 1,000 permutations
# The strain, not the mouse, is the unit of inference; the per-mouse scans are reported alongside.
#
# Run from the repository root after 1_fetch.sh:  Rscript GN4AI/apoe_chr8/2_map_bodies.R
# Writes data/local/GN4AI/apoe_chr8/maps/*_body.json and output/GN4AI/apoe_chr8/run_info_2_map_bodies.txt
#

source("GN4AI/apoe_chr8/apoe_chr8_functions.R")

# ---- Settings ----
raw.folder <- "data/local/GN4AI/apoe_chr8"
output.folder <- "output/GN4AI/apoe_chr8"
peptide.file <- file.path(raw.folder, "values", "JAX-BXD-Hip-Pro-0219__8721_LQAEIFQAR_2.json")
case.attribute.file <- file.path(raw.folder, "case_attributes_BXD-Longevity.json")
trait.label <- "JAX-BXD-Hip-Pro-0219::8721_LQAEIFQAR_2"
permutations <- 1000

# ---- Step 2a: the peptide's mice, adjusted for age and diet ----
peptide.mice <- adjust_for_age_and_diet(read_trait_values(peptide.file), read_case_attributes(case.attribute.file))
adjusted.strain.means <- strain_means(peptide.mice$adjusted, peptide.mice$strain)   # named numeric: strain -> mean
cat("Mice:", nrow(peptide.mice), " strains:", length(adjusted.strain.means), "\n")

# ---- Step 2b: write the three request bodies ----
dir.create(file.path(raw.folder, "maps"), showWarnings = FALSE)
gemma.common <- list(group = "BXD-Longevity", genotype_version = "BXD-Longevity")
write_body <- function(body, name) writeLines(toJSON(body, auto_unbox = TRUE, digits = NA), file.path(raw.folder, "maps", paste0(name, "_body.json")))
write_body(c(gemma.common, list(trait_name = trait.label,
             samples = data.frame(name = peptide.mice$sample, value = peptide.mice$value))), "gemma_raw")
write_body(c(gemma.common, list(trait_name = paste(trait.label, "adjusted for age and diet"),
             samples = data.frame(name = peptide.mice$sample, value = peptide.mice$adjusted))), "gemma_adjusted")
write_body(list(group = "BXD", trait_name = "BXD::APOE_LQAEIFQAR_strain_means_adjusted", nperm = permutations,
                samples = data.frame(name = names(adjusted.strain.means), value = as.numeric(adjusted.strain.means))), "rqtl_strain_means")

write_run_info(file.path(output.folder, "run_info_2_map_bodies.txt"), list(trait = trait.label, permutations = permutations),
               c(peptide.file, case.attribute.file), c("GN4AI/apoe_chr8/2_map_bodies.R", "GN4AI/apoe_chr8/apoe_chr8_functions.R"))
