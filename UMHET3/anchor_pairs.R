#
# anchor_pairs.R - One anchor locus against the other Vita loci: its interaction tests in the per-sex and the pooled scans, UM-HET3 mice
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob: "Based on other work we have talked about Vita1a is likely to
# involve Atp6v1h, and we would love to use this anchor point AND epistasis to highlight functional pairs."
# Exploratory. No model is fitted: the script reads the tests of tukey_interactions.R (each sex) and pooled_interactions.R (sexes pooled).
# The anchor was named after the interaction LODs of these mice had been published and seen, so nothing here is a confirmation.
# Run from the repository root after those two scripts, with no arguments: Rscript UMHET3/anchor_pairs.R
#
# Each test is the one of Arends et al. 2026: lifespan = cofactors + anchor + partner, against the same with anchor:partner
# (9 d.f.; 3 d.f. for VitaXa). P values are from F tests on those d.f. Three questions:
#  1. does any partner of the anchor pass when only the anchor's partners are counted (Bonferroni over the partners)?
#  2. do the anchor's partners together show more interaction than chance (their test statistics, 2 ln 10 x LOD, summed, against the
#     chi-square on the summed d.f.)?
#  3. does the anchor stand out from the other Vita loci, each taken as an anchor in the same way?
#  4. what do the pairs among the Vita loci with the fewest genes show (TIGHT.LOCI)? Rob: "perhaps trimmed down to those with smaller
#     confidence intervals". A locus with few genes is one where an interaction could point to a gene.
# Writes OUTPUT.FILE
#

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
ANCHOR <- "Vita1a"
PER.SEX.RESULTS.FILE <- "output/UMHET3_tukey/tukey_results.txt"            # one row per test, each sex (tukey_interactions.R)
POOLED.RESULTS.FILE <- "output/UMHET3_pooled/pooled_results.txt"           # one row per test, sexes pooled (pooled_interactions.R)
POOLED.MODEL <- "common"                                                   # the pooled model as the paper's Methods write it
OUTPUT.FILE <- paste0("output/UMHET3_pooled/anchor_", ANCHOR, ".txt")
# named integer vector: Vita locus -> genes in its interval, for the four loci with the fewest (Arends et al. 2026, Supplementary Table 1;
# the other 25 loci hold 143 to 899 genes)
TIGHT.LOCI <- c(Vita1a = 14, Vita1b = 42, Vita14b = 67, Vita15b = 123)
CHISQ.PER.LOD <- 2 * log(10)

# ---- Step 1. The tests among Vita loci, one table for the three analyses -----------------------------------------------------------------
per.sex <- read.table(PER.SEX.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
pooled <- read.table(POOLED.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
per.sex <- per.sex[per.sex$vita.pair, ]; pooled <- pooled[pooled$vita.pair & pooled$model == POOLED.MODEL, ]
# tests: data frame, one row per pair of Vita loci, T-age and analysis ("females", "males", "pooled"): locus1, locus2, Tage, LOD, df, P
tests <- rbind(data.frame(analysis = c(F = "females", M = "males")[per.sex$sex], per.sex[c("locus1", "locus2", "Tage")], LOD = per.sex$LOD.omnibus, df = per.sex$df.omnibus, P = per.sex$P.omnibus),
               data.frame(analysis = "pooled", pooled[c("locus1", "locus2", "Tage", "LOD", "df", "P")]))
vita.loci <- sort(unique(c(tests$locus1, tests$locus2)))                    # character vector: the Vita loci
analyses <- c("females", "males", "pooled"); Tages <- sort(unique(tests$Tage))

# ---- Step 2. One anchor in one analysis at one T-age ---------------------------------------------------------------------------------------
# partnersOf returns a data frame, one row per partner of the anchor (Vita loci on other chromosomes), smallest P first.
partnersOf <- function(anchor, analysis, Tage){
  rows <- tests[(tests$locus1 == anchor | tests$locus2 == anchor) & tests$analysis == analysis & tests$Tage == Tage, ]
  rows$partner <- ifelse(rows$locus1 == anchor, rows$locus2, rows$locus1)
  rows[order(rows$P), c("partner", "LOD", "df", "P")]
}
# summaryOf returns a one-row data frame: partners, the best partner and its P after Bonferroni over the partners, the number of partners
# with P < 0.05, and the set test (the partners' statistics summed).
summaryOf <- function(anchor, analysis, Tage){
  partners <- partnersOf(anchor, analysis, Tage)
  data.frame(anchor = anchor, analysis = analysis, Tage = Tage, partners = nrow(partners), best.partner = partners$partner[1], best.LOD = partners$LOD[1],
             best.P = partners$P[1], best.P.corrected = min(1, partners$P[1] * nrow(partners)), below.05 = sum(partners$P < 0.05),
             P.set = pchisq(sum(CHISQ.PER.LOD * partners$LOD), sum(partners$df), lower.tail = FALSE))
}
# all.anchors: data frame, one row per Vita locus taken as the anchor, analysis and T-age
all.anchors <- do.call(rbind, lapply(vita.loci, function(anchor) do.call(rbind, lapply(analyses, function(analysis) do.call(rbind, lapply(Tages, function(Tage) summaryOf(anchor, analysis, Tage)))))))
all.anchors <- all.anchors[all.anchors$partners > 0, ]                      # VitaXa has no partners in the pooled scan

# ---- Step 3. The report -----------------------------------------------------------------------------------------------------------------------
sink(OUTPUT.FILE, split = TRUE)
cat("The anchor ", ANCHOR, " against the other Vita loci, UM-HET3 (exploratory; no model fitted here). Pooled model: ", POOLED.MODEL, ". Pairs with VitaXa are not in the pooled scan.\n\n", sep = "")
cat("1. ", ANCHOR, " in each analysis and T-age: its best partner, that partner's P after Bonferroni over the partners, the partners with P < 0.05 (chance: 5%),\n", sep = "")
cat("   and the set test of all its partners together\n")
anchor.rows <- all.anchors[all.anchors$anchor == ANCHOR, ]
for(row in seq_len(nrow(anchor.rows))) with(anchor.rows[row, ], cat(sprintf("   %-8s T%-3d %2d partners: best %-8s LOD %.2f, P %.4f, corrected %.2f; P < 0.05 in %d; set test P %.3f\n",
                                                                         analysis, Tage, partners, best.partner, best.LOD, best.P, best.P.corrected, below.05, P.set)))
cat("\n2. Every partner of ", ANCHOR, " at T", Tages[1], ": LOD (P) in females, in males and with the sexes pooled\n", sep = "")
at.base <- lapply(setNames(analyses, analyses), function(analysis) partnersOf(ANCHOR, analysis, Tages[1]))
for(partner in at.base$females$partner){
  cell <- function(analysis){ row <- at.base[[analysis]][at.base[[analysis]]$partner == partner, ]; if(nrow(row) == 0) "      not tested" else sprintf("%5.2f (%.4f)", row$LOD, row$P) }
  cat(sprintf("   %-8s females %s   males %s   pooled %s\n", partner, cell("females"), cell("males"), cell("pooled")))
}
cat("\n3. Every Vita locus as the anchor: ", nrow(all.anchors), " anchor scans (", length(vita.loci), " loci x ", length(analyses), " analyses x ", length(Tages), " T-ages, less VitaXa pooled)\n", sep = "")
cat(sprintf("   Share of anchor scans with set test P < 0.05: %.1f%% (chance: 5%%). Share with a best partner passing Bonferroni over its partners: %.1f%% (chance: 5%%)\n",
            100 * mean(all.anchors$P.set < 0.05), 100 * mean(all.anchors$best.P.corrected < 0.05)))
for(row in seq_len(nrow(anchor.rows))) with(anchor.rows[row, ], cat(sprintf("   %s, %-8s T%-3d: rank %3d of %d by the set test, rank %3d by its best partner\n", ANCHOR, analysis, Tage,
        sum(all.anchors$P.set <= P.set), nrow(all.anchors), sum(all.anchors$best.P.corrected <= best.P.corrected))))
cat("   The five anchor scans with the smallest corrected P of a best partner:\n")
for(row in order(all.anchors$best.P.corrected)[1:5]) with(all.anchors[row, ], cat(sprintf("   %-8s %-8s T%-3d best %-8s LOD %.2f, corrected P %.3f; set test P %.4f\n", anchor, analysis, Tage, best.partner, best.LOD, best.P.corrected, P.set)))
cat("\n4. The pairs among the Vita loci with the fewest genes (", paste(sprintf("%s %d", names(TIGHT.LOCI), TIGHT.LOCI), collapse = ", "), "; on different chromosomes): LOD (P), each T-age\n", sep = "")
tight <- tests[tests$locus1 %in% names(TIGHT.LOCI) & tests$locus2 %in% names(TIGHT.LOCI), ]
tight.pairs <- unique(tight[c("locus1", "locus2")])
for(pair in seq_len(nrow(tight.pairs))) for(analysis in analyses){
  rows <- tight[tight$locus1 == tight.pairs$locus1[pair] & tight$locus2 == tight.pairs$locus2[pair] & tight$analysis == analysis, ]; rows <- rows[order(rows$Tage), ]
  cat(sprintf("   %-8s x %-8s %-8s", tight.pairs$locus1[pair], tight.pairs$locus2[pair], analysis), sprintf(" T%-3d %5.2f (%.3f)", rows$Tage, rows$LOD, rows$P), "\n")
}
cat(sprintf("   %d pairs x %d analyses x %d T-ages = %d tests; smallest P %.4f (x tests = %.2f)\n", nrow(tight.pairs), length(analyses), length(Tages), nrow(tight), min(tight$P), min(1, min(tight$P) * nrow(tight))))
sink()
