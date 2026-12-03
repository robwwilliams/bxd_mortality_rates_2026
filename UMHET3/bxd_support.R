#
# bxd_support.R - Which Vita loci of UM-HET3 mice also show in BXD females, and the BXD 1.5-LOD interval of each
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 2 December 2026. Rob, on the bins of nominate_bins.R: "Two other factors: 1. Replication
# of loci in BXD females and 1.5 BXD confidence interval". Exploratory: the BXD maps and the Vita loci had both been seen before this rule
# was written. No model is fitted: the script reads maps already made (data/bxd_maps/README.md).
# Run from the repository root, with no arguments: Rscript UMHET3/bxd_support.R
#
# The BXD maps: signed -log10 P of lifespan on the D allele (1 d.f.), strain means of females, by diet and T-age. For each Vita locus:
#   support     = the largest |-log10 P| among the BXD markers inside the locus's interval in UM-HET3 (Arends et al. 2026, Table 1), over
#                 the diet's stable T-ages
#   share       = the share of windows of the same length (cM of the BXD map), placed anywhere on the autosomes, whose largest value is
#                 at least the support. The genome is its own null: real BXD loci elsewhere make the share larger, so it is cautious.
#   replicated  = share <= REPLICATION.SHARE on either diet (5% over the two diets)
#   interval    = the run of markers about the BXD peak within 1.5 LOD of it, at the peak's T-age (LOD = chi-square of P on 1 d.f. / 2 ln 10)
#   genes       = the protein-coding genes of the Vita locus that the BXD interval overlaps
# The interval is drawn twice: from strain means, and from strain and F1 means together at the same T-age.
# Replication is by position only. BXD maps compare D with B. UM-HET3 compares B with C (mothers) and D with H (fathers), so the two
# families never test the same contrast, and the sign of an effect cannot be compared.
# Writes, under OUTPUT.DIR: bxd_support.txt (one row per locus and diet), bxd_support_report.txt and bxd_support_run_info.txt
#

suppressMessages(library(readxl)); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
MAP.DIR <- "data/bxd_maps"
MAP.FILES <- c(strains = "qtl2_%s_means_equal_Progressive.txt.gz", with.F1s = "qtl2_%s_meansF1_add_Progressive.txt.gz")   # %s: the diet
DIETS <- c(CD = "chow", HF = "high fat")
STABLE.TO <- c(CD = 770, HF = 620)                                         # the last T-age with stable permutations (significant_loci.R of the fork)
GENOME.LINE <- c(CD = 4.43, HF = 4.43)                                     # -log10 P: 5% genome-wide at one T-age, strain means (1,000 permutations)
TABLE.1 <- "data/local/Arends_Supplementary_Tables_10Apr2026/S_Table_1_All_genes_in_loci_overview_Excel.xlsx"
LOCI.SHEET <- "Table_1_Vita_Loci"; GENES.SHEET <- "All_Genes_in_Loci_25Nov2025"
OUTPUT.DIR <- "output/UMHET3_bins"
REPLICATION.SHARE <- 0.025                                                 # 5% over the two diets
WINDOW.STEP <- 0.25                                                        # cM between the starts of the windows that make the null
LOD.DROP <- 1.5
LOD.TO.LRS <- 2 * log(10)
MAX.NAMES <- 12                                                            # gene names are written out for overlaps of at most this many genes

# ---- Step 1. Inputs ----------------------------------------------------------------------------------------------------------------------
cellOf <- function(sheet.cells, label) which(sheet.cells == label, arr.ind = TRUE)[1, ]       # the row and column of the first cell holding a label
readCells <- function(sheet) as.data.frame(suppressMessages(read_excel(TABLE.1, sheet = sheet, col_names = FALSE, .name_repair = "minimal")))
locus.cells <- readCells(LOCI.SHEET); locus.corner <- cellOf(locus.cells, "Locus"); locus.header <- as.character(unlist(locus.cells[locus.corner[["row"]], ]))
locus.rows <- which(grepl("^Vita[0-9]", locus.cells[, locus.corner[["col"]]]) & seq_len(nrow(locus.cells)) > locus.corner[["row"]])
locusColumn <- function(name) locus.cells[locus.rows, which(locus.header == name)[1]]
# vita: data frame, one row per autosomal Vita locus: its chromosome and its interval in UM-HET3 (Mb, mm10)
vita <- data.frame(locus = locusColumn("Locus"), chromosome = locusColumn("Chr"), from.Mb = as.numeric(locusColumn("Prox")), peak.Mb = as.numeric(locusColumn("Peak")),
                   to.Mb = as.numeric(locusColumn("Distal")), stringsAsFactors = FALSE)
gene.cells <- readCells(GENES.SHEET); gene.corner <- cellOf(gene.cells, "Gene_Symbol"); gene.header <- as.character(unlist(gene.cells[gene.corner[["row"]], ]))
gene.rows <- (gene.corner[["row"]] + 1):nrow(gene.cells); geneColumn <- function(name) gene.cells[gene.rows, which(gene.header == name)[1]]
# genes: data frame, one row per protein-coding gene and locus that holds it
genes <- data.frame(locus = geneColumn("Locus"), symbol = geneColumn("Gene_Symbol"), from.Mb = as.numeric(geneColumn("Start_Mb_mm10")), to.Mb = as.numeric(geneColumn("Stop_Mb_mm10")),
                    stringsAsFactors = FALSE)
# readMap returns list(markers: data frame of Chr, cM, Mb; P: matrix, markers x stable T-ages, of signed -log10 P)
readMap <- function(kind, diet){
  map <- read.table(gzfile(file.path(MAP.DIR, sprintf(MAP.FILES[[kind]], diet))), sep = "\t", header = TRUE, check.names = FALSE, row.names = 1)
  Tage.columns <- colnames(map)[!is.na(suppressWarnings(as.numeric(colnames(map))))]
  list(markers = map[c("Chr", "cM", "Mb")], P = as.matrix(map[, Tage.columns[as.numeric(Tage.columns) <= STABLE.TO[[diet]]]]))
}
maps <- lapply(c(strains = "strains", with.F1s = "with.F1s"), function(kind) lapply(c(CD = "CD", HF = "HF"), function(diet) readMap(kind, diet)))
markers <- maps$strains$CD$markers                                          # the same markers in every map
stopifnot(all(sapply(maps, function(by.diet) sapply(by.diet, function(map) identical(rownames(map$markers), rownames(markers))))), !anyNA(vita))
autosomes <- setdiff(unique(markers$Chr), "X")

# ---- Step 2. The support of one locus on one diet, and its share of the genome's windows ---------------------------------------------------
lodOf <- function(minus.log10.P) qchisq(-abs(minus.log10.P) * log(10), 1, lower.tail = FALSE, log.p = TRUE) / LOD.TO.LRS
# largestInWindows returns numeric vector: the largest value of best in each window of one length (cM), over every autosome
largestInWindows <- function(best, length.cM) unlist(lapply(autosomes, function(chromosome){
  on <- which(markers$Chr == chromosome); cM <- markers$cM[on]
  if(max(cM) - min(cM) <= length.cM) return(max(best[on]))
  sapply(seq(min(cM), max(cM) - length.cM, by = WINDOW.STEP), function(start) max(best[on][cM >= start & cM <= start + length.cM]))
}))
# runAbout returns c(from, to): the Mb of the run of markers about a peak (index within lod) whose LOD is within LOD.DROP of the peak's
runAbout <- function(lod, Mb, peak){
  within <- lod >= lod[peak] - LOD.DROP; from <- peak; to <- peak
  while(from > 1 && within[from - 1]) from <- from - 1
  while(to < length(lod) && within[to + 1]) to <- to + 1
  c(from = Mb[from], to = Mb[to])
}
# supportOf returns a one-row data frame for one Vita locus (a row of vita) on one diet
supportOf <- function(locus, diet){
  on <- which(markers$Chr == locus$chromosome); inside <- on[markers$Mb[on] >= locus$from.Mb & markers$Mb[on] <= locus$to.Mb]
  P <- maps$strains[[diet]]$P; best <- apply(abs(P), 1, max, na.rm = TRUE)                 # numeric vector: each marker's largest value over T-ages
  peak <- inside[which.max(best[inside])]; Tage <- colnames(P)[which.max(abs(P[peak, ]))]
  length.cM <- diff(approx(markers$Mb[on], markers$cM[on], c(locus$from.Mb, locus$to.Mb), rule = 2, ties = mean)$y)
  run <- runAbout(lodOf(P[on, Tage]), markers$Mb[on], match(peak, on))
  # with the F1s: the same T-age, about the largest value inside the locus
  P.F1 <- maps$with.F1s[[diet]]$P; Tage.F1 <- if(Tage %in% colnames(P.F1)) Tage else colnames(P.F1)[ncol(P.F1)]
  run.F1 <- runAbout(lodOf(P.F1[on, Tage.F1]), markers$Mb[on], match(inside[which.max(abs(P.F1[inside, Tage.F1]))], on))
  in.locus <- genes[genes$locus == locus$locus, ]
  overlapOf <- function(run) in.locus$symbol[in.locus$to.Mb >= run[["from"]] & in.locus$from.Mb <= run[["to"]]]
  overlap <- overlapOf(run); overlap.F1 <- overlapOf(run.F1)
  data.frame(locus = locus$locus, chromosome = locus$chromosome, from.Mb = locus$from.Mb, to.Mb = locus$to.Mb, length.cM = length.cM, diet = diet, bxd.peak.Mb = markers$Mb[peak],
             minus.log10.P = best[peak], LOD = lodOf(best[peak]), Tage = as.numeric(Tage), longer = ifelse(P[peak, Tage] > 0, "D", "B"), share = mean(largestInWindows(best, length.cM) >= best[peak]),
             genome.wide = best[peak] >= GENOME.LINE[[diet]], interval.from = run[["from"]], interval.to = run[["to"]], F1.Tage = as.numeric(Tage.F1), F1.interval.from = run.F1[["from"]],
             F1.interval.to = run.F1[["to"]], genes.in.locus = nrow(in.locus), genes.in.overlap = length(overlap), F1.genes.in.overlap = length(overlap.F1),
             gene.names = if(length(overlap) <= MAX.NAMES) paste(overlap, collapse = " ") else "", F1.gene.names = if(length(overlap.F1) <= MAX.NAMES) paste(overlap.F1, collapse = " ") else "",
             stringsAsFactors = FALSE)
}
started <- Sys.time()
support <- do.call(rbind, lapply(names(DIETS), function(diet) do.call(rbind, lapply(seq_len(nrow(vita)), function(row) supportOf(vita[row, ], diet)))))
support$replicated <- support$share <= REPLICATION.SHARE
rownames(support) <- NULL
dir.create(OUTPUT.DIR, showWarnings = FALSE, recursive = TRUE)
write.table(support, file.path(OUTPUT.DIR, "bxd_support.txt"), sep = "\t", quote = FALSE, row.names = FALSE)

# ---- Step 3. How much of the BXD map the Vita intervals cover, and where the strongest BXD loci fall -----------------------------------------
# covered: logical vector, one per marker: inside the interval of a Vita locus
covered <- Reduce(`|`, lapply(seq_len(nrow(vita)), function(row) markers$Chr == vita$chromosome[row] & markers$Mb >= vita$from.Mb[row] & markers$Mb <= vita$to.Mb[row]))
# the share of the autosomal map (cM) inside Vita intervals: each marker stands for half the gaps to its neighbors
coveredShare <- function() sum(sapply(autosomes, function(chromosome){
  on <- which(markers$Chr == chromosome); cM <- markers$cM[on]; reach <- (c(diff(cM), 0) + c(0, diff(cM))) / 2; sum(reach[covered[on]])
})) / sum(sapply(autosomes, function(chromosome) diff(range(markers$cM[markers$Chr == chromosome]))))
# bxdPeaksOf returns a data frame: for one diet, the strongest marker of each autosome that reaches the genome-wide line, and whether a Vita interval holds it
bxdPeaksOf <- function(diet){
  best <- apply(abs(maps$strains[[diet]]$P), 1, max, na.rm = TRUE)
  do.call(rbind, lapply(autosomes, function(chromosome){
    on <- which(markers$Chr == chromosome); peak <- on[which.max(best[on])]
    if(best[peak] < GENOME.LINE[[diet]]) return(NULL)
    holder <- vita$locus[vita$chromosome == chromosome & vita$from.Mb <= markers$Mb[peak] & vita$to.Mb >= markers$Mb[peak]]
    data.frame(diet = diet, chromosome = chromosome, Mb = markers$Mb[peak], minus.log10.P = best[peak], inside = paste(holder, collapse = " "), stringsAsFactors = FALSE)
  }))
}
bxd.peaks <- do.call(rbind, lapply(names(DIETS), bxdPeaksOf))
covered.share <- coveredShare()

# ---- Step 4. The report -------------------------------------------------------------------------------------------------------------------
sink(file.path(OUTPUT.DIR, "bxd_support_report.txt"), split = TRUE)
cat("Vita loci of UM-HET3 mice in BXD females (exploratory; no model fitted; maps of strain means read from ", MAP.DIR, ")\n", sep = "")
cat("Replication is by position only: BXD compares D with B, UM-HET3 compares B with C and D with H, so signs cannot be compared.\n\n")
cat("1. Each Vita locus on each diet: the largest -log10 P of the BXD map inside its interval, and the share of same-length windows anywhere on the\n")
cat("   autosomes with a value at least as large. Replicated: share <= ", REPLICATION.SHARE, " on either diet. *: at or above the genome-wide 5% line for one T-age.\n", sep = "")
for(row in seq_len(nrow(vita))){
  cells <- sapply(names(DIETS), function(diet) with(support[support$locus == vita$locus[row] & support$diet == diet, ],
                                                    sprintf("%-8s %5.2f%s at %6.1f Mb, T%-3d %s longer, share %.3f%s", DIETS[[diet]], minus.log10.P, ifelse(genome.wide, "*", " "), bxd.peak.Mb, Tage, longer,
                                                            share, ifelse(replicated, " REPLICATED", "           "))))
  cat(sprintf("   %-8s Chr %-2s %5.1f to %5.1f Mb (%5.1f cM)   %s   %s\n", vita$locus[row], vita$chromosome[row], vita$from.Mb[row], vita$to.Mb[row],
              support$length.cM[match(vita$locus[row], support$locus)], cells[1], cells[2]))
}
replicated <- support[support$replicated, ]
cat(sprintf("\n   Replicated: %d locus-diet tests of %d (%d loci). Chance alone gives %.1f tests.\n", nrow(replicated), nrow(support), length(unique(replicated$locus)), nrow(support) * REPLICATION.SHARE))
cat("\n2. The replicated loci: the BXD 1.5-LOD interval, from strain means and from strain and F1 means together (same T-age), and the protein-coding\n")
cat("   genes of the Vita locus that each overlaps\n")
for(row in seq_len(nrow(replicated))) with(replicated[row, ], {
  cat(sprintf("   %-8s %-8s T%-3d strain means: %6.2f to %6.2f Mb, %3d of %3d genes%s\n", locus, DIETS[[diet]], Tage, interval.from, interval.to, genes.in.overlap, genes.in.locus,
              ifelse(gene.names == "", "", paste0(": ", gene.names))))
  cat(sprintf("   %-8s %-8s T%-3d with the F1s: %6.2f to %6.2f Mb, %3d of %3d genes%s\n", "", "", F1.Tage, F1.interval.from, F1.interval.to, F1.genes.in.overlap, genes.in.locus,
              ifelse(F1.gene.names == "", "", paste0(": ", F1.gene.names))))
})
cat(sprintf("\n3. From the BXD side. The Vita intervals cover %.0f%% of the BXD autosomal map (cM). The strongest marker of each autosome that reaches the\n", 100 * covered.share))
cat("   genome-wide 5% line for one T-age (strain means), and the Vita interval that holds it\n")
for(row in seq_len(nrow(bxd.peaks))) with(bxd.peaks[row, ], cat(sprintf("   %-8s Chr %-2s %6.1f Mb, -log10 P %.2f: %s\n", DIETS[[diet]], chromosome, Mb, minus.log10.P, ifelse(inside == "", "in no Vita interval", paste("inside", inside)))))
inside.count <- sum(bxd.peaks$inside != "")
cat(sprintf("   %d of %d lie inside a Vita interval. Chance of at least that many, each with chance %.2f: %.3f\n", inside.count, nrow(bxd.peaks), covered.share,
            pbinom(inside.count - 1, nrow(bxd.peaks), covered.share, lower.tail = FALSE)))
sink()

# ---- Step 5. The run record -----------------------------------------------------------------------------------------------------------------
map.files <- file.path(MAP.DIR, c(sprintf(MAP.FILES[["strains"]], names(DIETS)), sprintf(MAP.FILES[["with.F1s"]], names(DIETS))))
writeLines(c(paste("Run:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string, "- readxl", as.character(packageVersion("readxl"))),
             paste("Settings: REPLICATION.SHARE", REPLICATION.SHARE, "; WINDOW.STEP", WINDOW.STEP, "; LOD.DROP", LOD.DROP, "; STABLE.TO", paste(names(STABLE.TO), STABLE.TO, collapse = " "),
                   "; GENOME.LINE", paste(names(GENOME.LINE), GENOME.LINE, collapse = " ")),
             paste("Loci:", nrow(vita), "; markers:", nrow(markers), "; seconds:", round(as.numeric(difftime(Sys.time(), started, units = "secs")))),
             paste("Inputs (md5):", paste(basename(c(map.files, TABLE.1)), md5sum(c(map.files, TABLE.1)), collapse = "; ")),
             paste("Code (md5): bxd_support.R", md5sum("UMHET3/bxd_support.R"))), file.path(OUTPUT.DIR, "bxd_support_run_info.txt"))
