#
# nominate_bins.R - Bins of Vita loci for a focused pair scan, chosen from main effects as expected with 25,000 mice (an example), UM-HET3
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob's idea: "Pick sets of Vita loci by sex AND by age-range of greatest
# effects AND by highest LOD AND smallest confidence interval in terms of protein-coding genes. Pair-scan bins of no more than 6 Vita
# loci. And no more than 3 bins per sex. Using data in Arends nominate three sets per sex as an example. Mainly use main effects and sex
# interaction effect." And, on the first version, which chose by today's LODs and intervals: "Select by Arends, but using LODs and
# intervals we expect to have with 25,000 line. The intervals will be much smaller, the LODs much higher." And then: "Two other factors:
# 1. Replication of loci in BXD females and 1.5 BXD confidence interval 2. Replication of loci is ITP drug treatment subgroups. Rapamycin
# has a pure interaction effect at Vita1a and Vita1b. That is a huge mechanistic clue that screams "yep Atp6v1h is a wonderful candidate".
# And Sdhaf4 in Vita1b."
# Exploratory. The rule below was written by Claude after the interaction LODs of these mice had been seen; it uses none of them. It reads
# only main-effect LODs, so the choice of loci does not bias an interaction test in the same mice (main effects and interactions are
# separate contrasts in a balanced cross).
# Run from the repository root after tukey_inputs.R, tukey_interactions.R and bxd_support.R, with no arguments: Rscript UMHET3/nominate_bins.R
#
# The projection, from the mice of Arends et al. 2026 to MICE.PLANNED mice with the same sexes, sites, treatments and survival:
#   signal of a LOD      = 2 ln(10) x LOD - MAIN.DF       (the likelihood ratio statistic less what chance alone gives it; no units)
#   expected signal      = GROWTH x signal                (GROWTH = MICE.PLANNED / mice now: the signal is mice x share of the variance)
#   expected LOD         = (expected signal + MAIN.DF) / (2 ln(10))
#   expected interval    = interval now / GROWTH          (a 1.5-LOD interval is in inverse proportion to the signal of the scan that drew it)
#   expected genes       = protein-coding genes now / GROWTH   (how many, not which: the interval is redrawn about a new peak)
# Each has a cautious end: the same from the lower CONFIDENCE limit of the signal in place of its estimate.
#
# The rule:
#  1. A locus enters a sex if the cautious end of its expected LOD in that sex (from its largest LOD there, Supplementary Table 9.2 or
#     9.3) is at least GENOME.LOD, and its interval is expected to hold at most MAX.GENES protein-coding genes.
#  2. Its age class is that of the T-age of that largest LOD (AGE.CLASSES). A bin is one sex and one age class.
#  3. A bin keeps one locus per chromosome and at most MAX.LOCI loci, taken in this order: loci whose effect a drug changes (DRUG.LOCI:
#     Rob's statement on rapamycin, which no data here can test), then loci replicated in BXD females (bxd_support.R), then the loci
#     expected to hold the fewest genes. The genes of a replicated locus are no more than those its BXD 1.5-LOD interval overlaps.
#  4. The bin's anchor is the first locus kept: the locus where a partner could name a gene.
#  5. Every pair of loci in a bin is tested in that sex, among the mice alive at the start of the age class (test.Tage).
# The model of each test is that of Arends et al. 2026: lifespan = site + cohort + treatment + locus1 + locus2, against the same with
# locus1:locus2 (9 d.f.). Power is as in epistasis_power.R: signal = mice x interaction variance / residual variance.
# VitaXa is left out: males carry one X, so its tests have fewer d.f. (as in pooled_interactions.R).
# Writes, under OUTPUT.DIR: vita_main_effects.txt (one row per locus and sex), bins.txt (one row per nominated pair), bins_report.txt and
# bins_run_info.txt
#

suppressMessages(library(readxl)); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
TABLES <- "data/local/Arends_Supplementary_Tables_10Apr2026"
TABLE.1 <- file.path(TABLES, "S_Table_1_All_genes_in_loci_overview_Excel.xlsx")                       # sheet Table_1_Vita_Loci: peak LOD and interval of each locus
TABLE.9 <- file.path(TABLES, "S_Table_9_Vita_mapping_results_18Aug2025.xlsx")                         # LOD by T-age and marker
TABLE.13 <- file.path(TABLES, "S_Table_13_Genetic_features_of_Vita_Soma_loci_15Aug2025.xlsx")         # genes per locus
SHEETS <- c(female = "S_Table_9.3_Female", male = "S_Table_9.2_Male", by.sex = "S.Table_9.4_Interaction")
LOCI.FILE <- "UMHET3/inputs/tukey_loci.txt"                                # locus -> marker
MICE.FILE <- "UMHET3/inputs/tukey_mice.txt"                                # one row per mouse: sex (0 female, 1 male), site, cohort, treatment, longevity
PER.SEX.RESULTS.FILE <- "output/UMHET3_tukey/tukey_results.txt"            # the per-sex interaction tests already run (T42, T365, T740, T905)
BXD.SUPPORT.FILE <- "output/UMHET3_bins/bxd_support.txt"                   # one row per locus and diet: replicated in BXD females, and the genes its BXD interval overlaps (bxd_support.R)
# Rob, 2 December 2026: "Rapamycin has a pure interaction effect at Vita1a and Vita1b." Not tested here: no mouse of Arends et al. 2026 had rapamycin
DRUG.LOCI <- c("Vita1a", "Vita1b")
OUTPUT.DIR <- "output/UMHET3_bins"
MICE.PLANNED <- 25000
MAIN.DF <- 3                                                               # a main effect in a four-way cross: four genotypes
CONFIDENCE <- 0.90                                                         # the cautious end: the lower limit of a signal at this confidence
GENOME.LOD <- 4.10                                                         # genome-wide 5% line for one T-age, by permutation (errata draft A2: 4.08 to 4.12)
PRINTED.LOD <- 3.95                                                        # the line printed in Arends et al. 2026, for comparison only
MAX.GENES <- 125                                                           # expected protein-coding genes in a locus's interval
# class: its name; from, to: the T-ages of largest LOD it takes; test.Tage: the survivorship in which its pairs are tested
AGE.CLASSES <- data.frame(class = c("early", "mid", "late"), from = c(35, 365, 740), to = c(364, 739, 1100), test.Tage = c(42, 365, 740))
MAX.LOCI <- 6
ALPHA <- 0.05; TARGET.POWER <- 0.8
LADDER <- c(3, 4, 5, 6, 7, 8, 9)                                            # LODs today shown in the report
LOD.TO.LRS <- 2 * log(10)                                                  # likelihood ratio statistic = 4.605 x LOD
CM.PER.MB <- 0.52                                                          # mouse genome average, for the check of step 3 only

# ---- Step 1. Inputs ----------------------------------------------------------------------------------------------------------------------
cellOf <- function(sheet.cells, label) which(sheet.cells == label, arr.ind = TRUE)[1, ]       # the row and column of the first cell holding a label
readCells <- function(file, sheet = 1) as.data.frame(suppressMessages(read_excel(file, sheet = sheet, col_names = FALSE, .name_repair = "minimal")))
# readScan returns a matrix: T-ages x markers of LOD
readScan <- function(sheet){
  cells <- readCells(TABLE.9, sheet)
  corner <- cellOf(cells, "T-age"); columns <- (corner[["col"]] + 1):ncol(cells); rows <- (corner[["row"]] + 1):nrow(cells)
  matrix(suppressWarnings(as.numeric(unlist(cells[rows, columns]))), length(rows), length(columns),
         dimnames = list(sub("> ", "", cells[rows, corner[["col"]]]), as.character(unlist(cells[corner[["row"]], columns]))))
}
scans <- lapply(SHEETS, readScan)                                           # list by sheet of matrices
Tages <- as.numeric(rownames(scans$female))                                 # numeric vector: 35, 50, ..., 1100
loci <- read.table(LOCI.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
vita <- loci[grepl("^Vita[0-9]", loci$locus), ]                             # data frame: the 28 autosomal Vita loci and their markers
feature.cells <- readCells(TABLE.13)
locus.cell <- cellOf(feature.cells, "Locus"); gene.cell <- cellOf(feature.cells, "protein_coding"); feature.rows <- (locus.cell[["row"]] + 1):nrow(feature.cells)
genes <- setNames(as.numeric(feature.cells[feature.rows, gene.cell[["col"]]]), feature.cells[feature.rows, locus.cell[["col"]]])   # named vector: locus -> protein-coding genes
# Table 1 of the paper: each locus's peak LOD (in the scan that drew its interval: combined, female or male) and the size of the interval
locus.cells <- readCells(TABLE.1, "Table_1_Vita_Loci"); header.cell <- cellOf(locus.cells, "Locus"); header <- as.character(unlist(locus.cells[header.cell[["row"]], ]))
locus.rows <- which(grepl("^Vita", locus.cells[, header.cell[["col"]]]) & seq_len(nrow(locus.cells)) > header.cell[["row"]])
published <- data.frame(locus = locus.cells[locus.rows, header.cell[["col"]]], peak.LOD = as.numeric(locus.cells[locus.rows, which(grepl("^Peak +LOD", header))[1]]),
                        interval.Mb = as.numeric(locus.cells[locus.rows, which(header == "Size (Mb)")[1]]), stringsAsFactors = FALSE)
published <- published[match(vita$locus, published$locus), ]                # data frame: one row per autosomal Vita locus, in the order of vita
published$genes <- genes[published$locus]
bxd.support <- read.table(BXD.SUPPORT.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE, quote = "")
bxd.replicated <- bxd.support[bxd.support$replicated, ]                     # data frame: the locus-diet tests that replicate
published$BXD <- published$locus %in% bxd.replicated$locus
published$BXD.genes <- bxd.replicated$genes.in.overlap[match(published$locus, bxd.replicated$locus)]   # genes of the locus that the BXD interval (strain means) overlaps; NA if not replicated
mice <- read.table(MICE.FILE, header = TRUE, sep = "\t")
GROWTH <- MICE.PLANNED / nrow(mice)                                         # numeric: how many times the mice of the paper
stopifnot(all(vita$marker %in% colnames(scans$female)), !anyNA(published[c("peak.LOD", "interval.Mb", "genes")]), all(DRUG.LOCI %in% published$locus))

# ---- Step 2. The projection of a LOD and of an interval -----------------------------------------------------------------------------------
signalOf <- function(lod) pmax(LOD.TO.LRS * lod - MAIN.DF, 0)               # the estimate of a LOD's signal
# cautiousSignalOf: the lower CONFIDENCE limit of the signal: the signal at which a LOD this large would be met in only 1 - CONFIDENCE of experiments
cautiousSignalOf <- function(lod) sapply(LOD.TO.LRS * lod, function(lrs){
  if(pchisq(lrs, MAIN.DF) <= CONFIDENCE) return(0)
  uniroot(function(signal) pchisq(lrs, MAIN.DF, ncp = signal) - CONFIDENCE, c(0, 1000))$root
})
lodOfSignal <- function(signal) (signal + MAIN.DF) / LOD.TO.LRS
published$expected.Mb <- published$interval.Mb / GROWTH
published$expected.genes <- published$genes / GROWTH
# with the BXD interval: a replicated locus holds no more genes than its BXD interval overlaps, today or later
published$genes.with.BXD <- pmin(published$genes, published$BXD.genes, na.rm = TRUE)
published$expected.genes.with.BXD <- pmin(published$expected.genes, published$BXD.genes, na.rm = TRUE)
# the cautious end of an interval: wider by signal / cautious signal, and no wider than the interval now
published$cautious.share <- pmin(1, signalOf(published$peak.LOD) / (GROWTH * cautiousSignalOf(published$peak.LOD)))
published$cautious.genes <- published$genes * published$cautious.share

# ---- Step 3. A check of the interval law on the paper's own intervals ---------------------------------------------------------------------
# With dense markers the expected LOD falls by 1.5 at a recombination fraction of 1.5 x LOD.TO.LRS / (4 x signal) on each side, so the
# interval is 150 x LOD.TO.LRS / (2 x signal) cM wide (345 / signal). Loci at a chromosome end have one side only.
published$model.Mb <- 150 * LOD.TO.LRS / (2 * signalOf(published$peak.LOD)) / CM.PER.MB
interval.law <- lm(log(interval.Mb) ~ log(signalOf(peak.LOD)), data = published)             # the slope should be near -1

# ---- Step 4. Each locus in each sex: its largest LOD, where it lies, and what to expect with MICE.PLANNED mice ------------------------------
# Returns a one-row data frame. range.from, range.to: the T-ages over which the LOD is within 1 of its largest value.
mainEffectOf <- function(locus, marker, sex){
  lod <- scans[[sex]][, marker]; largest <- which.max(lod); near <- Tages[!is.na(lod) & lod >= lod[largest] - 1]; row <- match(locus, published$locus)
  data.frame(locus = locus, sex = sex, chromosome = sub("^Vita([0-9]+).*", "\\1", locus), LOD = lod[largest], peak.Tage = Tages[largest], range.from = min(near), range.to = max(near),
             LOD.other.sex = max(scans[[setdiff(c("female", "male"), sex)]][, marker]), LOD.by.sex = max(scans$by.sex[, marker], na.rm = TRUE),
             expected.LOD = lodOfSignal(GROWTH * signalOf(lod[largest])), cautious.LOD = lodOfSignal(GROWTH * cautiousSignalOf(lod[largest])),
             genes = published$genes[row], interval.Mb = published$interval.Mb[row], expected.Mb = published$expected.Mb[row], expected.genes = published$expected.genes[row],
             cautious.genes = published$cautious.genes[row], drug = locus %in% DRUG.LOCI, BXD = published$BXD[row], genes.with.BXD = published$genes.with.BXD[row],
             expected.genes.with.BXD = published$expected.genes.with.BXD[row])
}
main.effects <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(seq_len(nrow(vita)), function(i) mainEffectOf(vita$locus[i], vita$marker[i], sex)))))
main.effects$class <- AGE.CLASSES$class[findInterval(main.effects$peak.Tage, AGE.CLASSES$from)]
main.effects$passes.LOD <- main.effects$cautious.LOD >= GENOME.LOD
dir.create(OUTPUT.DIR, showWarnings = FALSE, recursive = TRUE)
write.table(main.effects, file.path(OUTPUT.DIR, "vita_main_effects.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# ---- Step 5. The bins ---------------------------------------------------------------------------------------------------------------------
# binOf returns the rows of main.effects that pass the LOD line in one sex and age class, in the order of rule 3 (drug loci, then loci
# replicated in BXD, then fewest expected genes), each with its fate: "kept", "too many genes", "same chromosome as <locus>" or "bin full".
# The anchor is the first kept.
binOf <- function(sex, class){
  candidates <- main.effects[main.effects$sex == sex & main.effects$class == class & main.effects$passes.LOD, ]
  candidates <- candidates[order(!candidates$drug, !candidates$BXD, candidates$expected.genes.with.BXD), ]; candidates$fate <- "kept"
  for(row in seq_len(nrow(candidates))){
    kept.before <- candidates[seq_len(row - 1), ][candidates$fate[seq_len(row - 1)] == "kept", ]
    if(candidates$expected.genes.with.BXD[row] > MAX.GENES) candidates$fate[row] <- "too many genes"
    else if(candidates$chromosome[row] %in% kept.before$chromosome) candidates$fate[row] <- paste("same chromosome as", kept.before$locus[kept.before$chromosome == candidates$chromosome[row]])
    else if(nrow(kept.before) >= MAX.LOCI) candidates$fate[row] <- "bin full"
  }
  candidates$anchor <- seq_len(nrow(candidates)) == match("kept", candidates$fate)
  candidates
}
candidates <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(AGE.CLASSES$class, function(class) binOf(sex, class)))))
bins <- candidates[candidates$fate == "kept", ]

# ---- Step 6. The pairs of each bin, and their tests in the mice already typed -----------------------------------------------------------------
per.sex <- read.table(PER.SEX.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
pairsOf <- function(sex, class){
  members <- bins[bins$sex == sex & bins$class == class, ]
  if(nrow(members) < 2) return(NULL)
  pair.rows <- t(combn(nrow(members), 2)); first <- members[pair.rows[, 1], ]; second <- members[pair.rows[, 2], ]; test.Tage <- AGE.CLASSES$test.Tage[AGE.CLASSES$class == class]
  found <- sapply(seq_len(nrow(pair.rows)), function(i) which(per.sex$sex == c(female = "F", male = "M")[[sex]] & per.sex$Tage == test.Tage &
                    ((per.sex$locus1 == first$locus[i] & per.sex$locus2 == second$locus[i]) | (per.sex$locus1 == second$locus[i] & per.sex$locus2 == first$locus[i]))))
  data.frame(sex = sex, class = class, test.Tage = test.Tage, locus1 = first$locus, locus2 = second$locus, gene.pairs.now = first$genes * second$genes,
             gene.pairs.now.with.BXD = first$genes.with.BXD * second$genes.with.BXD, gene.pairs.expected = first$expected.genes.with.BXD * second$expected.genes.with.BXD, LOD.now = per.sex$LOD.omnibus[found], df = per.sex$df.omnibus[found], P.now = per.sex$P.omnibus[found])
}
nominated <- do.call(rbind, lapply(c("female", "male"), function(sex) do.call(rbind, lapply(AGE.CLASSES$class, function(class) pairsOf(sex, class)))))
nominated$P.corrected <- pmin(1, nominated$P.now * nrow(nominated))          # Bonferroni over every nominated pair, both sexes
write.table(nominated, file.path(OUTPUT.DIR, "bins.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# ---- Step 7. Power of the design -------------------------------------------------------------------------------------------------------------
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

# ---- Step 8. The report ------------------------------------------------------------------------------------------------------------------------
sexes <- c("female", "male"); enters <- main.effects$passes.LOD & main.effects$expected.genes.with.BXD <= MAX.GENES
entryLodFor <- function(line) uniroot(function(lod) lodOfSignal(GROWTH * cautiousSignalOf(lod)) - line, c(1, 6))$root   # the LOD today whose cautious end just reaches a line
entry.LOD <- entryLodFor(GENOME.LOD)
sink(file.path(OUTPUT.DIR, "bins_report.txt"), split = TRUE)
cat("Bins of Vita loci for a focused pair scan, chosen from main effects as expected with ", MICE.PLANNED, " mice (an example; exploratory).\n", sep = "")
cat("Mice now ", nrow(mice), "; growth ", sprintf("%.2f", GROWTH), "-fold. Cautious end: the lower ", 100 * CONFIDENCE, "% limit of each signal.\n\n", sep = "")
cat("1. The projection\n")
cat("   LOD today | expected LOD (cautious end) | interval and genes as a share of today's: expected (cautious end)\n")
for(lod in LADDER) cat(sprintf("   %9.1f | %12.1f (%4.1f) | %3.0f%% (%3.0f%%)\n", lod, lodOfSignal(GROWTH * signalOf(lod)), lodOfSignal(GROWTH * cautiousSignalOf(lod)), 100 / GROWTH,
                               100 * pmin(1, signalOf(lod) / (GROWTH * cautiousSignalOf(lod)))))
cat(sprintf("   A locus's cautious end reaches the genome-wide line (LOD %.2f) in a sex if its largest LOD there today is at least %.2f (%.2f for the printed line of %.2f)\n", GENOME.LOD, entry.LOD,
            entryLodFor(PRINTED.LOD), PRINTED.LOD))
cat(sprintf("   Chance alone gives one test a LOD of 2.0 once in %.0f tests, and a LOD of %.2f once in %.0f (%d d.f.)\n", 1 / pchisq(LOD.TO.LRS * 2, MAIN.DF, lower.tail = FALSE), entry.LOD,
            1 / pchisq(LOD.TO.LRS * entry.LOD, MAIN.DF, lower.tail = FALSE), MAIN.DF))
cat(sprintf("   Intervals of the %d autosomal Vita loci: now %.0f +- %.0f Mb (mean +- SD), median %.0f; expected %.1f +- %.1f Mb, median %.1f (1 / %.2f); cautious end %.0f%% to %.0f%% of the size now\n",
            nrow(published), mean(published$interval.Mb), sd(published$interval.Mb), median(published$interval.Mb), mean(published$expected.Mb), sd(published$expected.Mb), median(published$expected.Mb),
            GROWTH, 100 * min(published$cautious.share), 100 * max(published$cautious.share)))
cat(sprintf("   Protein-coding genes per locus: now median %.0f (%d to %d); expected median %.0f (%.0f to %.0f). Loci with at most %d genes: now %d, expected %d (cautious end %d) of %d\n",
            median(published$genes), min(published$genes), max(published$genes), median(published$expected.genes), min(published$expected.genes), max(published$expected.genes),
            MAX.GENES, sum(published$genes <= MAX.GENES), sum(published$expected.genes <= MAX.GENES), sum(published$cautious.genes <= MAX.GENES), nrow(published)))
cat(sprintf("   Check of the interval law on the paper's intervals: size against signal, slope of the logs %.2f (SE %.2f; the law says -1); size / (345 cM / signal at %.2f cM per Mb): median %.2f, %.2f to %.2f\n",
            coef(interval.law)[2], summary(interval.law)$coefficients[2, 2], CM.PER.MB, median(published$interval.Mb / published$model.Mb), min(published$interval.Mb / published$model.Mb),
            max(published$interval.Mb / published$model.Mb)))
cat("\n2. Loci that enter, by sex: ", paste(sprintf("%s %d (LOD line passed by %d; of them %d expected to hold more than %d genes)", sexes, sapply(sexes, function(sex) sum(enters & main.effects$sex == sex)),
    sapply(sexes, function(sex) sum(main.effects$passes.LOD & main.effects$sex == sex)), sapply(sexes, function(sex) sum(main.effects$passes.LOD & !enters & main.effects$sex == sex)), MAX.GENES), collapse = "; "), "\n", sep = "")
cat("   Under the printed line (LOD ", PRINTED.LOD, ") the loci that pass are ", ifelse(identical(main.effects$cautious.LOD >= PRINTED.LOD, main.effects$passes.LOD), "the same", "NOT the same"), "\n", sep = "")
cat("   Largest LOD today between 2.0 and the entry line (in if their LODs hold up): ", paste(sapply(sexes, function(sex) paste0(sex, " ", paste(main.effects$locus[main.effects$sex == sex & !main.effects$passes.LOD & main.effects$LOD >= 2], collapse = ", "))), collapse = "; "), "\n", sep = "")
# the two added factors: which loci they mark, and whether BXD females replicate the loci that act in UM-HET3 females
female.rows <- main.effects[main.effects$sex == "female", ]
cat("\n   Replicated in BXD females (bxd_support.R): ", paste(sprintf("%s (%s; %d of %d genes in the BXD interval)", bxd.replicated$locus, c(CD = "chow", HF = "high fat")[bxd.replicated$diet],
    bxd.replicated$genes.in.overlap, published$genes[match(bxd.replicated$locus, published$locus)]), collapse = ", "), "\n", sep = "")
cat(sprintf("   Of the %d loci that pass the LOD line in UM-HET3 females, %d are replicated in BXD females; of the %d that do not, %d (Fisher's exact test, one-sided P %.3f)\n", sum(female.rows$passes.LOD),
            sum(female.rows$passes.LOD & female.rows$BXD), sum(!female.rows$passes.LOD), sum(!female.rows$passes.LOD & female.rows$BXD),
            fisher.test(table(factor(female.rows$passes.LOD, c(FALSE, TRUE)), factor(female.rows$BXD, c(FALSE, TRUE))), alternative = "greater")$p.value))
cat("   Loci whose effect a drug changes (Rob's statement on rapamycin; not tested here): ", paste(DRUG.LOCI, collapse = ", "), "\n", sep = "")
cat("\n3. The bins. LOD: largest in the sex today -> expected (cautious end); range: T-ages with the LOD within 1 of it; other sex: largest LOD in the other sex;\n   by sex: largest locus-by-sex LOD; genes: protein-coding genes in the interval today -> expected (cautious end); * the anchor (first kept);\n   [drug]: a drug changes its effect (Rob); [BXD n]: replicated in BXD females, n genes in the BXD interval. Order: drug, BXD, fewest expected genes\n")
for(sex in sexes) for(class in AGE.CLASSES$class){
  listed <- candidates[candidates$sex == sex & candidates$class == class, ]; members <- listed[listed$fate == "kept", ]; survey <- surveyOf(sex, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class])
  cat(sprintf("   %s, %s (tested at T%d; %d mice now, residual SD %.0f days): %d loci, %d pairs\n", sex, class, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class], survey[["mice"]], survey[["residual.sd"]],
              nrow(members), choose(nrow(members), 2)))
  for(row in seq_len(nrow(listed))) with(listed[row, ], cat(sprintf("      %-8s%s LOD %.2f -> %4.1f (%4.1f) at T%-4d range T%d to T%d; other sex %.2f; by sex %.2f; genes %3d -> %3.0f (%3.0f)%s%s%s\n", locus, ifelse(anchor, "*", " "), LOD,
                                                                  expected.LOD, cautious.LOD, peak.Tage, range.from, range.to, LOD.other.sex, LOD.by.sex, genes, expected.genes, cautious.genes,
                                                                  ifelse(drug, " [drug]", ""), ifelse(BXD, sprintf(" [BXD %d]", genes.with.BXD), ""), ifelse(fate == "kept", "", paste0("   LEFT OUT: ", fate)))))
}
tests <- nrow(nominated)
cat("\n4. The design: ", tests, " pairs in all (", sum(nominated$sex == "female"), " female, ", sum(nominated$sex == "male"), " male). LOD needed, Bonferroni over all of them: ",
    sprintf("%.2f", qchisq(ALPHA / tests, 9, lower.tail = FALSE) / LOD.TO.LRS), " (9 d.f.), ", sprintf("%.2f", qchisq(ALPHA / tests, 1, lower.tail = FALSE) / LOD.TO.LRS),
    " (1 d.f., one allele contrast named at each locus)\n", sep = "")
cat("   The smallest haplotype interaction (days) found with ", 100 * TARGET.POWER, "% power: now, and with ", MICE.PLANNED, " mice at the same survival\n", sep = "")
for(sex in sexes) for(class in AGE.CLASSES$class){
  survey <- surveyOf(sex, AGE.CLASSES$test.Tage[AGE.CLASSES$class == class]); later <- survey[["mice"]] * GROWTH
  cat(sprintf("   %-6s %-5s 9 d.f.: now %3.0f, with %d %3.0f | 1 d.f.: now %3.0f, with %d %3.0f\n", sex, class, smallestDays(survey, survey[["mice"]], 9, tests), MICE.PLANNED,
              smallestDays(survey, later, 9, tests), smallestDays(survey, survey[["mice"]], 1, tests), MICE.PLANNED, smallestDays(survey, later, 1, tests)))
}
cat("\n5. The nominated pairs in the mice already typed (9 d.f. test, F-test P; corrected: x ", tests, " pairs). gene pairs: the product of the two loci's gene counts,\n   today -> today with the BXD intervals -> expected\n", sep = "")
for(row in seq_len(tests)) with(nominated[row, ], cat(sprintf("   %-6s %-5s T%-3d %-8s x %-8s LOD %.2f, P %.4f, corrected %.2f; gene pairs %7s -> %7s -> %5s\n", sex, class, test.Tage, locus1, locus2, LOD.now, P.now, P.corrected,
                                                              format(gene.pairs.now, big.mark = ","), format(gene.pairs.now.with.BXD, big.mark = ","), format(round(gene.pairs.expected), big.mark = ","))))
cat(sprintf("   P < 0.05 in %d of %d pairs (chance: %.1f); smallest corrected P %.2f; mean LOD %.2f (chance 1.95)\n", sum(nominated$P.now < 0.05), tests, 0.05 * tests, min(nominated$P.corrected), mean(nominated$LOD.now)))
with.BXD <- nominated[nominated$gene.pairs.now.with.BXD < nominated$gene.pairs.now, ]     # the pairs that hold a locus replicated in BXD
cat(sprintf("   The %d pairs with a locus replicated in BXD: gene pairs today median %s; with the BXD intervals %s\n", nrow(with.BXD), format(median(with.BXD$gene.pairs.now), big.mark = ","),
            format(median(with.BXD$gene.pairs.now.with.BXD), big.mark = ",")))
cat(sprintf("   Gene pairs per nominated pair: today median %s (%s to %s); expected median %s (%s to %s)\n", format(median(nominated$gene.pairs.now), big.mark = ","), format(min(nominated$gene.pairs.now), big.mark = ","),
            format(max(nominated$gene.pairs.now), big.mark = ","), format(round(median(nominated$gene.pairs.expected)), big.mark = ","), format(round(min(nominated$gene.pairs.expected)), big.mark = ","),
            format(round(max(nominated$gene.pairs.expected)), big.mark = ",")))
sink()

# ---- Step 9. The run record ---------------------------------------------------------------------------------------------------------------------
input.files <- c(TABLE.1, TABLE.9, TABLE.13, LOCI.FILE, MICE.FILE, PER.SEX.RESULTS.FILE, BXD.SUPPORT.FILE)
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string, "- readxl", as.character(packageVersion("readxl"))),
             paste("Settings: MICE.PLANNED", MICE.PLANNED, "MAIN.DF", MAIN.DF, "CONFIDENCE", CONFIDENCE, "GENOME.LOD", GENOME.LOD, "PRINTED.LOD", PRINTED.LOD, "MAX.GENES", MAX.GENES, "MAX.LOCI", MAX.LOCI,
                   "ALPHA", ALPHA, "TARGET.POWER", TARGET.POWER, "CM.PER.MB", CM.PER.MB, "DRUG.LOCI", paste(DRUG.LOCI, collapse = " ")),
             paste("Age classes:", paste(sprintf("%s T%d to T%d tested at T%d", AGE.CLASSES$class, AGE.CLASSES$from, AGE.CLASSES$to, AGE.CLASSES$test.Tage), collapse = "; ")),
             paste("Inputs (md5):", paste(basename(input.files), md5sum(input.files), collapse = "; ")),
             paste("Code (md5): nominate_bins.R", md5sum("UMHET3/nominate_bins.R")),
             paste("Bins:", nrow(bins), "loci in", length(unique(paste(bins$sex, bins$class))), "bins;", nrow(nominated), "pairs")), file.path(OUTPUT.DIR, "bins_run_info.txt"))
