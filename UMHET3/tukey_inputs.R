#
# tukey_inputs.R - The inputs of tukey_interactions.R, from the published supplement of Arends et al. 2026 (Nature 654:437)
#
# copyright (c) 2026 - Rob Williams
#
# Written by Claude (Fable 5.2) for Rob Williams, 30 November 2026. Run on Metis from the repository root, with no arguments:
#   Rscript UMHET3/tukey_inputs.R
# A Squirm job on ATHENA can read only this repository, and has base R only. So this script writes, into UMHET3/inputs/:
#   tukey_mice.txt          one row per mouse: sex (0 female, 1 male), site, cohort, treatment, longevity (days)
#   tukey_genoprobs.txt.gz  the same mice in the same order; four genotype probabilities at each locus's marker
#   tukey_loci.txt          locus -> marker (Danny Arends's lists, Interactions/GxG_Mapping.R of DannyArends/UM-HET3, e6c268c)
#   tukey_pairs.txt         the 11,768 published tests (Supplementary Table 12.2) with their published interaction LODs, then the
#                           control tests: every pair of control markers on different chromosomes, in the same eight scans
# Control markers (Rob, 30 November 2026: "If we selected 59 markers NOT linked at all to Vita or Soma loci and asked if they had
# significant interactions using our INCORRECT methods, would we see approximately the same number of epistatic interactions"):
# autosomal markers at least CONTROL.MIN.MB from every Vita and Soma marker and from each other, taken from the proximal end of each
# chromosome. Fully unlinked markers do not exist: the 59 loci leave no marker more than about 60 Mb from all of them.
# The genotype probabilities are Danny's: calc.genoprob(step = 0) on the published cross, then his adjustXprobs().
#

library(qtl); library(readxl); library(tools)

# ---- Settings ------------------------------------------------------------------------------------------------------------------------
SUPPLEMENT.DIR <- "data/local/Arends_Supplementary_Tables_10Apr2026"        # not in git; the paper's supplementary tables
CROSS.FILE <- "S_Table_7_R:qtl_v1_cross-object_for_mapping_18Aug2025.csvr"
TABLE12.FILE <- file.path(SUPPLEMENT.DIR, "S_Table_12_Epistasis_Vita_Soma_results_all_T-ages_14Feb2026.xlsx")
OUTPUT.DIR <- "UMHET3/inputs"
CONTROL.MIN.MB <- 20                                                        # 50 markers pass; at 30 Mb only 22 would
MATRIX.SHEETS <- c(F.42 = "12.5_GxG_F_42", F.365 = "12.6_GXG_F_365", F.740 = "12.7_GxG_F_740", F.905 = "12.8_GxG_F_905",
                   M.42 = "12.9_GxG_M_42", M.365 = "12.10_GxD_M_365", M.740 = "12.11_GxG_M_740", M.905 = "12.12_GxG_M_905")

# ---- Step 1. The loci and their markers (copied from Danny's GxG_Mapping.R) ----------------------------------------------------------
vita.markers <- c(Vita1a = "1_3010274", Vita1b = "1_24042124", Vita1c = "1_121483290", Vita1d = "1_167148678", Vita2a = "2_89156987",
                  Vita2b = "2_112255823", Vita2c = "2_148442635", Vita3a = "3_83354281", Vita4a = "4_52524395", Vita4b = "4_154254581",
                  Vita5a = "5_67573068", Vita6a = "6_93680853", Vita6b = "6_132762500", Vita9a = "9_34932404", Vita9b = "9_104091597",
                  Vita9c = "9_124056586", Vita10a = "10_72780332", Vita11a = "11_6599922", Vita11b = "11_82176894", Vita11c = "11_113729074",
                  Vita12a = "12_112855820", Vita13a = "13_83858506", Vita14a = "14_78415875", Vita14b = "14_101437466", Vita15a = "15_74248242",
                  Vita15b = "15_99306167", Vita17a = "17_32883804", Vita18a = "18_52488251", VitaXa = "X_36008085")
soma.markers <- c(Soma1a = "1_3010272", Soma1b = "1_86216552", Soma2a = "2_13600088", Soma2b = "2_60201233", Soma2c = "2_161871392",
                  Soma3a = "3_87974845", Soma3b = "3_159581164", Soma4a = "4_30761996", Soma4b = "4_107374161", Soma6a = "6_8006720",
                  Soma6b = "6_138658041", Soma7a = "7_16072018", Soma7b = "7_120086292", Soma8a = "8_71684276", Soma8b = "8_126505019",
                  Soma9a = "9_51116640", Soma10a = "10_18144599", Soma11a = "11_97448477", Soma12a = "12_71677220", Soma12b = "12_118179607",
                  Soma13a = "13_19367506", Soma13b = "13_98521647", Soma14a = "14_30957748", Soma14b = "14_101437466", Soma15a = "15_3288506",
                  Soma16a = "16_75758401", Soma17a = "17_26542857", Soma18a = "18_52488251", Soma19a = "19_3403302", Soma19b = "19_53851357")
locus.markers <- c(vita.markers, soma.markers)                              # named character vector: locus -> marker

# ---- Step 2. The published tests (Supplementary Table 12.2) --------------------------------------------------------------------------
sheet <- as.data.frame(suppressMessages(read_excel(TABLE12.FILE, sheet = "12.2_All_11768_Tests", col_names = FALSE, .name_repair = "minimal")))
header.row <- which(sheet[, 2] == "Index_LOD")                              # the row of column names
table12 <- sheet[(header.row + 1):nrow(sheet), ]; names(table12) <- make.unique(ifelse(is.na(unlist(sheet[header.row, ])), "empty", as.character(unlist(sheet[header.row, ]))))
table12 <- table12[!is.na(table12$LOD), ]
pairs <- data.frame(locus1 = table12$`Locus 1`, locus2 = table12$`Locus 2`, sex = table12$Sex, Tage = as.integer(table12$`T-age`), type = table12$Type,
                    published.LOD = as.numeric(table12$LOD), stringsAsFactors = FALSE)   # data frame: one row per published test
stopifnot(nrow(pairs) == 11768, all(c(pairs$locus1, pairs$locus2) %in% names(locus.markers)))

# The Vita-Vita LODs at full precision, from the eight matrices (lower triangle: interaction LOD); NA for the other pairs
vita.loci <- names(vita.markers)
pairs$published.LOD.full <- NA
for(scan in names(MATRIX.SHEETS)){
  sheet <- as.data.frame(suppressMessages(read_excel(TABLE12.FILE, sheet = MATRIX.SHEETS[scan], col_names = FALSE, .name_repair = "minimal")))
  stopifnot(identical(as.character(unlist(sheet[12, 3:31])), vita.loci), identical(as.character(sheet[13:41, 2]), vita.loci))
  lod.matrix <- suppressWarnings(matrix(as.numeric(as.matrix(sheet[13:41, 3:31])), 29, 29)); dimnames(lod.matrix) <- list(vita.loci, vita.loci)
  rows <- which(paste(pairs$sex, pairs$Tage, sep = ".") == scan & pairs$locus1 %in% vita.loci & pairs$locus2 %in% vita.loci)
  first <- pmin(match(pairs$locus1[rows], vita.loci), match(pairs$locus2[rows], vita.loci)); second <- pmax(match(pairs$locus1[rows], vita.loci), match(pairs$locus2[rows], vita.loci))
  pairs$published.LOD.full[rows] <- lod.matrix[cbind(second, first)]
}
cat("Published tests:", nrow(pairs), "; Vita-Vita with a full-precision LOD:", sum(!is.na(pairs$published.LOD.full)), "; largest gap between the two published values:",
    signif(max(abs(pairs$published.LOD - pairs$published.LOD.full), na.rm = TRUE), 2), "\n")

# ---- Step 3. The cross: mice and genotype probabilities (Danny's calls) ----------------------------------------------------------------
adjustXprobs <- function(cross){                                            # Danny's, ActuarialMapping/adjustXprobs.R
  sex <- getsex(cross)$sex
  pr <- cross$geno[["X"]]$prob
  stopifnot(!is.null(pr), !is.null(sex))
  for(i in 1:ncol(pr)){
    pr[sex == 0, i, 3:4] <- 0
    pr[sex == 1, i, 1:2] <- 0
    pr[, i, ] <- pr[, i, ] / rowSums(pr[, i, ])
  }
  cross$geno[["X"]]$prob <- pr
  invisible(cross)
}
mcross <- read.cross(format = "csvr", dir = SUPPLEMENT.DIR, file = CROSS.FILE, genotypes = NULL, na.strings = c("-", "NA"))
mcross <- calc.genoprob(mcross, step = 0)
mcross <- adjustXprobs(mcross)
all.probabilities <- pull.genoprob(mcross)                                  # matrix: mice x (marker:genotype), four columns per marker
phenotypes <- pull.pheno(mcross)
mice <- data.frame(sex = phenotypes[, "sex"], site = phenotypes[, "site"], cohort = phenotypes[, "cohort"], treatment = phenotypes[, "treatment"],
                   longevity = as.numeric(phenotypes[, "longevity"]))
marker.of.column <- sub(":.*", "", colnames(all.probabilities))

# ---- Step 3b. The control markers and their tests ------------------------------------------------------------------------------------------
positions <- data.frame(marker = unique(marker.of.column), stringsAsFactors = FALSE)   # data frame: every marker of the cross, in map order
positions$chr <- sub("_.*", "", positions$marker); positions$Mb <- as.numeric(sub(".*_", "", positions$marker)) / 1e6
locus.chr <- sub("_.*", "", locus.markers); locus.Mb <- as.numeric(sub(".*_", "", locus.markers)) / 1e6
positions$Mb.to.locus <- sapply(seq_len(nrow(positions)), function(i) min(c(Inf, abs(locus.Mb[locus.chr == positions$chr[i]] - positions$Mb[i]))))
control.markers <- character(0)                                             # character vector: the control markers
for(chr in setdiff(unique(positions$chr), "X")){
  candidates <- positions[positions$chr == chr & positions$Mb.to.locus >= CONTROL.MIN.MB, ]; candidates <- candidates[order(candidates$Mb), ]
  last.Mb <- -Inf
  for(i in seq_len(nrow(candidates))) if(candidates$Mb[i] - last.Mb >= CONTROL.MIN.MB){ control.markers <- c(control.markers, candidates$marker[i]); last.Mb <- candidates$Mb[i] }
}
names(control.markers) <- paste0("Control", control.markers)                # locus names: Control3_3560133 ...
control.pairs <- t(combn(names(control.markers), 2)); control.pairs <- control.pairs[sub("_.*", "", control.pairs[, 1]) != sub("_.*", "", control.pairs[, 2]), ]
scans <- unique(pairs[, c("sex", "Tage")])
control.tests <- do.call(rbind, lapply(seq_len(nrow(scans)), function(s) data.frame(locus1 = control.pairs[, 1], locus2 = control.pairs[, 2], sex = scans$sex[s], Tage = scans$Tage[s],
                                                                                   type = "Control", published.LOD = NA, published.LOD.full = NA, stringsAsFactors = FALSE)))
cat("Control markers:", length(control.markers), "; control pairs on different chromosomes:", nrow(control.pairs), "; control tests:", nrow(control.tests), "\n")
pairs <- rbind(pairs, control.tests); locus.markers <- c(locus.markers, control.markers)
used.markers <- unique(locus.markers[unique(c(pairs$locus1, pairs$locus2))])  # character vector: the markers of all tests
stopifnot(all(used.markers %in% marker.of.column), all(table(marker.of.column[marker.of.column %in% used.markers]) == 4), !anyNA(mice))
genoprobs <- all.probabilities[, marker.of.column %in% used.markers]        # matrix: mice x (used markers x 4 genotypes)

# ---- Step 4. Write ---------------------------------------------------------------------------------------------------------------------
dir.create(OUTPUT.DIR, showWarnings = FALSE, recursive = TRUE)
write.table(mice, file.path(OUTPUT.DIR, "tukey_mice.txt"), sep = "\t", quote = FALSE, row.names = FALSE)
connection <- gzfile(file.path(OUTPUT.DIR, "tukey_genoprobs.txt.gz"), "w"); write.table(signif(genoprobs, 12), connection, sep = "\t", quote = FALSE, row.names = FALSE); close(connection)
write.table(data.frame(locus = names(locus.markers), marker = locus.markers), file.path(OUTPUT.DIR, "tukey_loci.txt"), sep = "\t", quote = FALSE, row.names = FALSE)
write.table(pairs, file.path(OUTPUT.DIR, "tukey_pairs.txt"), sep = "\t", quote = FALSE, row.names = FALSE)
files <- file.path(OUTPUT.DIR, c("tukey_mice.txt", "tukey_genoprobs.txt.gz", "tukey_loci.txt", "tukey_pairs.txt"))
writeLines(c(paste("Made:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "on", Sys.info()[["nodename"]], "-", R.version.string, "- qtl", as.character(packageVersion("qtl"))),
             paste("Mice:", nrow(mice), "; markers:", length(used.markers), "; published tests:", sum(pairs$type != "Control"), "; control markers (at least", CONTROL.MIN.MB, "Mb from every locus and each other):",
                   length(control.markers), "; control tests:", sum(pairs$type == "Control")),
             paste("Sources (md5):", CROSS.FILE, md5sum(file.path(SUPPLEMENT.DIR, CROSS.FILE)), ";", basename(TABLE12.FILE), md5sum(TABLE12.FILE)),
             paste("Written (md5):", paste(basename(files), md5sum(files), collapse = "; "))), file.path(OUTPUT.DIR, "tukey_inputs_run_info.txt"))
cat(readLines(file.path(OUTPUT.DIR, "tukey_inputs_run_info.txt")), sep = "\n"); print(table(pairs$type))
