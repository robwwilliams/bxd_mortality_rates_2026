# A Chr 8 locus for hippocampal APOE protein in the BXD family, explored through GN4AI

1 December 2026. Exploratory: every analysis was chosen after the data were seen. Prepared by Opus 5.5 (Claude, Anthropic) at the request of Robert W Williams.

## Question

Rob asked whether Nr3c2, Arhgap10, Prmt9, Tmem184c or Ednra is likely to modulate APOE protein in the hippocampus. The five genes lie together on Chr 8 at 76.9–77.7 Mb, under the peak for the APOE peptide LQAEIFQAR. The peptide comes from GN873, the JAX BXD hippocampal SWATH proteome of Gómez-Pascual et al. (2026, *Cell Systems* 17:101488). Apoe is on Chr 7, so the locus acts at a distance.

## Methods: GN4AI, following SKILL.md

GeneNetwork's web site was slow, so the work went through GN4AI (vesuvio.pu.ac.ke/gn4, build bc70379).
- **Setup, as SKILL.md directs:** check the build and read the server's specification. Rob's token stayed out of the repository.
- **Data fetched:** per-mouse values with strain, age, diet and sex; marker positions; expression traits for each candidate; and 80 hippocampal probe sets near the peak.
- **Maps run on GeneNetwork's server:** GEMMA per mouse, with kinship leaving out one chromosome at a time (43–120 s), and R/qtl on strain means with 1,000 permutations (120 s).
- **Local sources:** B6 and D2 sequence variants (Arends founder file), per-strain genotypes (Rob's BXD workbook), UCSC gene models, UniProt and PubMed.
- **Faults for Pjotr Prins:** ready-made mapping requests carry a placeholder genotype path; `/compute/gemma` refuses covariates, with an error that says to use `/compute/gemma`; and per-strain genotypes are unavailable for expression traits.

## The locus

The mice are 196 females from 39 strains, aged 157–1,114 days, on chow or high fat; values are adjusted for age and diet.
- **Strength:** on strain means, LOD 3.94 at 76.94–77.44 Mb, against a 1,000-permutation threshold of 3.98 (genome-wide P ≈ 0.05). Per mouse, −log10 P is 5.94 (Bonferroni line 5.62).
- **Direction:** the D allele raises APOE by 0.24 log2 units, about 18%.
- **Interval:** the 1.5-LOD support interval (Dupuis and Siegmund 1999; Manichaikul et al. 2006) is 75.4–79.7 Mb, with 17 protein-coding genes. A few recombinant strains set its edges.
- **Protein, not one peptide:**
  - Two other APOE peptides and whole-protein APOE rise with D (P = 0.0005 to 0.005).
  - The effect does not change detectably with age.
  - Apoe mRNA does not map here in any of three hippocampal datasets.

## Hypotheses, and how far each got

| Hypothesis | Evidence | Status |
|---|---|---|
| **H1.** A variant in Nr3c2 changes APOE | 117 D2 variants, mostly intronic, none in the protein. No Nr3c2 mRNA difference by genotype. Known links run the other way: APOE4 raises this receptor (PMID 28337631) | Plausible biology, no supporting data |
| **H2.** A variant in Arhgap10 changes APOE | 915 D2 variants; one missense, S668N, between the RhoGAP and SH3 domains. Six hippocampal assays on four platforms shift at the APOE marker, in opposite directions: D higher in three 3′ assays (P = 3×10⁻⁶ to 0.003), lower in three central ones, including 1459609_at (LOD 12.9). B6-designed probes can only lower D, so the cis effect is real. Gene-level summaries net to zero, suggesting altered transcript structure | Leading candidate: regulated in cis, not yet linked to APOE |
| **H3.** The variant acts on a neighbor. Rob: "The variant and the affective gene can be quite far apart. FTO and IRX3/5 are the posterchild." | Prmt9, Tmem184c and Ednra are inside the interval. B6 and D2 share their sequence, so they could only be the genes acted on, and none shows an mRNA difference at the peak | Not excluded, not supported |
| **H4.** Another nearby gene | Of 80 probe sets at 74–81 Mb, only Arhgap10 and Rasd2 (just outside) pass a Bonferroni threshold. APOE's LOD falls to 1.76 at Rasd2 | Less likely |
| **H5.** Arhgap10 acts after transcription, via endosomes (Google Gemini) | APOE protein maps, Apoe mRNA does not. ARHGAP10 works with MICAL1 and Rab8/10 in endosomal export (PMID 32344433). But mRNA and protein track weakly in aging brain (Li et al. 2026, *Neuron*) | Consistent, untested |
| **H6.** Li et al.'s Acaa2 rises with age in BXD hippocampus | Within strains, Gfap rises (19 of 20 peptides). Acaa2 does not (6 peptides, none P < 0.1) | Not seen |

## What would settle it

1. **Count Arhgap10 isoforms by genotype in hippocampal RNA-seq** (exon or transcript level), to see which form the D allele favors.
2. **Repeat the strain tests as permutations on ATHENA;** P values here are uncorrected.
3. **Ask Junmin Peng and Xusheng Wang** if their proteomes include Arhgap10 and Nr3c2.
4. **Reconcile GN873's samples:** Results, Methods and GeneNetwork differ.
