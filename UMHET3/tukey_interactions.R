#
# tukey_interactions.R - Tukey's one-degree-of-freedom test for interaction between pairs of Vita and Soma loci in UM-HET3 mice
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 30 November 2026. Rob: "And if practical for you, please do run the Tukey's test for
# interactions." Exploratory: the published interaction LODs (Arends et al. 2026, Supplementary Table 12) had been seen, and they match
# chance on their 9 d.f. This header was written before any Tukey result.
# Run from the repository root after tukey_inputs.R, with no arguments: Rscript UMHET3/tukey_interactions.R
#
# The models, within one sex, for the mice alive at a T-age (the eight scans of Supplementary Table 12: T42, T365, T740 and T905):
#   additive:  lifespan = site + cohort + treatment + locus1 + locus2 + error
#   omnibus:   additive + locus1:locus2                   Danny Arends's test (GxG_Mapping.R); 9 d.f. for two autosomal loci
#   Tukey:     additive + gamma x (effect1 x effect2)     Tukey (1949); 1 d.f.
# locus1, locus2: the four genotype probabilities at each locus's marker. effect1, effect2: each mouse's fitted locus effect from the
# additive model. gamma > 0: the long-lived genotypes at one locus widen the genotype differences at the other; gamma < 0: they narrow them.
# LOD = (n / 2) log10(RSS additive / RSS larger model), as Danny's. P values are from F tests on each test's own degrees of freedom.
# Tukey's test sees an interaction only where it scales with the two main effects; it cannot see one between loci without main effects.
#
# What is reported:
#  1. the omnibus LODs against the published ones (a check that the model here is Danny's), and their P values on their own d.f.;
#  2. the same tests on control markers far from every Vita and Soma locus (tukey_inputs.R). Rob, 30 November 2026: "If we selected 59
#     markers NOT linked at all to Vita or Soma loci and asked if they had significant interactions using our INCORRECT methods, would we
#     see approximately the same number of epistatic interactions and the same strong male sex bias and the same lack of overlap";
#  3. Tukey's test for the 11,768 published tests and the control tests, on lifespan in days and on its normal scores (an interaction that
#     a change of scale removes is not epistasis);
#  4. permutations with no interaction: the additive model's residuals are shuffled within site and added back to its fitted values
#     (Freedman & Lane 1983), so the main effects stay and any interaction is broken. They give the number of published pairs that reach
#     COUNT.LOD by chance, and the threshold for the largest Tukey LOD in a scan.
# Writes, under OUTPUT.DIR: tukey_results.txt (one row per test), tukey_report.txt, permutations/chunk_*.txt and tukey_run_info.txt
#

library(parallel); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
INPUT.DIR <- "UMHET3/inputs"                                               # tukey_mice.txt, tukey_genoprobs.txt.gz, tukey_loci.txt, tukey_pairs.txt
OUTPUT.DIR <- "output/UMHET3_tukey"
SCALES <- c("days", "normal.score")                                        # lifespan as it is, and as normal scores within the scan
N.CHUNKS <- 20                                                             # permutations: N.CHUNKS x PERMUTATIONS.PER.CHUNK per scan and scale
PERMUTATIONS.PER.CHUNK <- 50
SEED <- 20261130                                                           # chunk k uses SEED + k
COUNT.LOD <- 3.8                                                           # the paper's cutoff for an interaction worth attention
CORES <- as.integer(Sys.getenv("SQUIRM_CORES", "4"))                       # chunks run side by side; the results do not depend on this

# ---- Step 1. Inputs --------------------------------------------------------------------------------------------------------------------
mice <- read.table(file.path(INPUT.DIR, "tukey_mice.txt"), header = TRUE, sep = "\t")                       # data frame: one row per mouse
genoprobs <- as.matrix(read.table(gzfile(file.path(INPUT.DIR, "tukey_genoprobs.txt.gz")), header = TRUE, sep = "\t", check.names = FALSE))  # matrix: mice x (marker:genotype)
loci <- read.table(file.path(INPUT.DIR, "tukey_loci.txt"), header = TRUE, sep = "\t", stringsAsFactors = FALSE)
locus.markers <- setNames(loci$marker, loci$locus)                         # named character vector: locus -> marker
pairs <- read.table(file.path(INPUT.DIR, "tukey_pairs.txt"), header = TRUE, sep = "\t", stringsAsFactors = FALSE)   # data frame: one row per published test
marker.of.column <- sub(":.*", "", colnames(genoprobs))                    # character vector: the marker of each genotype-probability column
stopifnot(nrow(mice) == nrow(genoprobs), all(c(pairs$locus1, pairs$locus2) %in% names(locus.markers)))
pairs$scan <- paste(pairs$sex, pairs$Tage, sep = ".")                      # "F.42" ... "M.905"
pairs$vita.pair <- grepl("^Vita", pairs$locus1) & grepl("^Vita", pairs$locus2)   # both loci among the 29 Vita loci (387 pairs per scan)
pairs$X.pair <- grepl("X", pairs$locus1) | grepl("X", pairs$locus2)
pairs$control <- pairs$type == "Control"                                   # a pair of control markers, not a published test
scans <- unique(pairs[order(pairs$sex, pairs$Tage), c("scan", "sex", "Tage")])   # data frame: the eight scans

# ---- Step 2. One scan: its mice, its responses and its covariates ---------------------------------------------------------------------------
# Returns list: alive (integer vector: rows of mice), site (vector: site of each mouse alive), covariate.basis (matrix: an orthonormal
# basis of site + cohort + treatment), responses (matrix: mice alive x SCALES), loci (list by locus of list(raw, adjusted): the first three
# genotype probabilities, as they are and with the covariates removed; three suffice, since the four sum to 1).
removeCovariates <- function(covariate.basis, values) values - covariate.basis %*% crossprod(covariate.basis, values)
buildScan <- function(sex, Tage){
  alive <- which(mice$sex == c(F = 0, M = 1)[sex] & mice$longevity >= Tage)
  factors <- data.frame(site = factor(mice$site[alive]), cohort = factor(mice$cohort[alive]), treatment = factor(mice$treatment[alive]))
  covariate.qr <- qr(model.matrix(~ site + cohort + treatment + 0, data = factors))
  covariate.basis <- qr.Q(covariate.qr)[, seq_len(covariate.qr$rank), drop = FALSE]
  lifespan <- mice$longevity[alive]
  responses <- cbind(days = lifespan, normal.score = qnorm((rank(lifespan) - 0.5) / length(lifespan)))[, SCALES, drop = FALSE]
  scan.loci <- lapply(locus.markers, function(marker){
    raw <- genoprobs[alive, which(marker.of.column == marker)[1:3], drop = FALSE]
    list(raw = raw, adjusted = removeCovariates(covariate.basis, raw))
  })
  list(alive = alive, site = mice$site[alive], covariate.basis = covariate.basis, covariate.rank = covariate.qr$rank, responses = responses, loci = scan.loci)
}

# ---- Step 3. The additive model of one pair, and Tukey's test for any set of responses -------------------------------------------------------
# additiveOfPair returns list: qr (of the six adjusted genotype columns), basis (orthonormal basis of their span), rank.
additiveOfPair <- function(first, second){
  additive.qr <- qr(cbind(first$adjusted, second$adjusted))
  list(qr = additive.qr, basis = qr.Q(additive.qr)[, seq_len(additive.qr$rank), drop = FALSE], rank = additive.qr$rank)
}
# tukeyOfResponses: adjusted.responses is a matrix, mice x responses, with the covariates already removed.
# Returns list of vectors, one value per response: rss.additive, rss.tukey, gamma; and matrices, mice x responses: fitted and residuals
# of the additive model, effect1 and effect2.
tukeyOfResponses <- function(scan, first, second, additive, adjusted.responses){
  coefficients <- qr.coef(additive$qr, adjusted.responses); coefficients[is.na(coefficients)] <- 0     # 6 x responses; NA where a column is redundant
  effect1 <- first$raw %*% coefficients[1:3, , drop = FALSE]               # mice x responses: each mouse's fitted effect of locus 1
  effect2 <- second$raw %*% coefficients[4:6, , drop = FALSE]
  fitted <- additive$basis %*% crossprod(additive$basis, adjusted.responses)
  residuals <- adjusted.responses - fitted
  tukey.term <- removeCovariates(scan$covariate.basis, effect1 * effect2)   # the product, with everything in the additive model removed
  tukey.term <- tukey.term - additive$basis %*% crossprod(additive$basis, tukey.term)
  term.ss <- colSums(tukey.term^2); gamma <- colSums(tukey.term * residuals) / term.ss
  rss.additive <- colSums(residuals^2)
  list(rss.additive = rss.additive, rss.tukey = rss.additive - gamma^2 * term.ss, gamma = gamma, fitted = fitted, residuals = residuals, effect1 = effect1, effect2 = effect2)
}
lodOf <- function(mice.alive, rss.smaller.model, rss.larger.model) (mice.alive / 2) * log10(rss.smaller.model / rss.larger.model)
# omnibusOfPair: the nine products of genotype probabilities, with everything in the additive model removed.
# Returns list: basis (orthonormal basis of their span), df (its rank: 9 for two autosomal loci).
omnibusOfPair <- function(scan, first, second, additive){
  products <- do.call(cbind, lapply(1:3, function(genotype) first$raw[, genotype] * second$raw))
  products <- removeCovariates(scan$covariate.basis, products); products <- products - additive$basis %*% crossprod(additive$basis, products)
  products.qr <- qr(products)
  list(basis = qr.Q(products.qr)[, seq_len(products.qr$rank), drop = FALSE], df = products.qr$rank)
}
# the omnibus model's RSS for each column of residuals (matrix: mice x responses, residuals of the additive model)
rssOmnibus <- function(omnibus, residuals) colSums(residuals^2) - colSums(crossprod(omnibus$basis, residuals)^2)

# ---- Step 4. One published test: the omnibus test (days) and Tukey's test (each scale) -----------------------------------------------------------
# Returns a one-row data frame.
testPair <- function(scan, locus1, locus2){
  first <- scan$loci[[locus1]]; second <- scan$loci[[locus2]]; mice.alive <- length(scan$alive)
  additive <- additiveOfPair(first, second)
  tukey <- tukeyOfResponses(scan, first, second, additive, removeCovariates(scan$covariate.basis, scan$responses))
  residual.df <- mice.alive - scan$covariate.rank - additive$rank          # of the additive model
  omnibus <- omnibusOfPair(scan, first, second, additive); df.omnibus <- omnibus$df                      # the omnibus test, on days
  rss.additive.days <- tukey$rss.additive[["days"]]; rss.omnibus <- rssOmnibus(omnibus, tukey$residuals[, "days", drop = FALSE])[["days"]]
  F.omnibus <- ((rss.additive.days - rss.omnibus) / df.omnibus) / (rss.omnibus / (residual.df - df.omnibus))
  F.tukey <- (tukey$rss.additive - tukey$rss.tukey) / (tukey$rss.tukey / (residual.df - 1))             # one per scale
  out <- data.frame(mice = mice.alive, LOD.omnibus = lodOf(mice.alive, rss.additive.days, rss.omnibus), df.omnibus = df.omnibus,
                    P.omnibus = pf(F.omnibus, df.omnibus, residual.df - df.omnibus, lower.tail = FALSE),
                    spread1.days = diff(range(tukey$effect1[, "days"])), spread2.days = diff(range(tukey$effect2[, "days"])))   # largest minus smallest fitted locus effect
  for(scale in SCALES){
    out[[paste0("LOD.tukey.", scale)]] <- lodOf(mice.alive, tukey$rss.additive[[scale]], tukey$rss.tukey[[scale]])
    out[[paste0("P.tukey.", scale)]] <- pf(F.tukey[[scale]], 1, residual.df - 1, lower.tail = FALSE)
    out[[paste0("gamma.", scale)]] <- tukey$gamma[[scale]]
  }
  out
}

# ---- Step 5. One chunk of permutations ---------------------------------------------------------------------------------------------------------
# For every scan and scale, PERMUTATIONS.PER.CHUNK permutations of the published pairs; each records, among the Vita-Vita pairs and among
# all pairs of the scan, the largest Tukey LOD and the number of omnibus LODs at or above COUNT.LOD. One shuffle of the mice (within
# site) serves every pair of a scan, so the tests keep their correlations.
# Writes one file and returns its name. A chunk whose file exists is not run again.
shuffleWithin <- function(groups){ index <- seq_along(groups); for(g in unique(groups)){ members <- which(groups == g); index[members] <- members[sample.int(length(members))] }; index }
runChunk <- function(chunk){
  chunk.file <- file.path(OUTPUT.DIR, "permutations", sprintf("chunk_%02d.txt", chunk))
  if(file.exists(chunk.file)) return(chunk.file)
  set.seed(SEED + chunk)
  rows <- NULL
  for(s in seq_len(nrow(scans))){
    scan <- buildScan(scans$sex[s], scans$Tage[s]); scan.pairs <- pairs[pairs$scan == scans$scan[s] & !pairs$control, ]; mice.alive <- length(scan$alive)
    shuffles <- sapply(seq_len(PERMUTATIONS.PER.CHUNK), function(i) shuffleWithin(scan$site))            # integer matrix: mice alive x permutations
    adjusted.responses <- removeCovariates(scan$covariate.basis, scan$responses)
    largest <- array(0, c(PERMUTATIONS.PER.CHUNK, length(SCALES), 2), list(NULL, SCALES, c("vita", "all"))); count <- largest
    for(p in seq_len(nrow(scan.pairs))){
      first <- scan$loci[[scan.pairs$locus1[p]]]; second <- scan$loci[[scan.pairs$locus2[p]]]; additive <- additiveOfPair(first, second)
      real <- tukeyOfResponses(scan, first, second, additive, adjusted.responses); omnibus <- omnibusOfPair(scan, first, second, additive)
      for(scale in SCALES){
        shuffled.residuals <- matrix(real$residuals[, scale][shuffles], mice.alive, PERMUTATIONS.PER.CHUNK)
        permuted <- real$fitted[, scale] + removeCovariates(scan$covariate.basis, shuffled.residuals)   # mice alive x permutations
        null <- tukeyOfResponses(scan, first, second, additive, permuted)
        lod <- lodOf(mice.alive, null$rss.additive, null$rss.tukey)
        reaches <- lodOf(mice.alive, null$rss.additive, rssOmnibus(omnibus, null$residuals)) >= COUNT.LOD
        families <- c("vita", "all")[c(scan.pairs$vita.pair[p], TRUE)]       # the families this pair belongs to
        largest[, scale, families] <- pmax(largest[, scale, families], lod); count[, scale, families] <- count[, scale, families] + reaches
      }
    }
    for(scale in SCALES) rows <- rbind(rows, data.frame(scan = scans$scan[s], scale = scale, chunk = chunk, permutation = seq_len(PERMUTATIONS.PER.CHUNK),
                                                        largest.vita = largest[, scale, "vita"], largest.all = largest[, scale, "all"],
                                                        count.vita = count[, scale, "vita"], count.all = count[, scale, "all"]))
  }
  write.table(rows, chunk.file, sep = "\t", quote = FALSE, row.names = FALSE)
  chunk.file
}

# ---- Step 6. Run: every published test, then the permutations -------------------------------------------------------------------------------------
started <- Sys.time()
dir.create(file.path(OUTPUT.DIR, "permutations"), showWarnings = FALSE, recursive = TRUE)
results <- do.call(rbind, lapply(seq_len(nrow(scans)), function(s){
  scan <- buildScan(scans$sex[s], scans$Tage[s]); scan.pairs <- pairs[pairs$scan == scans$scan[s], ]
  cbind(scan.pairs, do.call(rbind, lapply(seq_len(nrow(scan.pairs)), function(p) testPair(scan, scan.pairs$locus1[p], scan.pairs$locus2[p]))))
}))
chunk.files <- unlist(mclapply(seq_len(N.CHUNKS), runChunk, mc.cores = CORES, mc.preschedule = FALSE))
stopifnot(length(chunk.files) == N.CHUNKS, all(file.exists(chunk.files)))
permutations <- do.call(rbind, lapply(chunk.files, read.table, header = TRUE, sep = "\t"))        # data frame: one row per scan, scale and permutation
for(scale in SCALES){                                                       # each test's P within its scan: the share of permutations whose largest LOD reaches it
  largest <- split(permutations$largest.all[permutations$scale == scale], permutations$scan[permutations$scale == scale])
  results[[paste0("P.scan.", scale)]] <- mapply(function(lod, scan) (1 + sum(largest[[scan]] >= lod)) / (1 + length(largest[[scan]])), results[[paste0("LOD.tukey.", scale)]], results$scan)
}
write.table(results, file.path(OUTPUT.DIR, "tukey_results.txt"), sep = "\t", quote = FALSE, row.names = FALSE)
minutes <- as.numeric(difftime(Sys.time(), started, units = "mins"))

# ---- Step 7. The report --------------------------------------------------------------------------------------------------------------------------
families <- list(`Vita-Vita` = results$vita.pair, `all published` = !results$control, control = results$control)   # logical vectors over the tests
chance <- pchisq(2 * log(10) * COUNT.LOD, results$df.omnibus, lower.tail = FALSE)                                # each test's chance of reaching COUNT.LOD
sink(file.path(OUTPUT.DIR, "tukey_report.txt"), split = TRUE)
cat("Tukey's 1 d.f. test for interaction between Vita and Soma loci, UM-HET3 (exploratory). ", sum(!results$control), " published tests and ", sum(results$control),
    " control tests in ", nrow(scans), " scans.\n\n", sep = "")
cat("1. Check: the omnibus LODs here against the published ones\n")
full <- !is.na(results$published.LOD.full); published <- !results$control
cat(sprintf("   Vita-Vita matrices (Supplementary Table 12.5 to 12.12): %d tests, largest difference %.1e\n", sum(full), max(abs(results$LOD.omnibus - results$published.LOD.full)[full])))
zero.dropped <- floor(results$LOD.omnibus) + (results$LOD.omnibus - floor(results$LOD.omnibus)) * 10        # x.0yz read as x.yz
agrees <- published & abs(results$LOD.omnibus - results$published.LOD) < 0.006; agrees.dropped <- published & !agrees & abs(zero.dropped - results$published.LOD) < 0.006
cat(sprintf("   Sheet 12.2 (rounded): %d of %d agree within 0.006; %d more are the LOD here with the zero after the decimal point dropped (3.097 shown as 3.97); %d fit neither\n",
            sum(agrees), sum(published), sum(agrees.dropped), sum(published & !agrees & !agrees.dropped)))

cat("\n2. The omnibus test: published pairs and control pairs (", paste(names(table(results$df.omnibus)), "d.f.:", table(results$df.omnibus), collapse = "; "), " tests)\n", sep = "")
cat("   per scan and family: tests at LOD >= ", COUNT.LOD, " (and what chance gives: from the chi-square of each test's d.f., and for published pairs the mean and central 95%\n", sep = "")
cat("   of the permutations); tests passing Bonferroni 5% by the paper's rule (P = 10^-LOD) and by the F test on the test's own d.f.\n")
for(s in scans$scan) for(family in names(families)){
  in.family <- results$scan == s & families[[family]]; x <- results[in.family, ]
  null.counts <- permutations[[if(family == "Vita-Vita") "count.vita" else "count.all"]][permutations$scan == s & permutations$scale == "days"]
  cat(sprintf("   %-6s %-13s %4d tests, %4d mice: LOD >= %.1f %3d (%.1f%%); chance %5.1f%s; pass by the paper's rule %2d, on own d.f. %d; mean LOD %.2f\n", s, family, nrow(x), x$mice[1], COUNT.LOD,
              sum(x$LOD.omnibus >= COUNT.LOD), 100 * mean(x$LOD.omnibus >= COUNT.LOD), sum(chance[in.family]),
              if(family == "control") "" else sprintf(", permutations %.1f (%.0f to %.0f)", mean(null.counts), quantile(null.counts, 0.025), quantile(null.counts, 0.975)),
              sum(10^-x$LOD.omnibus <= 0.05 / nrow(x)), sum(x$P.omnibus <= 0.05 / nrow(x)), mean(x$LOD.omnibus)))
}
cat("   Pairs at LOD >= ", COUNT.LOD, " in both sexes at one T-age, against two independent draws\n", sep = "")
for(Tage in unique(scans$Tage)) for(family in names(families)){
  female <- results[results$scan == paste0("F.", Tage) & families[[family]], ]; male <- results[results$scan == paste0("M.", Tage) & families[[family]], ]
  male <- male[match(paste(female$locus1, female$locus2), paste(male$locus1, male$locus2)), ]; stopifnot(!anyNA(male$LOD.omnibus))   # the same pairs, in the same order
  in.female <- female$LOD.omnibus >= COUNT.LOD; in.male <- male$LOD.omnibus >= COUNT.LOD
  cat(sprintf("   T%-4d %-13s female %3d, male %3d, shared %2d (independent draws: %.1f); Spearman correlation of female and male LODs %.2f\n", Tage, family, sum(in.female), sum(in.male),
              sum(in.female & in.male), sum(in.female) * sum(in.male) / nrow(female), cor(female$LOD.omnibus, male$LOD.omnibus, method = "spearman")))
}
for(scale in SCALES){
  lod <- results[[paste0("LOD.tukey.", scale)]]; P <- results[[paste0("P.tukey.", scale)]]; gamma <- results[[paste0("gamma.", scale)]]; P.scan <- results[[paste0("P.scan.", scale)]]
  cat("\n3. Tukey's test, lifespan as ", scale, "\n", sep = "")
  cat("   per scan and family: share of tests with P < 0.05 (5% with no interaction); tests passing Bonferroni 5% and BH 10%; for published pairs the permutation 5%\n")
  cat("   threshold for the largest LOD, and the tests passing it; largest LOD; share of gamma > 0\n")
  for(s in scans$scan) for(family in names(families)){
    in.family <- results$scan == s & families[[family]]
    threshold <- if(family == "control") NA else quantile(permutations[[if(family == "Vita-Vita") "largest.vita" else "largest.all"]][permutations$scan == s & permutations$scale == scale], 0.95)
    cat(sprintf("   %-6s %-13s %4d tests: P < 0.05 %4.1f%%; Bonferroni %d (LOD %.2f); BH 10%% %d; permutation threshold LOD %.2f, passing %d; largest LOD %.2f; gamma > 0 %2.0f%%\n",
                s, family, sum(in.family), 100 * mean(P[in.family] < 0.05), sum(P[in.family] <= 0.05 / sum(in.family)), qchisq(0.05 / sum(in.family), 1, lower.tail = FALSE) / (2 * log(10)),
                sum(p.adjust(P[in.family], "BH") <= 0.10), threshold, sum(lod[in.family] >= threshold), max(lod[in.family]), 100 * mean(gamma[in.family] > 0)))
  }
  cat("   The 15 largest LODs among published pairs (P.scan: the share of permutations whose largest LOD among all published pairs of the scan reaches it)\n")
  for(i in which(published)[order(-lod[published])[1:15]]) cat(sprintf("   %-8s x %-8s %-6s LOD %.2f, P %.1e, P.scan %.3f, gamma %+.1e; omnibus LOD %.2f; genotype spreads %.0f and %.0f days\n", results$locus1[i],
                                           results$locus2[i], results$scan[i], lod[i], P[i], P.scan[i], gamma[i], results$LOD.omnibus[i], results$spread1.days[i], results$spread2.days[i]))
}
sink()

# ---- Step 8. The run record -------------------------------------------------------------------------------------------------------------------------
input.files <- file.path(INPUT.DIR, c("tukey_mice.txt", "tukey_genoprobs.txt.gz", "tukey_loci.txt", "tukey_pairs.txt"))
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string),
             paste("Settings: SCALES", paste(SCALES, collapse = ","), "N.CHUNKS", N.CHUNKS, "PERMUTATIONS.PER.CHUNK", PERMUTATIONS.PER.CHUNK, "SEED", SEED, "COUNT.LOD", COUNT.LOD, "CORES", CORES),
             paste("Inputs (md5):", paste(basename(input.files), md5sum(input.files), collapse = "; ")),
             paste("Code (md5): tukey_interactions.R", md5sum("UMHET3/tukey_interactions.R")),
             paste("Tests:", sum(!results$control), "published and", sum(results$control), "control; permutations per scan and scale:", N.CHUNKS * PERMUTATIONS.PER.CHUNK, "; minutes:", round(minutes, 1))),
           file.path(OUTPUT.DIR, "tukey_run_info.txt"))
