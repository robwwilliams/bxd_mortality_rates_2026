#
# epistasis_power.R - Power to detect an interaction between two loci in UM-HET3 mice, against the number of mice and the size of the interaction
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob: "generate a DOCX file and a set of figures of power versus sample
# size versus interaction effect size for two-locus epistasis among the four genotypes." And: "I am curious what a reanalysis of Arends
# WITHOUT stratifying by sex might detect. We should have better power but at the cost of ignoring sex."
# A planning calculation: no interaction is fitted here. The data give only the numbers of mice and the spread of lifespan after the
# covariates. Step 9 is exploratory arithmetic on the per-sex results of tukey_interactions.R (Tables F and I).
# Run from the repository root after tukey_inputs.R and tukey_interactions.R, with no arguments: Rscript UMHET3/epistasis_power.R
#
# The model, for the mice alive at T.AGE (Arends et al. 2026):
#   lifespan = site + cohort + treatment + locus1 + locus2 + interaction + error            (+ sex when the sexes are pooled)
# locus1, locus2: four genotypes each (maternal C or B with paternal H or D), a quarter of the mice each, on different chromosomes.
# Two shapes of interaction, both measured by DELTA in days:
#   haplotype:    the effect of one parent's allele at locus 1 differs by DELTA between the two alleles of one parent at locus 2
#                 (a difference of differences). Interaction variance = DELTA^2 / 16.
#   combination:  one of the 16 two-locus genotypes lives DELTA days longer or shorter than the two loci predict separately.
#                 Interaction variance = 9 DELTA^2 / 256.
# signal = mice x (interaction variance the test can see) / (residual variance)          the noncentrality of the F test: a pure number, not days
# power  = Pr(F > its critical value at P = ALPHA / tests), from the noncentral F distribution
# The tests (TESTS, step 2):
#   omnibus    9 d.f.  any interaction among the 16 genotypes; Danny Arends's test (GxG_Mapping.R)
#   haplotype  4 d.f.  maternal or paternal allele at locus 1 by maternal or paternal allele at locus 2, tested together
#   single     1 d.f.  the same four contrasts tested one at a time, so four tests per pair
#   anchored   3 d.f.  for a scan from one anchor locus: one allele contrast at the anchor, named in advance (say paternal D against H),
#                      by the four genotypes of the partner
# Writes, under OUTPUT.DIR: power_tables.txt, Fig1 to Fig5 (.svg) and power_run_info.txt. PNG previews: tools/svg2png.py
#

library(svglite); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
MICE.FILE <- "UMHET3/inputs/tukey_mice.txt"                                # one row per mouse: sex (0 female, 1 male), site, cohort, treatment, longevity
PER.SEX.RESULTS.FILE <- "output/UMHET3_tukey/tukey_results.txt"            # one row per test of tukey_interactions.R (step 9 only)
OUTPUT.DIR <- "output/UMHET3_power"
T.AGE <- 42                                                                # the base survivorship of Arends et al.
ALPHA <- 0.05                                                              # family-wise, Bonferroni
TARGET.POWER <- 0.8
PAIRS.IN.SCAN <- 1471                                                      # pairs of the 59 Vita and Soma loci on different chromosomes (one scan)
LISTED.PAIRS <- 41                                                         # a list fixed in advance; 41 is the published T42 Vita-Vita list
MICE.PLANNED <- 25000                                                      # Rob: "When we have typed 25000 UM-HET3"
ANCHOR.PARTNERS <- c(25, 10, 1)                                            # partners tested against one anchor locus: the other Vita loci off its chromosome
                                                                           # (25 for Vita1a), a short list, and one partner named in advance
MICE.SHOWN <- c(6438, 12500, 25000, 50000)                                 # total mice genotyped, both sexes: the lines of Fig. 1 and the tables
DELTA.SHOWN <- c(20, 30, 40, 60, 80, 120)                                  # days: the lines of Fig. 2
DELTA.GRID <- seq(0, 160, by = 1)                                          # days: the x axis of Figs. 1 and 5
SHARES.SHOWN <- c(0.1, 0.5, 1, 2, 3, 4, 5)                                 # % of residual variance: the labeled ticks of the top axis of Fig. 1
SHARES.MINOR <- c(0.05, seq(0.2, 0.9, by = 0.1), seq(1.5, 5.5, by = 0.5))   # its small ticks: the axis is a square-root scale

# ---- Step 1. The mice: how many, and the spread of lifespan after the covariates -------------------------------------------------------
mice <- read.table(MICE.FILE, header = TRUE, sep = "\t")
mice <- mice[mice$longevity >= T.AGE, ]
mice$site <- factor(mice$site); mice$cohort <- factor(mice$cohort); mice$treatment <- factor(mice$treatment)
covariate.fits <- list(female = lm(longevity ~ site + cohort + treatment, data = mice[mice$sex == 0, ]),
                       male   = lm(longevity ~ site + cohort + treatment, data = mice[mice$sex == 1, ]),
                       pooled = lm(longevity ~ sex + site + cohort + treatment, data = mice))
# design: data frame, one row per group (female, male, pooled). mice.now: mice alive at T.AGE; share.of.mice: of all mice;
# residual.sd: SD of lifespan after the covariates (days); model.coefficients: covariates plus the six of two loci
design <- data.frame(group = names(covariate.fits), mice.now = sapply(covariate.fits, nobs),
                     residual.sd = sapply(covariate.fits, sigma), model.coefficients = sapply(covariate.fits, function(fit) fit$rank) + 6)
design$share.of.mice <- design$mice.now / design$mice.now[design$group == "pooled"]
rownames(design) <- design$group
mice.now.total <- design["pooled", "mice.now"]                               # integer: all mice alive at T.AGE (6,438)

# ---- Step 2. Shapes of interaction and tests -----------------------------------------------------------------------------------------
# variance.per.delta2: the interaction variance as a multiple of DELTA^2 (genotypes at a quarter each, loci unlinked)
SHAPES <- data.frame(shape = c("haplotype", "combination"), variance.per.delta2 = c(1 / 16, 9 / 256))
# test.df: degrees of freedom. tests.per.pair: tests made for each pair of loci. seen.<shape>: the share of that shape's interaction
# variance that one test can see. carrying.<shape>: how many of a pair's tests carry that share.
TESTS <- data.frame(test = c("omnibus", "haplotype", "single", "anchored"), test.df = c(9, 4, 1, 3), tests.per.pair = c(1, 1, 4, 1),
                    seen.haplotype = c(1, 1, 1, 1), seen.combination = c(1, 4 / 9, 1 / 9, 1 / 3),
                    carrying.haplotype = c(1, 1, 1, 1), carrying.combination = c(1, 1, 4, 1))
TEST.LABELS <- c(omnibus = "Any interaction (9 d.f.)", haplotype = "Haplotype by haplotype (4 d.f.)", single = "Four single contrasts (1 d.f. each)",
                 anchored = "One named allele contrast at the anchor by partner genotype (3 d.f.)")
SCAN.TESTS <- c("omnibus", "haplotype", "single")                           # the tests of a scan of all pairs (Tables B and C, Fig. 4)
ANCHOR.TESTS <- c("omnibus", "anchored")                                    # the tests of a scan anchored on one locus (Table J)

# ---- Step 3. Power ----------------------------------------------------------------------------------------------------------------------
# The power of one F test. signal: noncentrality; test.df: its degrees of freedom; mice.tested: mice in the model; tests: the size of the
# Bonferroni family; model.coefficients: coefficients of the model without the interaction.
powerOfSignal <- function(signal, test.df, mice.tested, tests, model.coefficients){
  residual.df <- mice.tested - model.coefficients - test.df
  critical.F <- qf(ALPHA / tests, test.df, residual.df, lower.tail = FALSE)
  pf(critical.F, test.df, residual.df, ncp = signal, lower.tail = FALSE)
}
# The power to find one interacting pair in one group. shape, test: names from SHAPES and TESTS; group: "female", "male" or "pooled";
# total.mice: mice genotyped, both sexes; delta: days; pairs: pairs tested. Returns a probability (vectors allowed for total.mice or delta).
powerOfDesign <- function(shape, test, group, total.mice, delta, pairs = PAIRS.IN.SCAN){
  shape.row <- SHAPES[SHAPES$shape == shape, ]; test.row <- TESTS[TESTS$test == test, ]; group.row <- design[group, ]
  mice.tested <- total.mice * group.row$share.of.mice
  variance.seen <- test.row[[paste0("seen.", shape)]] * shape.row$variance.per.delta2 * delta^2
  power.one.test <- powerOfSignal(mice.tested * variance.seen / group.row$residual.sd^2, test.row$test.df, mice.tested,
                                  pairs * test.row$tests.per.pair, group.row$model.coefficients)
  1 - (1 - power.one.test)^test.row[[paste0("carrying.", shape)]]         # at least one of the pair's tests that carry signal passes
}
# The smallest DELTA (days) found with TARGET.POWER
smallestDelta <- function(shape, test, group, total.mice, pairs = PAIRS.IN.SCAN)
  uniroot(function(delta) powerOfDesign(shape, test, group, total.mice, delta, pairs) - TARGET.POWER, c(0.01, 5000), tol = 1e-6)$root
# DELTA (days) as a share of the residual variance (%), for one group
shareOfDelta <- function(shape, group, delta) 100 * SHAPES$variance.per.delta2[SHAPES$shape == shape] * delta^2 / design[group, "residual.sd"]^2

# ---- Step 4. Pooling the sexes: three ways to analyze a haplotype interaction of delta.female and delta.male days --------------------
signalOfSex <- function(group, total.mice, delta) total.mice * design[group, "share.of.mice"] * delta^2 / 16 / design[group, "residual.sd"]^2
# pooled: one interaction term for both sexes, sex as a covariate (9 d.f.). A single term estimates the mice-weighted mean of the two sexes.
powerPooled <- function(total.mice, delta.female, delta.male){
  delta.fitted <- design["female", "share.of.mice"] * delta.female + design["male", "share.of.mice"] * delta.male
  powerOfSignal(total.mice * delta.fitted^2 / 16 / design["pooled", "residual.sd"]^2, 9, total.mice, PAIRS.IN.SCAN, design["pooled", "model.coefficients"])
}
# by sex: each sex scanned on its own, as published (twice the tests); the pair passes in at least one sex
powerBySex <- function(total.mice, delta.female, delta.male){
  pass <- function(group, delta) powerOfSignal(signalOfSex(group, total.mice, delta), 9, total.mice * design[group, "share.of.mice"],
                                               2 * PAIRS.IN.SCAN, design[group, "model.coefficients"])
  1 - (1 - pass("female", delta.female)) * (1 - pass("male", delta.male))
}
# sex-aware: the interaction and its difference between the sexes tested together (18 d.f.): the sum of the two sexes' test statistics
powerSexAware <- function(total.mice, delta.female, delta.male)
  powerOfSignal(signalOfSex("female", total.mice, delta.female) + signalOfSex("male", total.mice, delta.male), 18, total.mice, PAIRS.IN.SCAN,
                design["female", "model.coefficients"] + design["male", "model.coefficients"])
ANALYSES <- list(pooled = powerPooled, by.sex = powerBySex, sex.aware = powerSexAware)
ANALYSIS.LABELS <- c(pooled = "Sexes pooled (9 d.f.)", by.sex = "Each sex on its own (9 d.f., twice the tests)", sex.aware = "Both sexes, sex-aware (18 d.f.)")
# SCENARIOS: the interaction in males as a multiple of the one in females, and the reverse (so that DELTA is the larger of the two)
SCENARIOS <- data.frame(scenario = c("same", "female.only", "male.only", "opposite"), female = c(1, 1, 0, 1), male = c(1, 0, 1, -1),
                        label = c("Same in both sexes", "Females only", "Males only", "Opposite in the two sexes"))

# ---- Step 5. Tables ---------------------------------------------------------------------------------------------------------------------
dir.create(OUTPUT.DIR, recursive = TRUE, showWarnings = FALSE)
LOD.PER.CHISQ <- 1 / (2 * log(10))
signalNeeded <- function(test.df, tests){                                  # the signal with TARGET.POWER, in a large sample (chi-square)
  critical <- qchisq(ALPHA / tests, test.df, lower.tail = FALSE)
  uniroot(function(signal) pchisq(critical, test.df, ncp = signal, lower.tail = FALSE) - TARGET.POWER, c(0.1, 1000))$root
}
sink(file.path(OUTPUT.DIR, "power_tables.txt"), split = TRUE)
cat("Power to detect an interaction between two loci in UM-HET3 mice (planning calculation; epistasis_power.R)\n\n")
cat("Table A. The mice alive at T", T.AGE, " and the spread of lifespan after site, cohort and treatment (and sex when pooled)\n", sep = "")
for(group in design$group) cat(sprintf("  %-7s mice %5d (%.1f%%)  residual SD %.1f days  coefficients without the interaction %d\n", group, design[group, "mice.now"],
                                       100 * design[group, "share.of.mice"], design[group, "residual.sd"], design[group, "model.coefficients"]))
cat("\nTable B. Thresholds: the LOD a test must reach (P = ", ALPHA, " / tests, on its own d.f.) and the signal needed for ", 100 * TARGET.POWER, "% power\n", sep = "")
cat("         (signal: mice x share of the variance the test can see; a pure number, not days. Tables C to E and H give the days.)\n")
families <- c(`a list of 41 pairs` = LISTED.PAIRS, `387 Vita-Vita pairs` = 387, `1,471 pairs (one scan)` = PAIRS.IN.SCAN,
              `2,942 (both sexes)` = 2 * PAIRS.IN.SCAN, `11,768 (eight scans)` = 8 * PAIRS.IN.SCAN)
for(row in match(SCAN.TESTS, TESTS$test)) for(family in names(families)){
  tests <- families[[family]] * TESTS$tests.per.pair[row]
  cat(sprintf("  %-36s %-24s tests %6d  LOD %.2f  signal %.1f\n", TEST.LABELS[TESTS$test[row]], family, tests,
              qchisq(ALPHA / tests, TESTS$test.df[row], lower.tail = FALSE) * LOD.PER.CHISQ, signalNeeded(TESTS$test.df[row], tests)))
}
cat(sprintf("  %-36s %-24s tests %6d  LOD %.2f  signal %.1f\n", "Both sexes, sex-aware (18 d.f.)", "1,471 pairs (one scan)", PAIRS.IN.SCAN,
            qchisq(ALPHA / PAIRS.IN.SCAN, 18, lower.tail = FALSE) * LOD.PER.CHISQ, signalNeeded(18, PAIRS.IN.SCAN)))

cat("\nTable C. The smallest interaction found with ", 100 * TARGET.POWER, "% power, one sex at a time, ", PAIRS.IN.SCAN, " pairs: DELTA in days (% of residual variance)\n", sep = "")
for(shape in SHAPES$shape) for(test in SCAN.TESTS){
  cat(sprintf("  %-12s %-36s", shape, TEST.LABELS[test]))
  for(total.mice in MICE.SHOWN) cat(sprintf(" | N %5d: F %3.0f (%.2f%%) M %3.0f (%.2f%%)", total.mice,
        smallestDelta(shape, test, "female", total.mice), shareOfDelta(shape, "female", smallestDelta(shape, test, "female", total.mice)),
        smallestDelta(shape, test, "male", total.mice), shareOfDelta(shape, "male", smallestDelta(shape, test, "male", total.mice))))
  cat("\n")
}
cat("  A list of ", LISTED.PAIRS, " pairs fixed in advance, omnibus test, haplotype shape:", sep = "")
for(total.mice in MICE.SHOWN) cat(sprintf(" | N %5d: F %3.0f M %3.0f", total.mice, smallestDelta("haplotype", "omnibus", "female", total.mice, LISTED.PAIRS),
                                          smallestDelta("haplotype", "omnibus", "male", total.mice, LISTED.PAIRS)))
cat("\n  The same with both sexes corrected for (", 2 * PAIRS.IN.SCAN, " tests), omnibus, haplotype shape:", sep = "")
for(total.mice in MICE.SHOWN) cat(sprintf(" | N %5d: F %3.0f M %3.0f", total.mice, smallestDelta("haplotype", "omnibus", "female", total.mice, 2 * PAIRS.IN.SCAN),
                                          smallestDelta("haplotype", "omnibus", "male", total.mice, 2 * PAIRS.IN.SCAN)))

cat("\n\nTable D. Power (%) for a haplotype interaction of DELTA days, omnibus test, ", PAIRS.IN.SCAN, " pairs\n", sep = "")
for(group in c("female", "male")) for(total.mice in MICE.SHOWN)
  cat(sprintf("  %-7s N %5d:", group, total.mice), sprintf("%3d d: %5.1f |", DELTA.SHOWN, 100 * powerOfDesign("haplotype", "omnibus", group, total.mice, DELTA.SHOWN)), "\n")

cat("\nTable E. Pooling the sexes: the smallest haplotype interaction (DELTA, days, in the sex or sexes that have it) found with ", 100 * TARGET.POWER, "% power\n", sep = "")
smallestOfAnalysis <- function(analysis, total.mice, scenario.row){
  gap <- function(delta) ANALYSES[[analysis]](total.mice, scenario.row$female * delta, scenario.row$male * delta) - TARGET.POWER
  if(gap(5000) < 0) return(NA)                                             # never found, whatever its size
  uniroot(gap, c(0.01, 5000), tol = 1e-6)$root
}
for(total.mice in c(mice.now.total, MICE.PLANNED)) for(row in seq_len(nrow(SCENARIOS))){
  cat(sprintf("  N %5d  %-26s", total.mice, SCENARIOS$label[row]))
  for(analysis in names(ANALYSES)) cat(sprintf(" | %s: %s", analysis, format(round(smallestOfAnalysis(analysis, total.mice, SCENARIOS[row, ])), width = 4)))
  cat("\n")
}
cat("  (NA: never found, whatever its size)\n")
cat("\nTable G. If a published pair were real. Its LOD now (9 d.f., one sex) gives an estimate of its share of the variance, after the 9 / (2 ln 10)\n")
cat("         that chance adds to every LOD is taken off. Power (%) if the true share is all, half or a quarter of that estimate:\n")
cat("         in the mice still to come (", MICE.PLANNED, " - ", mice.now.total, "), as one of ", LISTED.PAIRS, " listed pairs; and in a new scan of all ", MICE.PLANNED, " mice (", PAIRS.IN.SCAN, " pairs)\n", sep = "")
for(group in c("female", "male")) for(LOD.now in c(4, 5, 5.5)){
  share.estimated <- 1 - 10^(-2 * (LOD.now - 9 * LOD.PER.CHISQ) / design[group, "mice.now"])
  cat(sprintf("  %-7s LOD %.1f now, estimated share %.2f%%:", group, LOD.now, 100 * share.estimated))
  for(true.fraction in c(1, 1 / 2, 1 / 4)){
    mice.to.come <- (MICE.PLANNED - mice.now.total) * design[group, "share.of.mice"]; mice.all <- MICE.PLANNED * design[group, "share.of.mice"]
    cat(sprintf(" | true %3.0f%%: listed %3.0f, scan %3.0f", 100 * true.fraction,
                100 * powerOfSignal(mice.to.come * true.fraction * share.estimated, 9, mice.to.come, LISTED.PAIRS, design[group, "model.coefficients"]),
                100 * powerOfSignal(mice.all * true.fraction * share.estimated, 9, mice.all, PAIRS.IN.SCAN, design[group, "model.coefficients"])))
  }
  cat("\n")
}

cat("\nTable J. A scan anchored on one locus. Rob, 2 December 2026: \"we would love to use this anchor point AND epistasis to highlight functional pairs\".\n")
cat("         The smallest interaction (DELTA, days) found with ", 100 * TARGET.POWER, "% power when the anchor is tested against 25, 10 or 1 partners: now, with ", MICE.PLANNED,
    " mice,\n         and in the ", MICE.PLANNED - mice.now.total, " mice still to come (an independent test)\n", sep = "")
for(shape in SHAPES$shape) for(test in ANCHOR.TESTS) for(partners in ANCHOR.PARTNERS){
  cat(sprintf("  %-12s %-68s partners %2d (LOD %.2f):", shape, TEST.LABELS[test], partners,
              qchisq(ALPHA / partners, TESTS$test.df[TESTS$test == test], lower.tail = FALSE) * LOD.PER.CHISQ))
  for(total.mice in c(mice.now.total, MICE.PLANNED, MICE.PLANNED - mice.now.total))
    cat(sprintf(" | N %5d: F %3.0f M %3.0f", total.mice, smallestDelta(shape, test, "female", total.mice, partners), smallestDelta(shape, test, "male", total.mice, partners)))
  cat("\n")
}
cat("\nTable H. Later survivorships: mice alive now, the spread of lifespan after the covariates, and the smallest haplotype interaction found with\n")
cat("         ", 100 * TARGET.POWER, "% power (omnibus test, ", PAIRS.IN.SCAN, " pairs) now and with ", MICE.PLANNED, " mice at the same survival\n", sep = "")
all.mice <- read.table(MICE.FILE, header = TRUE, sep = "\t")
for(Tage in c(42, 365, 740, 905)) for(sex in 0:1){
  alive <- all.mice[all.mice$sex == sex & all.mice$longevity >= Tage, ]
  residual.sd <- sigma(lm(longevity ~ factor(site) + factor(cohort) + factor(treatment), data = alive))
  smallest <- function(mice.tested) uniroot(function(delta) powerOfSignal(mice.tested * delta^2 / 16 / residual.sd^2, 9, mice.tested, PAIRS.IN.SCAN,
                                                                           design["female", "model.coefficients"]) - TARGET.POWER, c(0.01, 5000), tol = 1e-6)$root
  cat(sprintf("  T%-3d %-7s mice %4d  residual SD %5.1f days  smallest now %3.0f days  with %d: %3.0f days\n", Tage, c("female", "male")[sex + 1], nrow(alive), residual.sd,
              smallest(nrow(alive)), MICE.PLANNED, smallest(nrow(alive) * MICE.PLANNED / nrow(all.mice))))
}
sink()

# ---- Step 6. Figure tools ------------------------------------------------------------------------------------------------------------------
INK <- "#0b0b0b"; INK2 <- "#52514e"; GRID <- "#e4e3df"
LINE.GRAYS <- c("#b9b8b3", "#8a8985", "#52514e", "#0b0b0b")                 # light to dark: fewer to more mice
DELTA.COLORS <- colorRampPalette(c("#c9c8c3", "#0b0b0b"))(length(DELTA.SHOWN))   # light to dark: smaller to larger interaction
TEST.COLORS <- c(omnibus = "#0b0b0b", haplotype = "#17898b", single = "#c2185b", listed = "#8a8985")
ANALYSIS.COLORS <- c(pooled = "#0b0b0b", by.sex = "#17898b", sex.aware = "#c2185b")
SURFACE.COLORS <- colorRampPalette(c("#ffffff", "#e3eff0", "#b9d8db", "#8cbfc5"))
fontFile <- function(bold, italic) list(alias = "Arial", file = systemfonts::match_fonts("Arial", italic = italic, weight = c("normal", "bold")[bold + 1])$path)
ARIAL <- list(sans = list(plain = fontFile(FALSE, FALSE), bold = fontFile(TRUE, FALSE), italic = fontFile(FALSE, TRUE), bolditalic = fontFile(TRUE, TRUE)))
# Opens an SVG. panel.layout: matrix of panel numbers (as layout()); a last row of one number is the strip that holds the key
openFigure <- function(name, width, height, panel.layout, row.heights = rep(1, nrow(panel.layout))){
  svglite(file.path(OUTPUT.DIR, paste0(name, ".svg")), width = width, height = height, user_fonts = ARIAL, fix_text_size = FALSE)
  layout(panel.layout, heights = row.heights)
  par(family = "sans", cex = 0.75, col = INK, col.axis = INK2, col.lab = INK, fg = INK2, las = 1, mgp = c(2.3, 0.6, 0), tcl = -0.3,
      mar = c(3.8, 4.2, 2.2, 2), xaxs = "i", yaxs = "i")
}
panelLetter <- function(letter, line = 0.7) mtext(letter, side = 3, line = line, at = grconvertX(0.02, "nfc", "user"), font = 2, cex = 0.95, col = INK)
panelNote <- function(note) mtext(note, side = 3, line = 0.4, adj = 1, cex = 0.75, col = INK)     # names the panel's group, above its top right corner
keyStrip <- function(){ par(mar = c(0, 0, 0, 0)); plot.new() }                 # the empty panel that holds the key
thousands <- function(numbers) format(numbers, big.mark = ",", trim = TRUE, scientific = FALSE)
powerAxis <- function(){
  axis(2, at = seq(0, 100, 20)); abline(h = seq(20, 100, 20), col = GRID, lwd = 0.6); abline(h = 100 * TARGET.POWER, col = INK2, lty = 3, lwd = 0.8)
}
MICE.TICKS <- c(2000, 4000, 8000, 16000, 32000, 64000)                      # the log2 axis of mice genotyped
MICE.GRID <- round(2^seq(log2(min(MICE.TICKS)), log2(max(MICE.TICKS)), length.out = 101))   # total mice genotyped: the x axis of Figs. 2 and 4
miceAxis <- function(){
  axis(1, at = log2(MICE.TICKS), labels = thousands(MICE.TICKS))
  abline(v = log2(c(mice.now.total, MICE.PLANNED)), col = INK2, lty = 3, lwd = 0.8)
}
SEX.LABELS <- c(female = "Females", male = "Males")
sexNote <- function(group) sprintf("%s (s.d. %.0f days)", SEX.LABELS[group], design[group, "residual.sd"])
DELTA.LABEL <- "Interaction, difference of differences (days)"
daysAxis <- function(side){ axis(side, at = seq(0, 150, 50)); axis(side, at = seq(0, 160, 10), labels = FALSE, tcl = -0.15) }   # small ticks every 10 days
daysOfShares <- function(shares, group) sqrt(shares / 100 * 16) * design[group, "residual.sd"]       # a share of variance (%) as a haplotype interaction (days)

# ---- Step 7. Figures 1 to 4: one sex at a time ---------------------------------------------------------------------------------------------
# Fig. 1: power against the size of the interaction, one line per number of mice
openFigure("Fig1_Power_by_effect_size", 7, 3.7, matrix(1:2, 1))
par(mar = c(3.8, 4.2, 3.4, 2))
for(group in c("female", "male")){
  plot(NA, xlim = range(DELTA.GRID), ylim = c(0, 100), xlab = DELTA.LABEL, ylab = "Power (%)", axes = FALSE)
  daysAxis(1); powerAxis(); box()
  shown <- SHARES.SHOWN[daysOfShares(SHARES.SHOWN, group) <= max(DELTA.GRID)]; minor <- SHARES.MINOR[daysOfShares(SHARES.MINOR, group) <= max(DELTA.GRID)]
  axis(3, at = daysOfShares(shown, group), labels = shown, mgp = c(2.3, 0.4, 0)); axis(3, at = daysOfShares(minor, group), labels = FALSE, tcl = -0.15)
  mtext("Share of variance (%)", side = 3, line = 1.7, cex = 0.75)
  for(shown in seq_along(MICE.SHOWN)) lines(DELTA.GRID, 100 * powerOfDesign("haplotype", "omnibus", group, MICE.SHOWN[shown], DELTA.GRID), col = LINE.GRAYS[shown], lwd = 1.8)
  legend("bottomright", legend = ifelse(MICE.SHOWN == mice.now.total, paste(thousands(MICE.SHOWN), "(now)"), thousands(MICE.SHOWN)), col = LINE.GRAYS, lwd = 1.8,
         bty = "n", title = "Mice genotyped", title.adj = 0, inset = c(0.02, 0.04))
  text(156, 62, sexNote(group), adj = 1, col = INK); panelLetter(c(female = "a", male = "b")[group], line = 2)
}
invisible(dev.off())

# Fig. 2: power against the number of mice, one line per size of interaction
openFigure("Fig2_Power_by_mice", 7, 3.9, rbind(1:2, 3), c(1, 0.13))
for(group in c("female", "male")){
  plot(NA, xlim = log2(range(MICE.TICKS)), ylim = c(0, 100), xlab = "Mice genotyped, both sexes", ylab = "Power (%)", axes = FALSE)
  powerAxis(); miceAxis(); box()
  for(shown in seq_along(DELTA.SHOWN)) lines(log2(MICE.GRID), 100 * powerOfDesign("haplotype", "omnibus", group, MICE.GRID, DELTA.SHOWN[shown]), col = DELTA.COLORS[shown], lwd = 1.8)
  panelNote(sexNote(group)); panelLetter(c(female = "a", male = "b")[group])
}
keyStrip(); legend("center", legend = paste(DELTA.SHOWN, "days"), col = DELTA.COLORS, lwd = 1.8, bty = "n", horiz = TRUE)
invisible(dev.off())

# Fig. 3: the surface: power over mice and size of interaction, shaded in steps of 10%
POWER.STEPS <- seq(0, 100, 10); CONTOURS <- c(20, 50, 80, 95)
surface.log2.mice <- seq(log2(min(MICE.TICKS)), log2(max(MICE.TICKS)), length.out = 400)   # numeric vector: an even grid for the shading
surface.delta <- seq(min(DELTA.GRID), max(DELTA.GRID), length.out = 321)
openFigure("Fig3_Power_surface", 7, 3.5, matrix(1:2, 1))
for(group in c("female", "male")){
  surface <- 100 * outer(2^surface.log2.mice, surface.delta, function(total.mice, delta) powerOfDesign("haplotype", "omnibus", group, total.mice, delta))
  plot(NA, xlim = log2(range(MICE.TICKS)), ylim = range(DELTA.GRID), xlab = "Mice genotyped, both sexes", ylab = DELTA.LABEL, axes = FALSE)
  image(surface.log2.mice, surface.delta, pmin(surface, 99.999), breaks = POWER.STEPS, col = SURFACE.COLORS(length(POWER.STEPS) - 1), useRaster = TRUE, add = TRUE)
  contour(surface.log2.mice, surface.delta, surface, levels = CONTOURS, labels = paste0(CONTOURS, "%"), add = TRUE, col = INK, lwd = c(0.6, 0.6, 1.8, 0.6),
          labcex = 0.72, method = "flattest", vfont = NULL)
  daysAxis(2); miceAxis(); box()
  panelNote(sexNote(group)); panelLetter(c(female = "a", male = "b")[group])
}
invisible(dev.off())

# Fig. 4: the smallest interaction found with TARGET.POWER, by test and by shape of interaction (log2 y axis)
DELTA.TICKS <- c(16, 32, 64, 128, 256, 512)
SHAPE.LABELS <- c(haplotype = "haplotype interaction", combination = "one combination")
openFigure("Fig4_Smallest_interaction_by_test", 7, 6.9, rbind(1:2, 3:4, 5), c(1, 1, 0.16))
panel <- 0
for(shape in SHAPES$shape) for(group in c("female", "male")){
  panel <- panel + 1
  plot(NA, xlim = log2(range(MICE.TICKS)), ylim = log2(range(DELTA.TICKS)), xlab = "Mice genotyped, both sexes", ylab = "Smallest interaction found (days)", axes = FALSE)
  axis(2, at = log2(DELTA.TICKS), labels = DELTA.TICKS); abline(h = log2(DELTA.TICKS), col = GRID, lwd = 0.6); miceAxis(); box()
  for(test in SCAN.TESTS) lines(log2(MICE.GRID), log2(sapply(MICE.GRID, function(total.mice) smallestDelta(shape, test, group, total.mice))), col = TEST.COLORS[test], lwd = 1.8)
  lines(log2(MICE.GRID), log2(sapply(MICE.GRID, function(total.mice) smallestDelta(shape, "omnibus", group, total.mice, LISTED.PAIRS))), col = TEST.COLORS["listed"], lwd = 1.8, lty = 2)
  panelNote(paste0(SEX.LABELS[group], ", ", SHAPE.LABELS[shape])); panelLetter(letters[panel])
}
keyStrip(); legend("center", legend = c(TEST.LABELS[SCAN.TESTS], sprintf("Any interaction (9 d.f.), %d listed pairs", LISTED.PAIRS)), col = TEST.COLORS, lwd = 1.8, lty = c(1, 1, 1, 2), bty = "n", ncol = 2)
invisible(dev.off())

# ---- Step 8. Figure 5: pooling the sexes ----------------------------------------------------------------------------------------------------
openFigure("Fig5_Pooling_the_sexes", 7, 6.9, rbind(1:2, 3:4, 5), c(1, 1, 0.16))
for(row in seq_len(nrow(SCENARIOS))){
  plot(NA, xlim = range(DELTA.GRID), ylim = c(0, 100), xlab = DELTA.LABEL, ylab = "Power (%)", axes = FALSE)
  daysAxis(1); powerAxis(); box()
  for(analysis in names(ANALYSES)){
    lines(DELTA.GRID, 100 * ANALYSES[[analysis]](mice.now.total, SCENARIOS$female[row] * DELTA.GRID, SCENARIOS$male[row] * DELTA.GRID), col = ANALYSIS.COLORS[analysis], lwd = 1.4, lty = 2)
    lines(DELTA.GRID, 100 * ANALYSES[[analysis]](MICE.PLANNED, SCENARIOS$female[row] * DELTA.GRID, SCENARIOS$male[row] * DELTA.GRID), col = ANALYSIS.COLORS[analysis], lwd = 1.8)
  }
  panelNote(SCENARIOS$label[row]); panelLetter(letters[row])
}
keyStrip()
legend("left", legend = ANALYSIS.LABELS, col = ANALYSIS.COLORS, lwd = 1.8, bty = "n", inset = c(0.08, 0))
legend("right", legend = c(sprintf("%s mice", thousands(MICE.PLANNED)), sprintf("%s mice (now)", thousands(mice.now.total))), col = INK2, lwd = c(1.8, 1.4), lty = c(1, 2), bty = "n", inset = c(0.12, 0))
invisible(dev.off())

# ---- Step 9. Exploratory: what the per-sex results in hand say about the two sexes taken together -------------------------------------------
# No model is fitted. For each pair and T-age, the two sexes' interaction statistics (2 ln 10 x LOD) are added: the sex-aware test of step 4,
# chi-square on the sum of the two sexes' d.f. A pooled scan (one interaction term for both sexes) has not been run.
per.sex <- read.table(PER.SEX.RESULTS.FILE, header = TRUE, sep = "\t", stringsAsFactors = FALSE)
per.sex$pair <- paste(per.sex$locus1, per.sex$locus2)
female.rows <- per.sex[per.sex$sex == "F", ]; male.rows <- per.sex[per.sex$sex == "M", ]
male.rows <- male.rows[match(paste(female.rows$pair, female.rows$Tage), paste(male.rows$pair, male.rows$Tage)), ]
# both.sexes: data frame, one row per pair and T-age. chisq: the summed statistic; chisq.df: its d.f.; P: on that d.f.
both.sexes <- data.frame(pair = female.rows$pair, Tage = female.rows$Tage, control = female.rows$control,
                         LOD.female = female.rows$LOD.omnibus, LOD.male = male.rows$LOD.omnibus,
                         chisq = (female.rows$LOD.omnibus + male.rows$LOD.omnibus) / LOD.PER.CHISQ, chisq.df = female.rows$df.omnibus + male.rows$df.omnibus)
both.sexes$P <- pchisq(both.sexes$chisq, both.sexes$chisq.df, lower.tail = FALSE)
sink(file.path(OUTPUT.DIR, "power_tables.txt"), append = TRUE, split = TRUE)
cat("\nTable F. Exploratory: the two sexes' published tests added together (sex-aware, 18 d.f.; 6 d.f. for pairs with VitaXa), per T-age\n")
for(control in c(FALSE, TRUE)) for(Tage in sort(unique(both.sexes$Tage))){
  family <- both.sexes[both.sexes$control == control & both.sexes$Tage == Tage, ]; best <- family[which.min(family$P), ]
  cat(sprintf("  %-9s T%-3d pairs %4d: mean chi-square / d.f. %.3f; P < 0.05 in %.1f%%; pass Bonferroni %d; smallest P %.2g (x pairs = %.2f): %s, LOD %.2f F + %.2f M\n",
              ifelse(control, "control", "published"), Tage, nrow(family), mean(family$chisq / family$chisq.df), 100 * mean(family$P < 0.05), sum(family$P < ALPHA / nrow(family)),
              best$P, min(1, best$P * nrow(family)), best$pair, best$LOD.female, best$LOD.male))
}
cat("\nTable I. For scale: the main effect of each Vita and Soma locus at T", T.AGE, ", as the spread of its four fitted genotype means (largest minus smallest, days;\n", sep = "")
cat("         additive model of tukey_interactions.R, averaged over the pairs a locus is in). These spreads are biased upward, the more so the smaller they are.\n")
at.base <- per.sex[!per.sex$control & per.sex$Tage == T.AGE, ]
for(sex in c("F", "M")){
  rows <- at.base[at.base$sex == sex, ]
  spread.of.locus <- tapply(c(rows$spread1.days, rows$spread2.days), c(rows$locus1, rows$locus2), mean)      # named numeric vector: locus -> days
  for(kind in c("Vita", "Soma")){
    spreads <- sort(spread.of.locus[grepl(paste0("^", kind), names(spread.of.locus))], decreasing = TRUE)
    cat(sprintf("  %s %s (%d loci): median %.0f, largest three %s\n", sex, kind, length(spreads), median(spreads), paste(sprintf("%s %.0f", names(spreads)[1:3], spreads[1:3]), collapse = ", ")))
  }
}
sink()

# ---- Step 10. The run record -----------------------------------------------------------------------------------------------------------------
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string),
             paste("Settings: T.AGE", T.AGE, "ALPHA", ALPHA, "TARGET.POWER", TARGET.POWER, "PAIRS.IN.SCAN", PAIRS.IN.SCAN, "LISTED.PAIRS", LISTED.PAIRS, "MICE.PLANNED", MICE.PLANNED),
             paste("Inputs (md5):", paste(c(MICE.FILE, PER.SEX.RESULTS.FILE), md5sum(c(MICE.FILE, PER.SEX.RESULTS.FILE)), collapse = "; ")),
             paste("Code (md5): UMHET3/epistasis_power.R", md5sum("UMHET3/epistasis_power.R"))), file.path(OUTPUT.DIR, "power_run_info.txt"))
