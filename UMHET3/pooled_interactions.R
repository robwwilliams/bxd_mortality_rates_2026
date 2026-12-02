#
# pooled_interactions.R - The pairwise interaction test of Arends et al. 2026 with the two sexes pooled, UM-HET3 mice
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob: "I am curious what a reanalysis of Arends WITHOUT stratifying by
# sex might detect. We should have better power but at the cost of ignoring sex." Exploratory: the per-sex tests (tukey_interactions.R)
# had been seen, and no pair passes them. This header was written before any pooled result.
# Run from the repository root after tukey_inputs.R and tukey_interactions.R, with no arguments: Rscript UMHET3/pooled_interactions.R
#
# The models, for the mice of both sexes alive at a T-age (T.AGES). MODELS names two:
#   common:  lifespan = sex + site + cohort + treatment + locus1 + locus2 + error             as the paper's Methods write it
#   by.sex:  lifespan = sex x (site + cohort + treatment + locus1 + locus2) + error           cofactors and loci fitted to each sex
# The test adds locus1:locus2 to either model: one interaction, the same in both sexes (9 d.f.). "common" is the plain reading of
# "without stratifying by sex". "by.sex" keeps sex differences in the cofactors and in the main effects out of the error.
# locus1, locus2: the four genotype probabilities at each locus's marker. LOD = (n / 2) log10(RSS without / RSS with the interaction), as
# Danny Arends's (GxG_Mapping.R). P values are from F tests on the test's d.f. Pairs with VitaXa are left out: its genotypes differ in
# kind between the sexes, so one interaction for both sexes is not defined.
#
# What is reported, for each T-age and model:
#  1. a check of both models against plain lm() fits;
#  2. the published pairs and the control pairs (markers far from every Vita and Soma locus, tukey_inputs.R): how many reach COUNT.LOD,
#     how many pass Bonferroni on their own d.f., and the largest LODs;
#  3. permutations with no interaction: the residuals of the model without the interaction are shuffled within sex and site and added
#     back to its fitted values (Freedman & Lane 1983). They give the count at COUNT.LOD expected by chance, and the threshold for the
#     largest LOD of a scan, for the published pairs and for the control pairs.
# Writes, under OUTPUT.DIR: pooled_results.txt (one row per test), pooled_report.txt, permutations/<scan>.txt and pooled_run_info.txt
#

library(parallel); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
INPUT.DIR <- "UMHET3/inputs"                                               # tukey_mice.txt, tukey_genoprobs.txt.gz, tukey_loci.txt, tukey_pairs.txt
PER.SEX.RESULTS.FILE <- "output/UMHET3_tukey/tukey_results.txt"            # the per-sex LODs, shown beside the pooled ones in the report
OUTPUT.DIR <- "output/UMHET3_pooled"
T.AGES <- c(42, 365, 740, 905)                                             # the survivorships of Supplementary Table 12
# cofactors: the formula of the cofactors. loci: how a locus's main effect enters: once (~ 1) or once for each sex (~ sex + 0).
MODELS <- list(common = list(cofactors = ~ sex + site + cohort + treatment + 0, loci = ~ 1),
               by.sex = list(cofactors = ~ sex + sex:site + sex:cohort + sex:treatment + 0, loci = ~ sex + 0))
# the same two models as lm() would be given them, for the check of step 6 (genotypes1, genotypes2: all four genotype probabilities)
LM.FORMULAS <- list(common = longevity ~ sex + site + cohort + treatment + genotypes1 + genotypes2,
                    by.sex = longevity ~ sex * (site + cohort + treatment + genotypes1 + genotypes2))
PERMUTATIONS <- 1000                                                       # per T-age and model
SEED <- 20261202                                                           # scan s uses SEED + s
COUNT.LOD <- 3.8                                                           # the paper's cutoff for an interaction worth attention
CORES <- as.integer(Sys.getenv("SQUIRM_CORES", "4"))                       # pairs run side by side; the results do not depend on this

# ---- Step 1. Inputs --------------------------------------------------------------------------------------------------------------------
mice <- read.table(file.path(INPUT.DIR, "tukey_mice.txt"), header = TRUE, sep = "\t")                       # data frame: one row per mouse; sex 0 female, 1 male
genoprobs <- as.matrix(read.table(gzfile(file.path(INPUT.DIR, "tukey_genoprobs.txt.gz")), header = TRUE, sep = "\t", check.names = FALSE))  # matrix: mice x (marker:genotype)
loci <- read.table(file.path(INPUT.DIR, "tukey_loci.txt"), header = TRUE, sep = "\t", stringsAsFactors = FALSE)
locus.markers <- setNames(loci$marker, loci$locus)                         # named character vector: locus -> marker
pairs <- read.table(file.path(INPUT.DIR, "tukey_pairs.txt"), header = TRUE, sep = "\t", stringsAsFactors = FALSE)   # data frame: one row per per-sex test
marker.of.column <- sub(":.*", "", colnames(genoprobs))                    # character vector: the marker of each genotype-probability column
stopifnot(nrow(mice) == nrow(genoprobs), all(c(pairs$locus1, pairs$locus2) %in% names(locus.markers)))
# tests: data frame, one row per pair and T-age (the female rows of the per-sex list name each pair once), pairs with VitaXa left out
tests <- pairs[pairs$sex == "F" & !(grepl("X", pairs$locus1) | grepl("X", pairs$locus2)), c("locus1", "locus2", "Tage", "type")]
tests$vita.pair <- grepl("^Vita", tests$locus1) & grepl("^Vita", tests$locus2)   # both loci among the Vita loci
tests$control <- tests$type == "Control"                                   # a pair of control markers, not a published test
scans <- expand.grid(Tage = T.AGES, model = names(MODELS), stringsAsFactors = FALSE)   # data frame: the scans, one per T-age and model
scans$scan <- paste0("T", scans$Tage, ".", scans$model)

# ---- Step 2. One scan: its mice, its cofactors and its loci ----------------------------------------------------------------------------------
# Returns list: alive (integer vector: rows of mice), strata (character vector: sex and site of each mouse alive), covariate.basis (matrix:
# an orthonormal basis of the cofactors), covariate.rank, lifespan (matrix, mice alive x 1: days, cofactors removed), loci (list by locus
# of list(genotypes, main): the first three genotype probabilities as they are, and the columns of the locus's main effect with the
# cofactors removed; three probabilities suffice, since the four sum to 1).
removeCovariates <- function(covariate.basis, values) values - covariate.basis %*% crossprod(covariate.basis, values)
buildScan <- function(Tage, model){
  alive <- which(mice$longevity >= Tage)
  factors <- data.frame(sex = factor(mice$sex[alive]), site = factor(mice$site[alive]), cohort = factor(mice$cohort[alive]), treatment = factor(mice$treatment[alive]))
  covariate.qr <- qr(model.matrix(MODELS[[model]]$cofactors, data = factors))
  covariate.basis <- qr.Q(covariate.qr)[, seq_len(covariate.qr$rank), drop = FALSE]
  sex.columns <- model.matrix(MODELS[[model]]$loci, data = factors)         # mice alive x 1 (all ones) for "common"; x 2 (female, male) for "by.sex"
  scan.loci <- lapply(locus.markers, function(marker){
    genotypes <- genoprobs[alive, which(marker.of.column == marker)[1:3], drop = FALSE]
    main <- do.call(cbind, lapply(seq_len(ncol(sex.columns)), function(column) genotypes * sex.columns[, column]))
    list(genotypes = genotypes, main = removeCovariates(covariate.basis, main))
  })
  list(alive = alive, strata = paste(mice$sex[alive], mice$site[alive]), covariate.basis = covariate.basis, covariate.rank = covariate.qr$rank,
       lifespan = removeCovariates(covariate.basis, matrix(mice$longevity[alive], ncol = 1)), loci = scan.loci)
}

# ---- Step 3. One pair: the model without the interaction, and the interaction -----------------------------------------------------------------
# withoutOfPair returns list: basis (orthonormal basis of the two loci's main-effect columns), rank.
withoutOfPair <- function(first, second){
  main.qr <- qr(cbind(first$main, second$main))
  list(basis = qr.Q(main.qr)[, seq_len(main.qr$rank), drop = FALSE], rank = main.qr$rank)
}
# fitWithout: responses is a matrix, mice x responses, cofactors removed. Returns list of matrices: fitted and residuals.
fitWithout <- function(without, responses){
  fitted <- without$basis %*% crossprod(without$basis, responses)
  list(fitted = fitted, residuals = responses - fitted)
}
# interactionOfPair: the nine products of genotype probabilities, the same for both sexes, with everything in the model without them removed.
# Returns list: basis (orthonormal basis of their span), df (its rank: 9).
interactionOfPair <- function(scan, first, second, without){
  products <- do.call(cbind, lapply(1:3, function(genotype) first$genotypes[, genotype] * second$genotypes))
  products <- removeCovariates(scan$covariate.basis, products); products <- products - without$basis %*% crossprod(without$basis, products)
  products.qr <- qr(products)
  list(basis = qr.Q(products.qr)[, seq_len(products.qr$rank), drop = FALSE], df = products.qr$rank)
}
# the RSS with the interaction, for each column of residuals (matrix: mice x responses, residuals of the model without it)
rssWith <- function(interaction, residuals) colSums(residuals^2) - colSums(crossprod(interaction$basis, residuals)^2)
lodOf <- function(mice.alive, rss.smaller.model, rss.larger.model) (mice.alive / 2) * log10(rss.smaller.model / rss.larger.model)

# ---- Step 4. One test ---------------------------------------------------------------------------------------------------------------------------
# Returns a one-row data frame: mice, LOD, df, P (F test).
testPair <- function(scan, locus1, locus2){
  first <- scan$loci[[locus1]]; second <- scan$loci[[locus2]]; mice.alive <- length(scan$alive)
  without <- withoutOfPair(first, second); fit <- fitWithout(without, scan$lifespan); interaction <- interactionOfPair(scan, first, second, without)
  rss.without <- sum(fit$residuals^2); rss.with <- rssWith(interaction, fit$residuals)
  residual.df <- mice.alive - scan$covariate.rank - without$rank - interaction$df     # of the model with the interaction
  F.statistic <- ((rss.without - rss.with) / interaction$df) / (rss.with / residual.df)
  data.frame(mice = mice.alive, LOD = lodOf(mice.alive, rss.without, rss.with), df = interaction$df, P = pf(F.statistic, interaction$df, residual.df, lower.tail = FALSE))
}

# ---- Step 5. The permutations of one scan ----------------------------------------------------------------------------------------------------
# PERMUTATIONS shuffles of the mice (within sex and site) serve every pair of the scan, published and control, so the tests keep their correlations.
# For one pair, with R the residuals of the model without the interaction and R* the same residuals shuffled, the permuted lifespan is
# fitted + R*. Its fitted part lies inside the model without the interaction, and the three bases (cofactors, main effects, interaction)
# are orthonormal and orthogonal to each other, so
#   RSS without = sum(R^2) - sum((cofactor basis' R*)^2) - sum((main-effect basis' R*)^2)
#   RSS with    = RSS without - sum((interaction basis' R*)^2)
# which needs three small cross-products per pair. Step 6 checks this against refitting the permuted lifespans.
# permutedLods returns a numeric vector: the LOD of each permutation, for one pair. shuffles: integer matrix, mice alive x permutations.
shuffleWithin <- function(groups){ index <- seq_along(groups); for(g in unique(groups)){ members <- which(groups == g); index[members] <- members[sample.int(length(members))] }; index }
permutedLods <- function(scan, locus1, locus2, shuffles){
  first <- scan$loci[[locus1]]; second <- scan$loci[[locus2]]; mice.alive <- length(scan$alive)
  without <- withoutOfPair(first, second); real <- fitWithout(without, scan$lifespan); interaction <- interactionOfPair(scan, first, second, without)
  shuffled.residuals <- matrix(real$residuals[shuffles], mice.alive, ncol(shuffles))
  rss.without <- sum(real$residuals^2) - colSums(crossprod(scan$covariate.basis, shuffled.residuals)^2) - colSums(crossprod(without$basis, shuffled.residuals)^2)
  lodOf(mice.alive, rss.without, rss.without - colSums(crossprod(interaction$basis, shuffled.residuals)^2))
}
# the same LODs the long way: each permuted lifespan is built and both models are refitted to it (used only by the check of step 6)
permutedLodsByRefitting <- function(scan, locus1, locus2, shuffles){
  first <- scan$loci[[locus1]]; second <- scan$loci[[locus2]]; mice.alive <- length(scan$alive)
  without <- withoutOfPair(first, second); real <- fitWithout(without, scan$lifespan); interaction <- interactionOfPair(scan, first, second, without)
  permuted <- as.vector(real$fitted) + removeCovariates(scan$covariate.basis, matrix(real$residuals[shuffles], mice.alive, ncol(shuffles)))
  null <- fitWithout(without, permuted)
  lodOf(mice.alive, colSums(null$residuals^2), rssWith(interaction, null$residuals))
}
# permuteScan: for scan s, records for each permutation, among the Vita-Vita pairs, among all published pairs and among the control pairs,
# the largest LOD and the number of LODs at or above COUNT.LOD. Writes one file and returns its name. A scan whose file exists is not run again.
permuteScan <- function(s){
  scan.file <- file.path(OUTPUT.DIR, "permutations", paste0(scans$scan[s], ".txt"))
  if(file.exists(scan.file)) return(scan.file)
  set.seed(SEED + s)
  scan <- buildScan(scans$Tage[s], scans$model[s]); scan.tests <- tests[tests$Tage == scans$Tage[s], ]
  shuffles <- sapply(seq_len(PERMUTATIONS), function(i) shuffleWithin(scan$strata))                     # integer matrix: mice alive x permutations
  lods <- do.call(rbind, mclapply(seq_len(nrow(scan.tests)), function(p) permutedLods(scan, scan.tests$locus1[p], scan.tests$locus2[p], shuffles), mc.cores = CORES))
  stopifnot(is.numeric(lods), nrow(lods) == nrow(scan.tests))                # matrix: tests x permutations
  vita <- lods[scan.tests$vita.pair, , drop = FALSE]; published <- lods[!scan.tests$control, , drop = FALSE]; control <- lods[scan.tests$control, , drop = FALSE]
  write.table(data.frame(scan = scans$scan[s], permutation = seq_len(PERMUTATIONS), largest.vita = apply(vita, 2, max), largest.all = apply(published, 2, max),
                         largest.control = apply(control, 2, max), count.vita = colSums(vita >= COUNT.LOD), count.all = colSums(published >= COUNT.LOD),
                         count.control = colSums(control >= COUNT.LOD)), scan.file, sep = "\t", quote = FALSE, row.names = FALSE)
  scan.file
}

# ---- Step 6. Run: every test, the check against lm(), then the permutations ----------------------------------------------------------------------
started <- Sys.time()
dir.create(file.path(OUTPUT.DIR, "permutations"), showWarnings = FALSE, recursive = TRUE)
results <- do.call(rbind, lapply(seq_len(nrow(scans)), function(s){
  scan <- buildScan(scans$Tage[s], scans$model[s]); scan.tests <- tests[tests$Tage == scans$Tage[s], ]
  cbind(scan.tests, model = scans$model[s], scan = scans$scan[s], do.call(rbind, lapply(seq_len(nrow(scan.tests)), function(p) testPair(scan, scan.tests$locus1[p], scan.tests$locus2[p]))))
}))
# The check: the same LOD and d.f. from lm() fits of the two models as written, for the first published and the first control pair of the
# first and the last T-age. Returns a one-row data frame.
checkAgainstLm <- function(test.row){
  alive <- which(mice$longevity >= test.row$Tage)
  values <- list(longevity = mice$longevity[alive], sex = factor(mice$sex[alive]), site = factor(mice$site[alive]), cohort = factor(mice$cohort[alive]),
                 treatment = factor(mice$treatment[alive]), genotypes1 = genoprobs[alive, marker.of.column == locus.markers[[test.row$locus1]]],
                 genotypes2 = genoprobs[alive, marker.of.column == locus.markers[[test.row$locus2]]])
  lm.without <- lm(LM.FORMULAS[[test.row$model]], data = values); lm.with <- lm(update(LM.FORMULAS[[test.row$model]], . ~ . + genotypes1:genotypes2), data = values)
  data.frame(test.row[c("locus1", "locus2", "scan", "LOD", "df")], LOD.lm = lodOf(length(alive), sum(resid(lm.without)^2), sum(resid(lm.with)^2)), df.lm = lm.with$rank - lm.without$rank,
             P = test.row$P, P.lm = anova(lm.without, lm.with)$`Pr(>F)`[2])
}
check.rows <- unlist(lapply(scans$scan[scans$Tage %in% range(T.AGES)], function(s) c(which(results$scan == s & !results$control)[1], which(results$scan == s & results$control)[1])))
lm.check <- do.call(rbind, lapply(check.rows, function(row) checkAgainstLm(results[row, ])))
stopifnot(max(abs(lm.check$LOD - lm.check$LOD.lm)) < 1e-6, all(lm.check$df == lm.check$df.lm), max(abs(log10(lm.check$P) - log10(lm.check$P.lm))) < 1e-6)

# The check of the shortcut of step 5: five permutations of the first published pair of each model, the short way and by refitting
shortcut.check <- sapply(names(MODELS), function(model){
  scan <- buildScan(T.AGES[1], model); first.test <- tests[tests$Tage == T.AGES[1] & !tests$control, ][1, ]
  set.seed(SEED); shuffles <- sapply(1:5, function(i) shuffleWithin(scan$strata))
  max(abs(permutedLods(scan, first.test$locus1, first.test$locus2, shuffles) - permutedLodsByRefitting(scan, first.test$locus1, first.test$locus2, shuffles)))
})
stopifnot(shortcut.check < 1e-8)

scan.files <- sapply(seq_len(nrow(scans)), permuteScan)
permutations <- do.call(rbind, lapply(scan.files, read.table, header = TRUE, sep = "\t"))         # data frame: one row per scan and permutation
largest.of.scan <- split(permutations$largest.all, permutations$scan)                              # list by scan: the largest LOD of each permutation
# each test's P within its scan: the share of permutations whose largest LOD among the published pairs reaches its LOD
results$P.scan <- mapply(function(lod, scan) (1 + sum(largest.of.scan[[scan]] >= lod)) / (1 + length(largest.of.scan[[scan]])), results$LOD, results$scan)
# the per-sex LODs of the same pair and T-age, for the report
per.sex <- read.table(PER.SEX.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
perSexLod <- function(sex) per.sex$LOD.omnibus[match(paste(results$locus1, results$locus2, results$Tage, sex), paste(per.sex$locus1, per.sex$locus2, per.sex$Tage, per.sex$sex))]
results$LOD.female <- perSexLod("F"); results$LOD.male <- perSexLod("M")
write.table(results, file.path(OUTPUT.DIR, "pooled_results.txt"), sep = "\t", quote = FALSE, row.names = FALSE)
minutes <- as.numeric(difftime(Sys.time(), started, units = "mins"))

# ---- Step 7. The report --------------------------------------------------------------------------------------------------------------------------
families <- list(`Vita-Vita` = results$vita.pair, `all published` = !results$control, control = results$control)   # logical vectors over the tests
chance <- pchisq(2 * log(10) * COUNT.LOD, results$df, lower.tail = FALSE)                                         # each test's chance of reaching COUNT.LOD
sink(file.path(OUTPUT.DIR, "pooled_report.txt"), split = TRUE)
cat("The pairwise interaction test with the sexes pooled, UM-HET3 (exploratory). ", sum(!results$control), " published tests and ", sum(results$control),
    " control tests in ", nrow(scans), " scans (", length(T.AGES), " T-ages x ", length(MODELS), " models). Pairs with VitaXa are left out.\n\n", sep = "")
cat("1. Check against lm(): the LOD, d.f. and P here, and from lm() fits of the two models as written\n")
for(row in seq_len(nrow(lm.check))) cat(sprintf("   %-18s x %-18s %-12s LOD %.6f, lm %.6f; d.f. %d, lm %d; P %.4e, lm %.4e\n", lm.check$locus1[row], lm.check$locus2[row], lm.check$scan[row],
                                                 lm.check$LOD[row], lm.check$LOD.lm[row], lm.check$df[row], lm.check$df.lm[row], lm.check$P[row], lm.check$P.lm[row]))
cat(sprintf("   Permuted LODs, the shortcut of step 5 against refitting: largest difference %.1e (common), %.1e (by.sex)\n", shortcut.check[["common"]], shortcut.check[["by.sex"]]))

cat("\n2. Per scan and family: tests at LOD >= ", COUNT.LOD, " (and what chance gives: from the chi-square of each test's d.f., and the mean and central 95%\n", sep = "")
cat("   of the permutations); tests passing Bonferroni 5% on their own d.f.; the permutation 5% threshold for the largest LOD of the family, and the tests passing it;\n")
cat("   the largest LOD, with its P times the number of tests\n")
for(s in scans$scan) for(family in names(families)){
  in.family <- results$scan == s & families[[family]]; x <- results[in.family, ]; best <- x[which.max(x$LOD), ]
  null <- permutations[permutations$scan == s, ]; suffix <- c(`Vita-Vita` = "vita", `all published` = "all", control = "control")[[family]]
  null.counts <- null[[paste0("count.", suffix)]]; threshold <- quantile(null[[paste0("largest.", suffix)]], 0.95)
  cat(sprintf("   %-12s %-13s %4d tests, %4d mice: LOD >= %.1f %3d (%.1f%%); chance %5.1f%s; Bonferroni %d (LOD %.2f)%s; mean LOD %.2f; largest %.2f (%s x %s; P x tests %.2f)\n",
              s, family, nrow(x), x$mice[1], COUNT.LOD, sum(x$LOD >= COUNT.LOD), 100 * mean(x$LOD >= COUNT.LOD), sum(chance[in.family]),
              sprintf(", permutations %.1f (%.0f to %.0f; %.1f%% of them reach the count seen)", mean(null.counts), quantile(null.counts, 0.025), quantile(null.counts, 0.975),
                      100 * mean(null.counts >= sum(x$LOD >= COUNT.LOD))),
              sum(x$P <= 0.05 / nrow(x)), qchisq(0.05 / nrow(x), 9, lower.tail = FALSE) / (2 * log(10)),
              sprintf("; permutation threshold LOD %.2f, passing %d", threshold, sum(x$LOD >= threshold)),
              mean(x$LOD), best$LOD, best$locus1, best$locus2, min(1, best$P * nrow(x))))
}
cat("\n3. The 12 largest LODs among published pairs, each model (P.scan: the share of permutations whose largest LOD among the published pairs of the scan reaches it;\n")
cat("   LOD F and LOD M: the per-sex LODs of the same pair and T-age, from tukey_interactions.R)\n")
for(model in names(MODELS)){
  published <- which(!results$control & results$model == model)
  for(i in published[order(-results$LOD[published])[1:12]]) cat(sprintf("   %-7s %-8s x %-8s T%-3d LOD %.2f, P %.1e, P.scan %.3f; LOD F %.2f, LOD M %.2f\n", model, results$locus1[i], results$locus2[i],
                                                                         results$Tage[i], results$LOD[i], results$P[i], results$P.scan[i], results$LOD.female[i], results$LOD.male[i]))
}
cat("\n4. The two models against each other: Spearman correlation of their LODs over the published pairs, per T-age\n")
for(Tage in T.AGES){
  common <- results[results$Tage == Tage & results$model == "common" & !results$control, ]; by.sex <- results[results$Tage == Tage & results$model == "by.sex" & !results$control, ]
  stopifnot(identical(paste(common$locus1, common$locus2), paste(by.sex$locus1, by.sex$locus2)))
  cat(sprintf("   T%-3d correlation %.3f; with the per-sex LODs: common %.2f (F) and %.2f (M)\n", Tage, cor(common$LOD, by.sex$LOD, method = "spearman"),
              cor(common$LOD, common$LOD.female, method = "spearman"), cor(common$LOD, common$LOD.male, method = "spearman")))
}
sink()

# ---- Step 8. The run record -------------------------------------------------------------------------------------------------------------------------
input.files <- c(file.path(INPUT.DIR, c("tukey_mice.txt", "tukey_genoprobs.txt.gz", "tukey_loci.txt", "tukey_pairs.txt")), PER.SEX.RESULTS.FILE)
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string),
             paste("Settings: T.AGES", paste(T.AGES, collapse = ","), "MODELS", paste(names(MODELS), collapse = ","), "PERMUTATIONS", PERMUTATIONS,
                   "SEED", SEED, "COUNT.LOD", COUNT.LOD, "CORES", CORES),
             paste("Inputs (md5):", paste(basename(input.files), md5sum(input.files), collapse = "; ")),
             paste("Code (md5): pooled_interactions.R", md5sum("UMHET3/pooled_interactions.R")),
             paste("Tests:", sum(!results$control), "published and", sum(results$control), "control; permutations per scan:", PERMUTATIONS, "; minutes:", round(minutes, 1))),
           file.path(OUTPUT.DIR, "pooled_run_info.txt"))
