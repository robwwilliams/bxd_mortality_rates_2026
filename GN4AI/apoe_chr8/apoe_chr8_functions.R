#
# apoe_chr8_functions.R
#
# copyright (c) 2026 - Rob Williams
#
# Small helpers shared by 2_map_bodies.R and 4_analyze.R. Each reads one kind of GN4AI reply or does one calculation.
#

library(jsonlite)

# Values of one trait: data.frame(sample = character, value = numeric), samples without a value left out
read_trait_values <- function(path) {
  trait.values <- fromJSON(path)$data                       # data.frame: name, value (NA where GeneNetwork has none)
  trait.values <- trait.values[!is.na(trait.values$value), ]
  data.frame(sample = trait.values$name, value = as.numeric(trait.values$value))
}

# Case attributes of the aging colony: data.frame(sample, strain, age.days, high.fat (0/1), sex), one row per mouse
read_case_attributes <- function(path) {
  attribute.rows <- fromJSON(path)$data$values               # data.frame: strain (= sample name), case_attributes (data.frame)
  data.frame(sample = attribute.rows$strain,
             strain = attribute.rows$case_attributes$Strain,
             age.days = suppressWarnings(as.numeric(attribute.rows$case_attributes$Age)),
             high.fat = as.numeric(attribute.rows$case_attributes$Tx == "HF"),
             sex = attribute.rows$case_attributes$Sex)
}

# Model: value ~ 1 + age.days + high.fat, fitted over all mice; adjusted value = residual + grand mean
# Returns data.frame(sample, strain, age.days, high.fat, value, adjusted)
adjust_for_age_and_diet <- function(trait.values, case.attributes) {
  mice <- merge(trait.values, case.attributes, by = "sample")
  mice <- mice[complete.cases(mice[, c("value", "age.days", "high.fat")]), ]   # every mouse in the fit has age and diet
  age.diet.fit <- lm(value ~ age.days + high.fat, data = mice)
  mice$adjusted <- residuals(age.diet.fit) + mean(mice$value)
  mice[, c("sample", "strain", "age.days", "high.fat", "value", "adjusted")]
}

# Strain means: named numeric vector, strain -> mean of the values of its samples
strain_means <- function(values, strains) {
  tapply(values, strains, mean)
}

# Strain of a sample name: the aged exon dataset names mice BXD100_1, BXD100_2, ...; other datasets use the strain name
strain_of_sample <- function(sample.names) {
  sub("_[0-9]+$", "", sample.names)
}

# Model: strain mean ~ genotype at one marker (B or D; heterozygous and unknown strains left out), Welch two-sample t test
# Returns a one-row data.frame: strains per class, D minus B (trait units and SD of strain means), P
compare_d_with_b <- function(means.by.strain, genotype.by.strain) {
  genotype <- genotype.by.strain[names(means.by.strain)]     # named character vector: strain -> B, D, H, U or NA
  b.means <- means.by.strain[which(genotype == "B")]
  d.means <- means.by.strain[which(genotype == "D")]
  if (length(b.means) < 3 || length(d.means) < 3) {
    return(data.frame(strains.B = length(b.means), strains.D = length(d.means), D.minus.B = NA, D.minus.B.SD = NA, P = NA))
  }
  d.minus.b <- mean(d.means) - mean(b.means)
  data.frame(strains.B = length(b.means), strains.D = length(d.means), D.minus.B = d.minus.b,
             D.minus.B.SD = d.minus.b / sd(c(b.means, d.means)), P = t.test(d.means, b.means, var.equal = FALSE)$p.value)
}

# Pearson r between two sets of strain means over the strains they share; NA if fewer than 6 are shared
correlation_over_shared_strains <- function(means.a, means.b) {
  shared.strains <- intersect(names(means.a), names(means.b))
  if (length(shared.strains) < 6) return(c(r = NA, strains = length(shared.strains)))
  c(r = cor(means.a[shared.strains], means.b[shared.strains]), strains = length(shared.strains))
}

# Run record, as Danny asked: settings, R version, and md5 of every input and of the code
write_run_info <- function(path, settings, input.files, code.files) {
  lines <- c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")), paste("R:", R.version.string), "", "Settings:",
             paste0("  ", names(settings), " = ", sapply(settings, paste, collapse = ", ")), "", "Inputs (md5):",
             paste0("  ", tools::md5sum(input.files), "  ", input.files), "", "Code (md5):",
             paste0("  ", tools::md5sum(code.files), "  ", code.files))
  writeLines(lines, path)
}
