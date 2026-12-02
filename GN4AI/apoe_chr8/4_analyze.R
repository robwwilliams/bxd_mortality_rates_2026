#
# 4_analyze.R
#
# copyright (c) 2026 - Rob Williams
#
# Step 4 of 4. The analyses behind notes/Report_GN4AI_APOE_Chr8_01Dec2026_v1.md: a Chr 8 locus for APOE protein
# (peptide LQAEIFQAR, GeneNetwork dataset GN873) in the hippocampus of BXD females, and the genes under it.
# Exploratory: every analysis was chosen after the data were seen.
#
# Models
#   Adjusted value of a mouse:        value ~ 1 + age.days + high.fat, fitted over all mice; residual + grand mean
#   Effect of the APOE peak marker:   strain mean ~ genotype at rsm10000005493 (B or D; heterozygous strains left out),
#                                     Welch two-sample t test; D minus B in trait units and in SD of the strain means
#   Single-marker LOD:                (strains / 2) * log10(RSS without genotype / RSS with genotype)
#   Age by genotype (mice):           value ~ age.100.days + high.fat + D + D:age.100.days
#   Age trend within strains (mice):  value ~ age.years + high.fat + strain
#   Support interval:                 markers contiguous with the peak whose strain-mean LOD is within 1.5 of the peak
#                                     (Dupuis and Siegmund 1999; Manichaikul et al. 2006)
# D2 variants: DBA/2J homozygous for the alternate allele, quality >= 30, depth >= 5, and C57BL/6NJ like the C57BL/6J
# reference (Arends founder file, GRCm38). P values are descriptive and uncorrected; the strain is the unit of inference.
#
# Run from the repository root after steps 1-3:  Rscript GN4AI/apoe_chr8/4_analyze.R
# Reads data/local/GN4AI/apoe_chr8/ and the BXD genotype workbook; writes output/GN4AI/apoe_chr8/*.txt
#

library(readxl)
source("GN4AI/apoe_chr8/apoe_chr8_functions.R")

# ---- Settings ----
raw.folder <- "data/local/GN4AI/apoe_chr8"
output.folder <- "output/GN4AI/apoe_chr8"
genotype.workbook <- "data/local/BXD_final_Genotypes_DGA_RWW_21Dec2025_based_on_v050423.xlsx"
peak.marker <- "rsm10000005493"                               # Chr 8, 76.94 Mb: GeneNetwork's peak for the peptide
peptide.name <- "8721_LQAEIFQAR_2"
proteome <- "JAX-BXD-Hip-Pro-0219"
candidate.genes <- c("Nr3c2", "Arhgap10", "Prmt9", "Tmem184c", "Ednra")
other.genes.to.place <- c("Rasd2", "Hmox1", "Mcm5", "Npy1r", "Npy5r", "Tll1")
canonical.arhgap10 <- "NM_030113.2"                           # 786 residues, as UniProt Q6Y5D8
missense.position <- 77277172                                 # chr8, GRCm38, the one D2 coding change in Arhgap10
arhgap10.assays <- data.frame(dataset = c(rep("HC_M2_0606_P", 3), "UTHSC_BXDAgedEx_1116", "UTHSC_BXDAgedEx_1116", "UMUTAffyExon_0209_RMA", "UT_ILM_BXD_hipp_5T_1112"),
                              probeset = c("1459609_at", "1440347_at", "1426027_a_at", "10579781", "10579790", "5609573", "ILM780324"))
window.dataset <- "HC_M2_0606_P"; window.from.mb <- 74; window.to.mb <- 81
lod.drop <- 1.5
age.trend.genes <- c("Acaa2", "Gfap"); age.trend.minimum.mice <- 40
dir.create(output.folder, showWarnings = FALSE, recursive = TRUE)
save_table <- function(table, name) write.table(table, file.path(output.folder, name), sep = "\t", quote = FALSE, row.names = FALSE)
round_columns <- function(table) { numeric.columns <- sapply(table, is.numeric); table[numeric.columns] <- lapply(table[numeric.columns], signif, 4); table }

# ---- Step 1: inputs ----
# Genotypes on Chr 8: data.frame, one row per marker (locus, mb), then one column per strain (B, D, H or U)
read.workbook <- read_excel(genotype.workbook, sheet = 1, skip = 23, col_types = "text")
chr8.genotypes <- as.data.frame(read.workbook[read.workbook$Chr == "8", ])
chr8.genotypes$Mb <- as.numeric(chr8.genotypes$Mb)
genotype_at <- function(marker) unlist(chr8.genotypes[chr8.genotypes$Locus == marker, -(1:4)])   # named character: strain -> genotype
peak.genotype <- genotype_at(peak.marker)

case.attributes <- read_case_attributes(file.path(raw.folder, "case_attributes_BXD-Longevity.json"))
peptide.file <- file.path(raw.folder, "values", paste0(proteome, "__", peptide.name, ".json"))
peptide.mice <- adjust_for_age_and_diet(read_trait_values(peptide.file), case.attributes)
apoe.strain.means <- strain_means(peptide.mice$adjusted, peptide.mice$strain)       # named numeric: strain -> adjusted mean

# RefSeq transcripts, chr8 60-80 Mb (0-based starts): one row per transcript; exon and CDS bounds as numeric vectors
refseq <- fromJSON(file.path(raw.folder, "ucsc_refseq_chr8_60_80Mb.json"))$ncbiRefSeqCurated
refseq$exon.starts <- lapply(strsplit(refseq$exonStarts, ","), as.numeric)
refseq$exon.ends <- lapply(strsplit(refseq$exonEnds, ","), as.numeric)
gene_span <- function(symbol) range(c(refseq$txStart[refseq$name2 == symbol], refseq$txEnd[refseq$name2 == symbol]))
gene_exons <- function(symbol) {                              # data.frame(start, end), 0-based half-open, all transcripts
  rows <- which(refseq$name2 == symbol)
  unique(data.frame(start = unlist(refseq$exon.starts[rows]), end = unlist(refseq$exon.ends[rows])))
}
gene_coding_segments <- function(transcript.rows) {           # CDS parts of exons, data.frame(start, end)
  do.call(rbind, lapply(transcript.rows, function(row) {
    segment.start <- pmax(refseq$exon.starts[[row]], refseq$cdsStart[row]); segment.end <- pmin(refseq$exon.ends[[row]], refseq$cdsEnd[row])
    data.frame(start = segment.start, end = segment.end)[segment.start < segment.end, ]
  }))
}

# D2 variants: data.frame(position (1-based), ref, alt, is.indel)
founder.vcf <- read.delim(file.path(raw.folder, "founders_chr8_74_81Mb.vcf"), quote = "", check.names = FALSE, colClasses = "character")
stopifnot(all(founder.vcf$FORMAT == "GT:PL:DP"))
field <- function(sample.column, index) sapply(strsplit(sample.column, ":"), `[`, index)
d2.variants <- with(founder.vcf, data.frame(position = as.numeric(POS), ref = REF, alt = ALT, is.indel = grepl("^INDEL", INFO),
                    quality = as.numeric(QUAL), d2.genotype = field(DBA_2J, 1), d2.depth = as.numeric(field(DBA_2J, 3)), b6n.genotype = field(C57BL_6NJ, 1)))
d2.variants <- d2.variants[d2.variants$quality >= 30 & d2.variants$d2.genotype == "1/1" & d2.variants$d2.depth >= 5 & d2.variants$b6n.genotype == "0/0", ]
count_in <- function(intervals) sum(sapply(d2.variants$position - 1, function(p) any(intervals$start <= p & p < intervals$end)))

# ---- Step 2: D2 variants in each candidate gene ----
variant.table <- do.call(rbind, lapply(candidate.genes, function(symbol) {
  span <- gene_span(symbol); in.gene <- d2.variants$position - 1 >= span[1] & d2.variants$position - 1 < span[2]
  coding <- gene_coding_segments(which(refseq$name2 == symbol))
  data.frame(gene = symbol, from.mb = span[1] / 1e6, to.mb = span[2] / 1e6, kb = (span[2] - span[1]) / 1000,
             variants = sum(in.gene), per.kb = sum(in.gene) / ((span[2] - span[1]) / 1000), indels = sum(in.gene & d2.variants$is.indel),
             exonic = count_in(gene_exons(symbol)), coding = count_in(coding))
}))
save_table(round_columns(variant.table), "candidate_gene_variants.txt")
cat("\nD2 variants per candidate gene\n"); print(round_columns(variant.table), row.names = FALSE)

# ---- Step 3: the Arhgap10 missense variant, its residue and its domain ----
codon.table <- setNames(strsplit("FFLLSSSSYY**CC*WLLLLPPPPHHQQRRRRIIIMTTTTNNKKSSRRVVVVAAAADDEEGGGG", "")[[1]],
                        apply(expand.grid(c("T", "C", "A", "G"), c("T", "C", "A", "G"), c("T", "C", "A", "G"))[, 3:1], 1, paste, collapse = ""))
complement <- c(A = "T", C = "G", G = "C", T = "A")
canonical.row <- which(refseq$name == canonical.arhgap10)
coding.segments <- gene_coding_segments(canonical.row)
coding.segments <- coding.segments[order(-coding.segments$start), ]           # minus strand: the coding sequence runs downward
variant.0based <- missense.position - 1
segment.index <- which(coding.segments$start <= variant.0based & variant.0based < coding.segments$end)
coding.offset <- sum(coding.segments$end[seq_len(segment.index - 1)] - coding.segments$start[seq_len(segment.index - 1)]) +
                 (coding.segments$end[segment.index] - 1 - variant.0based)          # 0-based position in the coding sequence
residue.number <- coding.offset %/% 3 + 1
codon.genomic.0based <- variant.0based + (coding.offset %% 3) - 0:2                 # the codon's three bases, 5' to 3' of the transcript
genome.stretch <- fromJSON(file.path(raw.folder, "ucsc_sequence_chr8_77277150_77277200.json"))   # 0-based start 77277150
genome.base <- function(position.0based) toupper(substr(genome.stretch$dna, position.0based - genome.stretch$start + 1, position.0based - genome.stretch$start + 1))
reference.codon <- paste(complement[sapply(codon.genomic.0based, genome.base)], collapse = "")
variant.row <- d2.variants[d2.variants$position == missense.position, ]
alternate.codon <- reference.codon; substr(alternate.codon, coding.offset %% 3 + 1, coding.offset %% 3 + 1) <- complement[variant.row$alt]
uniprot.mouse <- fromJSON(file.path(raw.folder, "uniprot_Q6Y5D8_mouse_ARHGAP10.json"))
uniprot.human <- fromJSON(file.path(raw.folder, "uniprot_A1A4S6_human_ARHGAP10.json"))
features <- uniprot.mouse$features
domains <- data.frame(type = features$type, description = features$description, start = features$location$start$value, end = features$location$end$value)
domains <- domains[domains$type %in% c("Domain", "Region"), ]
mouse.window <- substr(uniprot.mouse$sequence$value, residue.number - 13, residue.number + 13)
human.window <- substr(uniprot.human$sequence$value, residue.number - 13, residue.number + 13)
missense.table <- data.frame(position = missense.position, change = paste0(variant.row$ref, ">", variant.row$alt), transcript = canonical.arhgap10,
                             codon = paste0(reference.codon, ">", alternate.codon),
                             residue = paste0(codon.table[reference.codon], residue.number, codon.table[alternate.codon]),
                             uniprot.mouse.residue = substr(uniprot.mouse$sequence$value, residue.number, residue.number),
                             human.residue = substr(uniprot.human$sequence$value, residue.number, residue.number),
                             window.identity = sum(strsplit(mouse.window, "")[[1]] == strsplit(human.window, "")[[1]]),
                             within = paste(with(domains[domains$start <= residue.number & residue.number <= domains$end, ], paste0(type, " ", description, " ", start, "-", end)), collapse = "; "))
save_table(missense.table, "arhgap10_missense.txt")
cat("\nArhgap10 missense variant (window identity over 27 residues, mouse against human)\n"); print(missense.table, row.names = FALSE)
cat("UniProt Q6Y5D8 domains:", paste(with(domains[domains$type == "Domain", ], paste0(description, " ", start, "-", end)), collapse = ", "), "\n")

# ---- Step 4: the locus, from GeneNetwork's maps ----
read_gemma <- function(path) {                                # data.frame: chr, marker, mb, score (-log10 P), beta
  reply <- fromJSON(path); rows <- as.data.frame(reply$data, stringsAsFactors = FALSE); colnames(rows) <- reply$meta$columns
  data.frame(chr = sub("\\.0$", "", rows$chr), marker = rows$rs, mb = as.numeric(rows$ps) / 1e6, score = -log10(as.numeric(rows$p_lrt)), beta = as.numeric(rows$beta))
}
read_rqtl <- function(path) {                                 # list: markers data.frame(chr, marker, mb, score = LOD), permutation thresholds
  reply <- fromJSON(path); rows <- as.data.frame(reply$data, stringsAsFactors = FALSE); colnames(rows) <- reply$meta$columns
  list(markers = data.frame(chr = rows$chr, marker = rows$name, mb = as.numeric(rows$pos), score = as.numeric(rows$lod)),
       significant = reply$meta$permutation$significant, suggestive = reply$meta$permutation$suggestive)
}
summarize_scan <- function(scan, label) {                     # best score on each of the top chromosomes, and the Chr 8 peak
  best.by.chromosome <- sort(tapply(scan$score, scan$chr, max), decreasing = TRUE)[1:5]
  chr8 <- scan[scan$chr == "8", ]; peak <- chr8[which.max(chr8$score), ]
  plateau <- chr8[abs(chr8$score - peak$score) < 1e-9, ]
  data.frame(scan = label, peak.marker = peak$marker, plateau.from.mb = min(plateau$mb), plateau.to.mb = max(plateau$mb), peak.score = peak$score,
             top.chromosomes = paste(paste0("Chr ", names(best.by.chromosome), " ", round(best.by.chromosome, 2)), collapse = ", "))
}
gemma.raw <- read_gemma(file.path(raw.folder, "maps", "gemma_raw.json"))
gemma.adjusted <- read_gemma(file.path(raw.folder, "maps", "gemma_adjusted.json"))
rqtl.means <- read_rqtl(file.path(raw.folder, "maps", "rqtl_strain_means.json"))
locus.table <- rbind(summarize_scan(gemma.raw, "GEMMA per mouse, raw (-log10 P)"),
                     summarize_scan(gemma.adjusted, "GEMMA per mouse, adjusted for age and diet (-log10 P)"),
                     summarize_scan(rqtl.means$markers, "R/qtl, strain means adjusted for age and diet (LOD)"))
locus.table$threshold <- c(rep(-log10(0.05 / nrow(gemma.raw)), 2), rqtl.means$significant)
locus.table$threshold.kind <- c("Bonferroni 0.05", "Bonferroni 0.05", "1,000 permutations, significant (genome-wide P 0.05)")
save_table(round_columns(locus.table), "locus_summary.txt")
cat("\nThe locus\n"); print(round_columns(locus.table[, c("scan", "peak.marker", "plateau.from.mb", "plateau.to.mb", "peak.score", "threshold")]), row.names = FALSE)
cat("R/qtl suggestive threshold:", round(rqtl.means$suggestive, 2), "\n")

# Support interval: walk out from the peak while the strain-mean LOD stays within lod.drop of it; the flanking markers bound it
chr8.lod <- rqtl.means$markers[rqtl.means$markers$chr == "8", ]; chr8.lod <- chr8.lod[order(chr8.lod$mb), ]
peak.index <- which.max(chr8.lod$score); inside <- chr8.lod$score >= chr8.lod$score[peak.index] - lod.drop
first.inside <- peak.index; while (first.inside > 1 && inside[first.inside - 1]) first.inside <- first.inside - 1
last.inside <- peak.index; while (last.inside < nrow(chr8.lod) && inside[last.inside + 1]) last.inside <- last.inside + 1
flanks <- chr8.lod[c(first.inside - 1, first.inside, last.inside, last.inside + 1), ]
recombinant_strains <- function(marker.a, marker.b) {         # proteome strains whose genotype differs between two markers
  a <- genotype_at(marker.a)[names(apoe.strain.means)]; b <- genotype_at(marker.b)[names(apoe.strain.means)]
  paste(names(a)[a %in% c("B", "D") & b %in% c("B", "D") & a != b], collapse = ", ")
}
interval.table <- data.frame(edge = c("proximal flank (outside)", "first marker inside", "last marker inside", "distal flank (outside)"),
                             marker = flanks$marker, mb = flanks$mb, lod = flanks$score,
                             recombinant.strains = c(recombinant_strains(flanks$marker[1], flanks$marker[2]), "", "", recombinant_strains(flanks$marker[3], flanks$marker[4])))
save_table(round_columns(interval.table), "support_interval.txt")
cat("\n", lod.drop, "-LOD support interval on strain means\n", sep = ""); print(round_columns(interval.table), row.names = FALSE)
protein.coding <- refseq[refseq$cdsStart < refseq$cdsEnd, ]
interval.genes <- unique(protein.coding$name2[protein.coding$txEnd > flanks$mb[1] * 1e6 & protein.coding$txStart < flanks$mb[4] * 1e6])
gene.positions <- data.frame(gene = c(interval.genes, other.genes.to.place), in.interval = c(rep(TRUE, length(interval.genes)), rep(FALSE, length(other.genes.to.place))),
                             start.mb = sapply(c(interval.genes, other.genes.to.place), function(symbol) gene_span(symbol)[1] / 1e6))
save_table(round_columns(gene.positions[order(gene.positions$start.mb), ]), "interval_genes.txt")
cat("\nProtein-coding genes in the interval (", length(interval.genes), "): ", paste(interval.genes, collapse = ", "), "\n", sep = "")
cat("Placed for comparison:", paste0(other.genes.to.place, " ", round(gene.positions$start.mb[!gene.positions$in.interval], 2), " Mb", collapse = ", "), "\n")

# ---- Step 5: every APOE peptide (and whole-protein APOE, 2023 version) at the peak marker ----
apoe.peptides <- fromJSON(file.path(raw.folder, "genes", "Apoe_BXD-Longevity.json"))
apoe.peptide.names <- apoe.peptides$data[apoe.peptides$data[, 1] == proteome, 5]
apoe.files <- c(file.path(raw.folder, "values", paste0(proteome, "__", apoe.peptide.names, ".json")), file.path(raw.folder, "values", "JAX-BXD-Hip-Pro-0723__P08226.json"))
peptide.table <- do.call(rbind, lapply(apoe.files, function(path) {
  mice <- adjust_for_age_and_diet(read_trait_values(path), case.attributes)
  means <- strain_means(mice$adjusted, mice$strain)
  r <- correlation_over_shared_strains(means, apoe.strain.means)
  cbind(data.frame(trait = sub(".json$", "", basename(path)), mice = nrow(mice)), compare_d_with_b(means, peak.genotype), r.with.LQAEIFQAR = r[["r"]])
}))
save_table(round_columns(peptide.table), "apoe_peptides_at_peak.txt")
cat("\nAPOE peptides at", peak.marker, "(strain means adjusted for age and diet)\n"); print(round_columns(peptide.table), row.names = FALSE)

# ---- Step 6: hippocampal mRNA of the candidate genes and of Apoe at the peak marker ----
mrna_at_peak <- function(dataset, probeset, symbol) {
  values <- read_trait_values(file.path(raw.folder, "values", paste0(dataset, "__", probeset, ".json")))
  means <- strain_means(values$value, strain_of_sample(values$sample))
  r <- correlation_over_shared_strains(means, apoe.strain.means)
  cbind(data.frame(gene = symbol, dataset = dataset, probeset = probeset), compare_d_with_b(means, peak.genotype), r.with.APOE = r[["r"]], shared.strains = r[["strains"]])
}
mrna.table <- do.call(rbind, lapply(c(candidate.genes, "Apoe"), function(symbol) {
  probes <- read.table(file.path(raw.folder, "genes", paste0(symbol, "_hippocampus.txt")), col.names = c("dataset", "probeset"), colClasses = "character")
  do.call(rbind, lapply(seq_len(nrow(probes)), function(i) mrna_at_peak(probes$dataset[i], probes$probeset[i], symbol)))
}))
save_table(round_columns(mrna.table), "candidate_mrna_at_peak.txt")
cat("\nHippocampal mRNA at", peak.marker, "\n"); print(round_columns(mrna.table), row.names = FALSE)

# ---- Step 7: every probe set of the window dataset on Chr 8 at 74-81 Mb ----
all.probesets <- fromJSON(file.path(raw.folder, paste0(window.dataset, "_probesets.json")))$data
window.probesets <- all.probesets[all.probesets$chr == "8" & all.probesets$mb >= window.from.mb & all.probesets$mb <= window.to.mb, ]
window.table <- do.call(rbind, lapply(seq_len(nrow(window.probesets)), function(i) {
  cbind(data.frame(mb = window.probesets$mb[i], mean = window.probesets$mean[i]), mrna_at_peak(window.dataset, window.probesets$name[i], window.probesets$symbol[i]))
}))
window.table <- window.table[order(window.table$P), ]
save_table(round_columns(window.table), "window_scan.txt")
cat("\nWindow scan,", nrow(window.table), "probe sets of", window.dataset, "at", window.from.mb, "-", window.to.mb, "Mb; Bonferroni 0.05 /", nrow(window.table), "=", signif(0.05 / nrow(window.table), 2), "\n")
print(round_columns(window.table[window.table$P < 0.01, c("gene", "probeset", "mb", "mean", "D.minus.B", "D.minus.B.SD", "P")]), row.names = FALSE)

# ---- Step 8: the Arhgap10 assays: where each sits, D2 variants in its target, and its effect at the peak marker ----
arhgap10.exons <- gene_exons("Arhgap10")
assay_position_mb <- function(dataset, probeset) {
  in.bulk <- all.probesets$mb[all.probesets$name == probeset]
  if (dataset == window.dataset && length(in.bulk) == 1) return(in.bulk)
  fromJSON(file.path(raw.folder, "values", paste0(dataset, "__", probeset, ".metadata.json")))$data$mb
}
assay.table <- do.call(rbind, lapply(seq_len(nrow(arhgap10.assays)), function(i) {
  position <- round(assay_position_mb(arhgap10.assays$dataset[i], arhgap10.assays$probeset[i]) * 1e6)
  containing.exons <- arhgap10.exons[arhgap10.exons$start <= position & position <= arhgap10.exons$end + 50, ]   # within an exon, 50 bp allowed
  if (nrow(containing.exons) > 0) {
    target <- paste0("exon ", min(containing.exons$start), "-", max(containing.exons$end))
    variants.in.target <- sum(d2.variants$position > min(containing.exons$start) & d2.variants$position <= max(containing.exons$end))
  } else {
    target <- "intron (variants counted within 500 bp)"
    variants.in.target <- sum(abs(d2.variants$position - position) <= 500)
  }
  cbind(data.frame(position.mb = position / 1e6, target = target, d2.variants.in.target = variants.in.target),
        mrna_at_peak(arhgap10.assays$dataset[i], arhgap10.assays$probeset[i], "Arhgap10")[, -1])
}))
assay.table <- assay.table[order(assay.table$position.mb), ]
save_table(round_columns(assay.table), "arhgap10_assays.txt")
cat("\nArhgap10 hippocampal assays at", peak.marker, "(Arhgap10 is on the minus strand: 3' end at 77.25 Mb)\n")
print(round_columns(assay.table[, c("probeset", "dataset", "position.mb", "target", "d2.variants.in.target", "D.minus.B.SD", "P", "r.with.APOE")]), row.names = FALSE)

# Why 1459609_at links so strongly: two tight genotype classes
probe.values <- read_trait_values(file.path(raw.folder, "values", "HC_M2_0606_P__1459609_at.json"))
probe.means <- strain_means(probe.values$value, probe.values$sample)
probe.genotype <- peak.genotype[names(probe.means)]
b.class <- probe.means[which(probe.genotype == "B")]; d.class <- probe.means[which(probe.genotype == "D")]; both.classes <- c(b.class, d.class)
single.marker.lod <- length(both.classes) / 2 * log10(sum((both.classes - mean(both.classes))^2) / (sum((b.class - mean(b.class))^2) + sum((d.class - mean(d.class))^2)))
cat(sprintf("\n1459609_at: mean %.2f, at percentile %.0f of %d probe sets; B %.3f (SD %.3f, %d strains), D %.3f (SD %.3f, %d strains); single-marker LOD %.1f\n",
            mean(probe.means), 100 * mean(all.probesets$mean < all.probesets$mean[all.probesets$name == "1459609_at"], na.rm = TRUE), nrow(all.probesets),
            mean(b.class), sd(b.class), length(b.class), mean(d.class), sd(d.class), length(d.class), single.marker.lod))

# ---- Step 9: does the peak's effect on the APOE peptide change with age? ----
age.mice <- peptide.mice
age.mice$genotype <- peak.genotype[age.mice$strain]
age.mice <- age.mice[age.mice$genotype %in% c("B", "D"), ]
age.mice$D <- as.numeric(age.mice$genotype == "D"); age.mice$age.100.days <- age.mice$age.days / 100
age.by.genotype.fit <- lm(value ~ age.100.days + high.fat + D + D:age.100.days, data = age.mice)
age.by.genotype <- data.frame(term = rownames(coef(summary(age.by.genotype.fit))), coef(summary(age.by.genotype.fit)), check.names = FALSE)
age.bands <- cut(age.mice$age.days, c(0, 365, 730, Inf), right = FALSE, labels = c("under 1 year", "1-2 years", "over 2 years"))
band.table <- do.call(rbind, lapply(levels(age.bands), function(band) {
  in.band <- age.mice[age.bands == band, ]
  data.frame(age = band, D.minus.B = mean(in.band$value[in.band$D == 1]) - mean(in.band$value[in.band$D == 0]),
             mice.B = sum(in.band$D == 0), mice.D = sum(in.band$D == 1), strains.B = length(unique(in.band$strain[in.band$D == 0])), strains.D = length(unique(in.band$strain[in.band$D == 1])))
}))
save_table(round_columns(age.by.genotype), "age_by_genotype_model.txt"); save_table(round_columns(band.table), "age_by_genotype_bands.txt")
cat("\nAge by genotype,", nrow(age.mice), "mice\n"); print(round_columns(age.by.genotype), row.names = FALSE); print(round_columns(band.table), row.names = FALSE)

# ---- Step 10: age trends within strains of Acaa2 (Li et al. 2026) and Gfap (positive control) peptides ----
age.trend.table <- do.call(rbind, lapply(age.trend.genes, function(symbol) {
  gene.traits <- fromJSON(file.path(raw.folder, "genes", paste0(symbol, "_BXD-Longevity.json")))$data
  peptide.names <- gene.traits[gene.traits[, 1] == proteome, 5]
  do.call(rbind, lapply(peptide.names, function(peptide) {
    mice <- merge(read_trait_values(file.path(raw.folder, "values", paste0(proteome, "__", peptide, ".json"))), case.attributes, by = "sample")
    if (nrow(mice) < age.trend.minimum.mice) return(NULL)
    mice$age.years <- mice$age.days / 365.25
    trend <- coef(summary(lm(value ~ age.years + high.fat + factor(strain), data = mice)))["age.years", ]
    data.frame(gene = symbol, peptide = peptide, mice = nrow(mice), strains = length(unique(mice$strain)), slope.per.year = trend[1], se = trend[2], P = trend[4])
  }))
}))
save_table(round_columns(age.trend.table), "age_trends_Acaa2_Gfap.txt")
age.trend.summary <- do.call(rbind, lapply(split(age.trend.table, age.trend.table$gene), function(one.gene) {
  data.frame(gene = one.gene$gene[1], peptides = nrow(one.gene), positive.slopes = sum(one.gene$slope.per.year > 0),
             P.below.0.1 = sum(one.gene$P < 0.1), median.slope.per.year = median(one.gene$slope.per.year))
}))
cat("\nAge trends within strains (log2 units per year)\n"); print(round_columns(age.trend.summary), row.names = FALSE)

# ---- Run record ----
write_run_info(file.path(output.folder, "run_info_4_analyze.txt"),
               list(peak.marker = peak.marker, peptide = peptide.name, proteome = proteome, candidate.genes = candidate.genes, lod.drop = lod.drop,
                    window = paste(window.dataset, window.from.mb, window.to.mb), canonical.arhgap10 = canonical.arhgap10),
               c(genotype.workbook, list.files(raw.folder, pattern = "\\.(json|vcf|txt)$", full.names = TRUE, recursive = TRUE)),
               c("GN4AI/apoe_chr8/4_analyze.R", "GN4AI/apoe_chr8/apoe_chr8_functions.R"))
