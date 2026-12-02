# A Chr 8 locus for hippocampal APOE protein: code

**Exploratory, 1 December 2026.** These scripts give the numbers in [notes/Report_GN4AI_APOE_Chr8_01Dec2026_v1.md](../../notes/Report_GN4AI_APOE_Chr8_01Dec2026_v1.md). They were tidied from scratch scripts written while Rob and Claude (Opus 5.5) worked through the question. Every analysis was chosen after the data were seen.

The question was whether Nr3c2, Arhgap10, Prmt9, Tmem184c or Ednra could modulate APOE protein in the hippocampus. All five lie under a Chr 8 peak for the APOE peptide LQAEIFQAR, in GeneNetwork dataset GN873 (JAX BXD hippocampal proteome, Gómez-Pascual et al. 2026).

## Steps

Run from the repository root. Steps 1 and 3 need a GN4AI token, kept in a file outside the repository.

```bash
GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/apoe_chr8/1_fetch.sh
```

```bash
LC_ALL=C.UTF-8 Rscript GN4AI/apoe_chr8/2_map_bodies.R
```

```bash
GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/apoe_chr8/3_map.sh
```

```bash
LC_ALL=C.UTF-8 Rscript GN4AI/apoe_chr8/4_analyze.R
```

| Step | What it does | Time |
|---|---|---|
| `1_fetch.sh` | Fetches the data through GN4AI (about 175 calls, each logged in `output/GN4AI/apoe_chr8/calls.txt`): the peptides, the mice's strain, age and diet, hippocampal mRNA of the candidates, the Arhgap10 assays and the probe sets near the peak. Also fetches gene models and one stretch of sequence from UCSC, ARHGAP10 from UniProt, and DBA/2J and C57BL/6J variants from the Arends founder file. | 3 min |
| `2_map_bodies.R` | Builds three mapping requests: GEMMA per mouse on raw and on age- and diet-adjusted values, and R/qtl on strain means with 1,000 permutations. | seconds |
| `3_map.sh` | Sends them to GeneNetwork, which maps on its own server. | 1–5 min |
| `4_analyze.R` | Every table in `output/GN4AI/apoe_chr8/`, from the replies. Its header states each model. | seconds |

`apoe_chr8_functions.R` holds the small helpers that steps 2 and 4 share. Each R step writes a run record (`run_info_*.txt`): its settings, and the md5 of every input and of the code.

## Inputs that are not in the repository

- **`data/local/Arends_Supplementary_Table_17_Founder_sequence_variants_18Aug2025.zip`:** founder variants, GRCm38. It is 629 MB, too large for GitHub.
- **`data/local/BXD_final_Genotypes_DGA_RWW_21Dec2025_based_on_v050423.xlsx`:** BXD genotypes per strain. GN4AI does not give per-strain genotypes for expression traits.
- **The replies of steps 1 and 3,** in `data/local/GN4AI/apoe_chr8/` (about 20 MB).

## Check against the report

A full rerun on 1 December 2026 (GN4AI build bc70379) reproduced every number in the report:
- **Strain-mean LOD:** 3.94.
- **Per-mouse −log10 P:** 5.94.
- **D allele effect:** +0.24.
- **1.5-LOD interval:** 75.38–79.70 Mb, holding 17 genes.
- **APOE peptides, Arhgap10 assays, age effects and Acaa2 and Gfap trends:** as reported.

The one exception is the permutation threshold, which was 3.83 on this run and 3.98 on the first. Pooled over the 2,000 permutations, the genome-wide P for LOD 3.94 is 0.050.

## Two things to know about GN4AI

- **`/compute/rqtl` takes no permutation seed,** so its significance threshold differs slightly from run to run. The reply keeps all 1,000 permutation maxima.
- **`/compute/gemma` refuses covariates.** Step 2 therefore removes age and diet before sending the values.
