#
# nominate_bins.R - Bins of Vita loci for a focused pair scan, chosen from main effects only (an example), UM-HET3 mice
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob's idea: "Pick sets of Vita loci by sex AND by age-range of greatest
# effects AND by highest LOD AND smallest confidence interval in terms of protein-coding genes. Pair-scan bins of no more than 6 Vita
# loci. And no more than 3 bins per sex. Using data in Arends nominate three sets per sex as an example. Mainly use main effects and sex
# interaction effect."
# Exploratory. The rule below was written by Claude after the interaction LODs of these mice had been seen; it uses none of them. It reads
# only main-effect LODs, so the choice of loci does not bias an interaction test in the same mice (main effects and interactions are
# separate contrasts in a balanced cross).
# Run from the repository root after tukey_inputs.R and tukey_interactions.R, with no arguments: Rscript UMHET3/nominate_bins.R
#
# The rule:
#  1. A locus enters a sex if its largest LOD in that sex (Supplementary Table 9.2 or 9.3, over all T-ages) is at least ENTRY.LOD.
#  2. Its age class is that of the T-age of that largest LOD (AGE.CLASSES). A bin is one sex and one age class.
#  3. A bin keeps one locus per chromosome (the largest LOD), and at most MAX.LOCI loci, by LOD.
#  4. The bin's anchor is its locus with the fewest protein-coding genes (Supplementary Table 13): the locus where a partner could name a gene.
#  5. Every pair of loci in a bin is tested in that sex, among the mice alive at the start of the age class (test.Tage).
# The model of each test is that of Arends et al. 2026: lifespan = site + cohort + treatment + locus1 + locus2, against the same with
# locus1:locus2 (9 d.f.). Power is as in epistasis_power.R: signal = mice x interaction variance / residual variance.
# Writes, under OUTPUT.DIR: vita_main_effects.txt (one row per locus and sex), bins.txt (one row per nominated pair) and bins_report.txt
#

suppressMessages(library(readxl))

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
TABLE.9 <- "data/local/Arends_Supplementary_Tables_10Apr2026/S_Table_9_Vita_mapping_results_18Aug2025.xlsx"                     # LOD by T-age and marker
TABLE.13 <- "data/local/Arends_Supplementary_Tables_10Apr2026/S_Table_13_Genetic_features_of_Vita_Soma_loci_15Aug2025.xlsx"      # genes per locus
SHEETS <- c(female = "S_Table_9.3_Female", male = "S_Table_9.2_Male", by.sex = "S.Table_9.4_Interaction")
LOCI.FILE <- "UMHET3/inputs/tukey_loci.txt"                                # locus -> marker
MICE.FILE <- "UMHET3/inputs/tukey_mice.txt"                                # one row per mouse: sex (0 female, 1 male), site, cohort, treatment, longevity
PER.SEX.RESULTS.FILE <- "output/UMHET3_tukey/tukey_results.txt"            # the per-sex interaction tests already run (T42, T365, T740, T905)
OUTPUT.DIR <- "output/UMHET3_bins"
ENTRY.LOD <- 3.0                                                           # a filter, not a claim of significance
STRONG.LOD <- 3.74                                                         # genome-wide P = 0.10 for one T-age (permutations, errata draft item A2)
# class: its name; from, to: the T-ages of largest LOD it takes; test.Tage: the survivorship in which its pairs are tested
AGE.CLASSES <- data.frame(class = c("early", "mid", "late"), from = c(35, 365, 740), to = c(364, 739, 1100), test.Tage = c(42, 365, 740))
MAX.LOCI <- 6
ALPHA <- 0.05; TARGET.POWER <- 0.8; MICE.PLANNED <- 25000

# ---- Step 1. Inputs ----------------------------------------------------------------------------------------------------------------------
cellOf <- function(sheet.cells, label) which(sheet.cells == label, arr.ind = TRUE)[1, ]       # the row and column of the first cell holding a label
# readScan returns a matrix: T-ages x markers of LOD
readScan <- function(sheet){
  cells <- as.data.frame(suppressMessages(read_excel(TABLE.9, sheet = sheet, col_names = FALSE, .name_repair = "minimal")))
  corner <- cellOf(cells, "T-age"); columns <- (corner[["col"]] + 1):ncol(cells); rows <- (corner[["row"]] + 1):nrow(cells)
  matrix(suppressWarnings(as.numeric(unlist(cells[rows, columns]))), length(rows), length(columns),
         dimnames = list(sub("> ", "", cells[rows, corner[["col"]]]), as.character(unlist(cells[corner[["row"]], columns]))))
}
scans <- lapply(SHEETS, readScan)                                           # list by sheet of matrices
Tages <- as.numeric(rownames(scans$female))                                 # numeric vector: 35, 50, ..., 1100
loci <- read.table(LOCI.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
vita <- loci[grepl("^Vita", loci$locus), ]                                  # data frame: the 29 Vita loci and their markers
feature.cells <- as.data.frame(suppressMessages(read_excel(TABLE.13, col_names = FALSE, .name_repair = "minimal")))
locus.cell <- cellOf(feature.cells, "Locus"); gene.cell <- cellOf(feature.cells, "protein_coding"); feature.rows <- (locus.cell[["row"]] + 1):nrow(feature.cells)
genes <- setNames(as.numeric(feature.cells[feature.rows, gene.cell[["col"]]]), feature.cells[feature.rows, locus.cell[["col"]]])   # named vector: locus -> protein-coding genes
stopifnot(all(vita$marker %in% colnames(scans$female)), all(vita$locus %in% names(genes)))

# ---- Step 2. Each locus in each sex: its largest LOD and where it lies -----------------------------------------------------------------------
# Returns a one-row data frame. range.from, range.to: the T-ages over which the LOD is within 1 of its largest value.
mainEffectOf <- function(locus, marker, sex){
  lod <- scans[[sex]][, marker]; largest <- which.max(lod); near <- Tages[!is.na(lod) & lod >= lod[largest] - 1]
  by.sex <- scans$by.sex[, marker]                                          # the locus-by-sex LOD; NA throughout for VitaXa
  data.frame(locus = locus, sex = sex, chromosome = sub("^Vita([0-9X]+).*", "\\1", locus), LOD = lod[largest], peak.Tage = Tages[largest], range.from = min(near), range.to = max(near),
             LOD.other.sex = max(scans[[setdiff(c("female", "male"), sex)]][, marker]), LOD.by.sex = if(all(is.na(by.sex))) NA else max(by.sex, na.rm = TRUE), genes = genes[[locus]])
}
main.effects <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(seq_len(nrow(vita)), function(i) mainEffectOf(vita$locus[i], vita$marker[i], sex)))))
main.effects$class <- AGE.CLASSES$class[findInterval(main.effects$peak.Tage, AGE.CLASSES$from)]
dir.create(OUTPUT.DIR, showWarnings = FALSE, recursive = TRUE)
write.table(main.effects, file.path(OUTPUT.DIR, "vita_main_effects.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# ---- Step 3. The bins ---------------------------------------------------------------------------------------------------------------------
# binOf returns the rows of main.effects kept for one sex and age class, largest LOD first, with the anchor marked.
binOf <- function(sex, class){
  eligible <- main.effects[main.effects$sex == sex & main.effects$class == class & main.effects$LOD >= ENTRY.LOD, ]
  eligible <- eligible[order(-eligible$LOD), ]; eligible <- eligible[!duplicated(eligible$chromosome), ]         # one locus per chromosome: the largest LOD
  kept <- head(eligible, MAX.LOCI); kept$anchor <- seq_len(nrow(kept)) == which.min(kept$genes)
  kept
}
bins <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(AGE.CLASSES$class, function(class) binOf(sex, class)))))

# ---- Step 4. The pairs of each bin, and their tests in the mice already typed -----------------------------------------------------------------
per.sex <- read.table(PER.SEX.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
pairsOf <- function(sex, class){
  members <- bins$locus[bins$sex == sex & bins$class == class]
  if(length(members) < 2) return(NULL)
  pair.loci <- t(combn(members, 2)); test.Tage <- AGE.CLASSES$test.Tage[AGE.CLASSES$class == class]
  found <- sapply(seq_len(nrow(pair.loci)), function(i) which(per.sex$sex == c(female = "F", male = "M")[[sex]] & per.sex$Tage == test.Tage &
                    ((per.sex$locus1 == pair.loci[i, 1] & per.sex$locus2 == pair.loci[i, 2]) | (per.sex$locus1 == pair.loci[i, 2] & per.sex$locus2 == pair.loci[i, 1]))))
  data.frame(sex = sex, class = class, test.Tage = test.Tage, locus1 = pair.loci[, 1], locus2 = pair.loci[, 2], gene.pairs = genes[pair.loci[, 1]] * genes[pair.loci[, 2]],
             LOD.now = per.sex$LOD.omnibus[found], df = per.sex$df.omnibus[found], P.now = per.sex$P.omnibus[found])
}
nominated <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(AGE.CLASSES$class, function(class) pairsOf(sex, class)))))
nominated$P.corrected <- pmin(1, nominated$P.now * nrow(nominated))          # Bonferroni over every nominated pair, both sexes
write.table(nominated, file.path(OUTPUT.DIR, "bins.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# ---- Step 5. Power of the design -------------------------------------------------------------------------------------------------------------
mice <- read.table(MICE.FILE, header = TRUE, sep = "\t")
# surveyOf returns c(mice alive now, residual SD after the cofactors) for one sex at one T-age
surveyOf <- function(sex, Tage){
  alive <- mice[mice$sex == c(female = 0, male = 1)[[sex]] & mice$longevity >= Tage, ]
  c(mice = nrow(alive), residual.sd = sigma(lm(longevity ~ factor(site) + factor(cohort) + factor(treatment), data = alive)))
}
signalNeeded <- function(test.df, tests){                                  # the signal (mice x share of variance; no units) that gives TARGET.POWER
  critical <- qchisq(ALPHA / tests, test.df, lower.tail = FALSE)
  uniroot(function(signal) pchisq(critical, test.df, ncp = signal, lower.tail = FALSE) - TARGET.POWER, c(0.1, 1000))$root
}
# the smallest haplotype interaction (difference of differences, days) found with TARGET.POWER: 4 x SD x sqrt(signal / mice)
smallestDays <- function(survey, mice.tested, test.df, tests) 4 * survey[["residual.sd"]] * sqrt(signalNeeded(test.df, tests) / mice.tested)

# ---- Step 6. The report ------------------------------------------------------------------------------------------------------------------------
sink(file.path(OUTPUT.DIR, "bins_report.txt"), split = TRUE)
cat("Bins of Vita loci for a focused pair scan, from main effects only (an example; exploratory). Entry: largest LOD in the sex >= ", ENTRY.LOD, ".\n", sep = "")
cat("Age class by the T-age of the largest LOD: ", paste(sprintf("%s T%d to T%d, tested at T%d", AGE.CLASSES$class, AGE.CLASSES$from, AGE.CLASSES$to, AGE.CLASSES$test.Tage), collapse = "; "), ".\n\n", sep = "")
cat("1. Loci that enter, by sex: ", paste(sprintf("%s %d (of them %d at LOD >= %.2f)", c("female", "male"), sapply(c("female", "male"), function(sex) sum(main.effects$sex == sex & main.effects$LOD >= ENTRY.LOD)),
    sapply(c("female", "male"), function(sex) sum(main.effects$sex == sex & main.effects$LOD >= STRONG.LOD)), STRONG.LOD), collapse = "; "), "\n", sep = "")
cat("\n2. The bins. LOD: largest in the sex; range: T-ages with the LOD within 1 of it; other sex: largest LOD in the other sex; by sex: largest locus-by-sex LOD;\n   genes: protein-coding genes in the locus; * the anchor (fewest genes)\n")
for(sex in c("female", "male")) for(class in AGE.CLASSES$class){
  members <- bins[bins$sex == sex & bins$class == class, ]; survey <- surveyOf(sex, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class])
  cat(sprintf("   %s, %s (tested at T%d; %d mice now, residual SD %.0f days): %d loci, %d pairs\n", sex, class, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class], survey[["mice"]], survey[["residual.sd"]],
              nrow(members), choose(nrow(members), 2)))
  for(row in seq_len(nrow(members))) with(members[row, ], cat(sprintf("      %-8s%s LOD %.2f at T%-4d range T%d to T%d; other sex %.2f; by sex %s; genes %d%s\n", locus, ifelse(anchor, "*", " "), LOD, peak.Tage, range.from, range.to,
                                                                    LOD.other.sex, ifelse(is.na(LOD.by.sex), "  NA", sprintf("%.2f", LOD.by.sex)), genes, ifelse(LOD < STRONG.LOD, "  (below the stronger line)", ""))))
}
tests <- nrow(nominated)
cat("\n3. The design: ", tests, " pairs in all (", sum(nominated$sex == "female"), " female, ", sum(nominated$sex == "male"), " male). LOD needed, Bonferroni over all of them: ",
    sprintf("%.2f", qchisq(ALPHA / tests, 9, lower.tail = FALSE) / (2 * log(10))), " (9 d.f.), ", sprintf("%.2f", qchisq(ALPHA / tests, 1, lower.tail = FALSE) / (2 * log(10))),
    " (1 d.f., one allele contrast named at each locus)\n", sep = "")
cat("   The smallest haplotype interaction (days) found with ", 100 * TARGET.POWER, "% power: now, and with ", MICE.PLANNED, " mice at the same survival\n", sep = "")
for(sex in c("female", "male")) for(class in AGE.CLASSES$class){
  survey <- surveyOf(sex, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class]); later <- survey[["mice"]] * MICE.PLANNED / nrow(mice)
  cat(sprintf("   %-6s %-5s 9 d.f.: now %3.0f, with %d %3.0f | 1 d.f.: now %3.0f, with %d %3.0f\n", sex, class, smallestDays(survey, survey[["mice"]], 9, tests), MICE.PLANNED,
              smallestDays(survey, later, 9, tests), smallestDays(survey, survey[["mice"]], 1, tests), MICE.PLANNED, smallestDays(survey, later, 1, tests)))
}
cat("\n4. The nominated pairs in the mice already typed (9 d.f. test, F-test P; corrected: x ", tests, " pairs). gene pairs: the product of the two loci's gene counts\n", sep = "")
for(row in seq_len(tests)) with(nominated[row, ], cat(sprintf("   %-6s %-5s T%-3d %-8s x %-8s LOD %.2f, P %.4f, corrected %.2f; gene pairs %s\n", sex, class, test.Tage, locus1, locus2, LOD.now, P.now, P.corrected,
                                                              format(gene.pairs, big.mark = ","))))
cat(sprintf("   P < 0.05 in %d of %d pairs (chance: %.1f); smallest corrected P %.2f; mean LOD %.2f (chance 1.95)\n", sum(nominated$P.now < 0.05), tests, 0.05 * tests, min(nominated$P.corrected), mean(nominated$LOD.now)))
sink()
