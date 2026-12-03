#
# treatment_subgroups.R - Do the Vita loci show in each treatment subgroup of the published UM-HET3 mice, and does treatment change them?
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob, on the bins of nominate_bins.R: "Two other factors: ... 2.
# Replication of loci is ITP drug treatment subgroups. Rapamycin has a pure interaction effect at Vita1a and Vita1b."
# Exploratory. The mice of Arends et al. 2026 have two subgroups only: controls, and mice given one of 21 drugs with no effect of its
# own (NDE). The 22 genotyped mice on an effective drug were removed before mapping, so no mouse here had rapamycin, and this script
# cannot test Rob's rapamycin result. It shows the same two questions in the subgroups that exist.
# Run from the repository root after tukey_inputs.R and nominate_bins.R, with no arguments: Rscript UMHET3/treatment_subgroups.R
#
# The models, within one sex, for the mice alive at the T-age of the locus's largest LOD in that sex:
#   controls:      lifespan = site + cohort + locus + error, against the same without locus (3 d.f.), mice given no drug
#   treated:       the same, mice given a drug with no effect of its own
#   by treatment:  lifespan = site + cohort + treatment + locus + locus:treatment + error, against the same without locus:treatment (3 d.f.)
# locus: the four genotype probabilities at the locus's marker. LOD = (n / 2) log10(RSS smaller model / RSS larger model), as Danny's.
# P values are from F tests. agreement: the correlation, over the four genotypes, of their effects in controls with those in treated mice.
# The T-age was chosen from the main effect in all mice, so the two subgroup LODs are not a fresh replication: they split one result.
# The by-treatment test is a separate contrast and is not biased by that choice.
#
# The two sexes are separate mice, so their by-treatment P values are also combined by Fisher's method (4 d.f.).
# A check on the genotypes: the share of mice called as carrying the paternal D allele at a locus's marker (expected 0.50), by site and
# subgroup. Proximal Chr 1 has faulty paternal calls in one genotyping set (notes/Message_Chr1_genotype_error_2026-10-26.md). Where the
# share differs between controls and treated mice, a locus-by-treatment interaction can come from the calls alone.
#
# Power of a locus-by-drug test with MICE.PLANNED mice: one allele contrast (say paternal D against H) whose effect differs by a number
# of days between the mice on a drug and the other mice of that sex, among the mice alive at a T-age (POWER.TAGES).
#   signal = difference^2 / (4 x residual variance x (1 / mice on the drug + 1 / other mice))        (no units)
# Writes, under OUTPUT.DIR: treatment_subgroups.txt (one row per locus and sex), treatment_subgroups_report.txt and
# treatment_subgroups_run_info.txt
#

library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
INPUT.DIR <- "UMHET3/inputs"                                               # tukey_mice.txt, tukey_genoprobs.txt.gz, tukey_loci.txt (tukey_inputs.R)
MAIN.EFFECTS.FILE <- "output/UMHET3_bins/vita_main_effects.txt"            # one row per locus and sex: the T-age of its largest LOD (nominate_bins.R)
OUTPUT.DIR <- "output/UMHET3_bins"
SEXES <- c(female = 0, male = 1)                                           # the coding of sex in tukey_mice.txt
MICE.PLANNED <- 25000
MICE.ON.DRUG <- c(250, 500, 1000, 2000)                                    # mice of one sex on one drug and alive at the T-age, for the power table
POWER.TAGES <- c(42, 740)                                                  # the survivorships of the power table
ALPHA <- 0.05; TARGET.POWER <- 0.8
LOCUS.DF <- 3
SITES <- c(`1` = "JL", `2` = "UM", `3` = "UT")                             # the coding of site in tukey_mice.txt (by the numbers of mice per site in Supplementary Table 3)
PATERNAL.D <- c("AD", "BD")                                                # the genotypes with the paternal D allele (R/qtl four-way: mother A or B, father C or D)
CHECKED.LOCI <- c("Vita1a", "Vita1b", "Vita2c")                            # the two Vita loci in the faulty region, and one elsewhere for comparison

# ---- Step 1. Inputs ----------------------------------------------------------------------------------------------------------------------
mice <- read.table(file.path(INPUT.DIR, "tukey_mice.txt"), header = TRUE, sep = "\t")                                    # data frame: one row per mouse
genoprobs <- as.matrix(read.table(gzfile(file.path(INPUT.DIR, "tukey_genoprobs.txt.gz")), header = TRUE, sep = "\t", check.names = FALSE))   # matrix: mice x (marker:genotype)
loci <- read.table(file.path(INPUT.DIR, "tukey_loci.txt"), header = TRUE, sep = "\t", stringsAsFactors = FALSE)
main.effects <- read.table(MAIN.EFFECTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
marker.of.column <- sub(":.*", "", colnames(genoprobs))                    # character vector: the marker of each genotype-probability column
stopifnot(nrow(mice) == nrow(genoprobs), all(main.effects$locus %in% loci$locus), all(mice$treatment %in% c(0, 1)))

# ---- Step 2. One locus in one sex ----------------------------------------------------------------------------------------------------------
lodOf <- function(smaller, larger) (nrow(larger$model) / 2) * log10(deviance(smaller) / deviance(larger))
# genotypeEffects returns numeric vector: the four genotypes' effects (days), centered, from a model with the term locus
genotypeEffects <- function(model){ effects <- c(coef(model)[paste0("locus", 1:3)], 0); effects - mean(effects) }
# subgroupsOf returns a one-row data frame for one row of main.effects
subgroupsOf <- function(locus, sex, Tage){
  alive <- which(mice$sex == SEXES[[sex]] & mice$longevity >= Tage)
  frame <- data.frame(lifespan = mice$longevity[alive], site = factor(mice$site[alive]), cohort = factor(mice$cohort[alive]), treatment = factor(mice$treatment[alive]))
  frame$locus <- genoprobs[alive, which(marker.of.column == loci$marker[loci$locus == locus])[1:3], drop = FALSE]; colnames(frame$locus) <- 1:3
  withinSubgroup <- function(treatment){
    rows <- frame[frame$treatment == treatment, ]
    smaller <- lm(lifespan ~ site + cohort, data = rows); larger <- lm(lifespan ~ site + cohort + locus, data = rows)
    list(mice = nrow(rows), LOD = lodOf(smaller, larger), P = anova(smaller, larger)$`Pr(>F)`[2], effects = genotypeEffects(larger))
  }
  controls <- withinSubgroup(0); treated <- withinSubgroup(1)
  smaller <- lm(lifespan ~ site + cohort + treatment + locus, data = frame); larger <- lm(lifespan ~ site + cohort + treatment + locus + locus:treatment, data = frame)
  data.frame(locus = locus, sex = sex, Tage = Tage, mice.controls = controls$mice, mice.treated = treated$mice, LOD.all = lodOf(lm(lifespan ~ site + cohort + treatment, data = frame), smaller),
             LOD.controls = controls$LOD, P.controls = controls$P, LOD.treated = treated$LOD, P.treated = treated$P, agreement = cor(controls$effects, treated$effects),
             LOD.by.treatment = lodOf(smaller, larger), P.by.treatment = anova(smaller, larger)$`Pr(>F)`[2], residual.sd = summary(smaller)$sigma, stringsAsFactors = FALSE)
}
started <- Sys.time()
subgroups <- do.call(rbind, lapply(seq_len(nrow(main.effects)), function(row) subgroupsOf(main.effects$locus[row], main.effects$sex[row], main.effects$peak.Tage[row])))
subgroups$passes.LOD <- main.effects$passes.LOD                           # the locus enters this sex by the LOD rule of nominate_bins.R
subgroups$both <- subgroups$P.controls < ALPHA & subgroups$P.treated < ALPHA
# both.sexes: data frame, one row per locus: Fisher's combination of the by-treatment P values of the two sexes, smallest first
both.sexes <- do.call(rbind, lapply(unique(subgroups$locus), function(locus){
  P <- setNames(subgroups$P.by.treatment[subgroups$locus == locus], subgroups$sex[subgroups$locus == locus])
  data.frame(locus = locus, P.female = P[["female"]], P.male = P[["male"]], P.combined = pchisq(-2 * sum(log(P)), 2 * length(P), lower.tail = FALSE), stringsAsFactors = FALSE)
}))
both.sexes <- both.sexes[order(both.sexes$P.combined), ]
dir.create(OUTPUT.DIR, showWarnings = FALSE, recursive = TRUE)
write.table(subgroups, file.path(OUTPUT.DIR, "treatment_subgroups.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# paternalShareOf returns a data frame, one row per site and one for all sites: the share of paternal D among controls and among treated mice
paternalShareOf <- function(locus){
  columns <- which(marker.of.column == loci$marker[loci$locus == locus]); genotype <- sub(".*:", "", colnames(genoprobs)[columns])
  paternal.D <- rowSums(genoprobs[, columns[genotype %in% PATERNAL.D], drop = FALSE])                 # numeric vector: each mouse's probability of the paternal D allele
  shareIn <- function(rows) c(controls = mean(paternal.D[rows & mice$treatment == 0]), treated = mean(paternal.D[rows & mice$treatment == 1]))
  shares <- rbind(t(sapply(names(SITES), function(site) shareIn(mice$site == site))), shareIn(rep(TRUE, nrow(mice))))
  data.frame(locus = locus, site = c(SITES, "all sites"), shares, row.names = NULL, stringsAsFactors = FALSE)
}
paternal.shares <- do.call(rbind, lapply(CHECKED.LOCI, paternalShareOf))
stopifnot(all(mice$site %in% names(SITES)))

# ---- Step 3. Power of a locus-by-drug test with MICE.PLANNED mice ------------------------------------------------------------------------
# signalFor returns the signal at which a chi-square test on df d.f. at level alpha has TARGET.POWER
signalFor <- function(alpha, df) uniroot(function(signal) pchisq(qchisq(1 - alpha, df), df, ncp = signal, lower.tail = FALSE) - TARGET.POWER, c(0.1, 200))$root
loci.tested <- length(unique(subgroups$locus))                              # one drug in one sex: Bonferroni over the loci
# surveyOf returns c(share of the sex's mice alive at a T-age, residual SD after the cofactors) in the published mice
surveyOf <- function(sex, Tage){
  of.sex <- mice[mice$sex == SEXES[[sex]], ]; alive <- of.sex[of.sex$longevity >= Tage, ]
  c(share.alive = nrow(alive) / nrow(of.sex), residual.sd = sigma(lm(longevity ~ factor(site) + factor(cohort) + factor(treatment), data = alive)))
}
# smallestDifference: the difference (days) of one allele contrast between mice on the drug and the other mice of that sex alive at the T-age,
# found with TARGET.POWER
smallestDifference <- function(on.drug, survey, df) 2 * survey[["residual.sd"]] *
  sqrt(signalFor(ALPHA / loci.tested, df) * (1 / on.drug + 1 / (survey[["share.alive"]] * MICE.PLANNED / 2 - on.drug)))

# ---- Step 4. The report --------------------------------------------------------------------------------------------------------------------
sink(file.path(OUTPUT.DIR, "treatment_subgroups_report.txt"), split = TRUE)
cat("Vita loci in the two treatment subgroups of the published UM-HET3 mice: controls, and mice given a drug with no effect of its own (exploratory).\n")
cat("No mouse here had rapamycin or any other effective drug. Each locus is taken at the T-age of its largest LOD in that sex.\n")
cat("agreement: correlation of the four genotype effects between the subgroups. by treatment: the locus-by-treatment test (3 d.f.). +: enters this sex by the LOD rule.\n\n")
for(sex in names(SEXES)){
  rows <- subgroups[subgroups$sex == sex, ]
  cat(sprintf("%ss (%d to %d controls, %d to %d treated)\n", sex, min(rows$mice.controls), max(rows$mice.controls), min(rows$mice.treated), max(rows$mice.treated)))
  for(row in seq_len(nrow(rows))) with(rows[row, ], cat(sprintf("   %-8s%s T%-4d LOD all %5.2f | controls %5.2f (P %.4f) | treated %5.2f (P %.4f) | agreement %5.2f | by treatment %5.2f (P %.4f)\n", locus,
                                                                ifelse(passes.LOD, "+", " "), Tage, LOD.all, LOD.controls, P.controls, LOD.treated, P.treated, agreement, LOD.by.treatment, P.by.treatment)))
  entered <- rows[rows$passes.LOD, ]
  cat(sprintf("   Of the %d loci that enter: P < %.2f in both subgroups for %d, in one for %d, in neither for %d. Agreement above 0 for %d of them (median %.2f).\n", nrow(entered), ALPHA,
              sum(entered$both), sum(xor(entered$P.controls < ALPHA, entered$P.treated < ALPHA)), sum(entered$P.controls >= ALPHA & entered$P.treated >= ALPHA), sum(entered$agreement > 0),
              median(entered$agreement)))
  cat(sprintf("   By treatment: P < %.2f for %d of %d loci (chance: %.1f); smallest P %.4f (%s), %.2f after Bonferroni over the %d loci.\n\n", ALPHA, sum(rows$P.by.treatment < ALPHA), nrow(rows),
              ALPHA * nrow(rows), min(rows$P.by.treatment), rows$locus[which.min(rows$P.by.treatment)], min(1, min(rows$P.by.treatment) * nrow(rows)), nrow(rows)))
}
cat("Both sexes together: Fisher's combination of the two by-treatment P values (4 d.f.), the three smallest, and each after Bonferroni over the ", nrow(both.sexes), " loci\n", sep = "")
for(row in 1:3) with(both.sexes[row, ], cat(sprintf("   %-8s females P %.4f, males P %.4f, combined P %.4f, corrected %.3f\n", locus, P.female, P.male, P.combined, min(1, P.combined * nrow(both.sexes)))))
cat(sprintf("   The locus with the smallest P is the same in the two sexes; by chance that happens once in %d.\n", nrow(both.sexes)))
cat("\nA check on the genotypes: the share of mice called as carrying the paternal D allele at the locus's marker (expected 0.50)\n")
for(row in seq_len(nrow(paternal.shares))) with(paternal.shares[row, ], cat(sprintf("   %-8s %-9s controls %.2f, treated %.2f\n", locus, site, controls, treated)))
cat("   Where controls and treated mice differ, wrong calls in one subgroup can make a locus-by-treatment interaction by themselves.\n")
cat(sprintf("\nA locus-by-drug test with %s mice: the smallest difference of one allele contrast (days) between mice on a drug and the other mice of that sex,\n", format(MICE.PLANNED, big.mark = ",")))
cat(sprintf("found with %.0f%% power after Bonferroni over %d loci (one drug, one sex), among the mice alive at a T-age.\n", 100 * TARGET.POWER, loci.tested))
for(Tage in POWER.TAGES){
  surveys <- lapply(c(female = "female", male = "male"), function(sex) surveyOf(sex, Tage))
  cat(sprintf("   T%d: residual SD females %.0f days, males %.0f days; alive %.0f%% and %.0f%%\n", Tage, surveys$female[["residual.sd"]], surveys$male[["residual.sd"]], 100 * surveys$female[["share.alive"]],
              100 * surveys$male[["share.alive"]]))
  cat("      mice on the drug    females: 3 d.f.  1 d.f.     males: 3 d.f.  1 d.f.\n")
  for(on.drug in MICE.ON.DRUG) cat(sprintf("      %16s    %15.0f %7.0f %17.0f %7.0f\n", format(on.drug, big.mark = ","), smallestDifference(on.drug, surveys$female, LOCUS.DF),
                                           smallestDifference(on.drug, surveys$female, 1), smallestDifference(on.drug, surveys$male, LOCUS.DF), smallestDifference(on.drug, surveys$male, 1)))
}
sink()

# ---- Step 5. The run record -----------------------------------------------------------------------------------------------------------------
input.files <- c(file.path(INPUT.DIR, c("tukey_mice.txt", "tukey_genoprobs.txt.gz", "tukey_loci.txt")), MAIN.EFFECTS.FILE)
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string),
             paste("Settings: MICE.PLANNED", MICE.PLANNED, "; MICE.ON.DRUG", paste(MICE.ON.DRUG, collapse = " "), "; POWER.TAGES", paste(POWER.TAGES, collapse = " "), "; ALPHA", ALPHA, "; TARGET.POWER", TARGET.POWER),
             paste("Mice:", nrow(mice), "; tests:", nrow(subgroups), "; seconds:", round(as.numeric(difftime(Sys.time(), started, units = "secs")))),
             paste("Inputs (md5):", paste(basename(input.files), md5sum(input.files), collapse = "; ")),
             paste("Code (md5): treatment_subgroups.R", md5sum("UMHET3/treatment_subgroups.R"))), file.path(OUTPUT.DIR, "treatment_subgroups_run_info.txt"))
