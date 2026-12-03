# BXD lifespan maps, copied here for the Vita loci

These four files are copies, made on 2 December 2026, of maps made in Rob Williams's fork [robwwilliams/BxDLifeSpan](https://github.com/robwwilliams/BxDLifeSpan) (code at commit 21e73f8). The maps themselves are not committed there, so `UMHET3/bxd_support.R` reads them from here.

| File | Made by | Units |
|---|---|---|
| `qtl2_CD_means_equal_Progressive.txt.gz` | `qtl2_strainmeans.R`, 21 November 2026 | BXD strain means, chow |
| `qtl2_HF_means_equal_Progressive.txt.gz` | `qtl2_strainmeans.R`, 21 November 2026 | BXD strain means, high fat |
| `qtl2_CD_meansF1_add_Progressive.txt.gz` | `qtl2_strainF1.R`, 24 November 2026 | strain and F1 means together, chow |
| `qtl2_HF_meansF1_add_Progressive.txt.gz` | `qtl2_strainF1.R`, 24 November 2026 | strain and F1 means together, high fat |

- **All BXD mice with lifespans are females.**
- **Rows** are the 21,056 markers (mm10), with `Chr`, `Locus`, `cM` (the BXD map) and `Mb`.
- **Columns `20` to `770`** are T-ages in days: the mice alive at that age. Each cell is a signed −log10 *P* (1 d.f.; equal weights; kinship that leaves out the marker's chromosome), positive where the *D* allele lives longer.
- **Thresholds** (1,000 permutations of strains; `significant_loci.R` and `qtl2_strainF1_perm.R` in the fork): for strain means, 5% genome-wide at one T-age is 4.43 on either diet, and at any T-age 5.51 (chow) and 5.48 (high fat). Permutations are stable to T770 on chow and T620 on high fat.

**Don't edit these copies.** What the maps are and what they show: [`notes/BXD_mapping_status_2026-11-23.md`](../../notes/BXD_mapping_status_2026-11-23.md).
