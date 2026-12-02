# Power to detect two-locus epistasis in UM-HET3 mice

2 December 2026, version 2. New in this version: units in every table column, small ticks on Fig. 1, the scan with the sexes pooled (section 6), a scan anchored on Vita1a (section 8) and bins chosen from main effects (section 9). Sections 1 to 5 are a planning calculation: no interaction is fitted, and the data supply only the numbers of mice and the spread of lifespan. Sections 6, 8 and 9 use the published mice and are exploratory. Prepared by Fable 5.2 (Claude, Anthropic) at the request of Robert W Williams.

## Question

Rob asked for "power versus sample size versus interaction effect size for two-locus epistasis among the four genotypes", with 25,000 genotyped UM-HET3 mice in view. He also asked what an analysis "WITHOUT stratifying by sex might detect. We should have better power but at the cost of ignoring sex."

## Summary

- **With 25,000 mice,** a scan of all 1,471 pairs of Vita and Soma loci finds an interaction of 40 days in females and 48 days in males four times in five. That is 0.3% of the variance of lifespan.
- **With the 6,438 mice of Arends et al. (2026),** the same scan finds 78 and 95 days, which is 1.2% of the variance.
- **The rule:** the smallest interaction found falls with the square root of the number of mice. Four times the mice halve it.
- **For scale:** the four genotype means at a typical Vita locus span about 20 days in females and 42 days in males. Even with 25,000 mice, an interaction must be about as large as a main effect to be found.
- **The test:** narrower tests find interactions 10% to 15% smaller when the interaction lies between two haplotypes. They need one up to twice as large when a single genotype combination carries it. The 9 d.f. test is the safe choice for a scan.
- **A list fixed in advance** is worth about 40% more mice: with 41 listed pairs, the 40 days become 34.
- **Focusing the scan** helps about as much as doubling the mice. Anchored on Vita1a and its 25 partners, 25,000 mice find 33 / 40 days. In bins chosen from main effects (35 pairs), they find 26 to 41 days, and 20 to 31 if one allele contrast is named at each locus.
- **In the published mice, nothing passes:** not with the sexes pooled, not for Vita1a's partners, and not in the bins.
- **Pooling the sexes** gains only when the interaction is the same in both: 32 days in place of 39. It loses when one sex carries the interaction (60 to 67 days in place of 41 to 49), and it finds nothing when the sexes are opposite. With 25,000 mice, a test of both sexes that lets them differ is within 4 days of the best analysis in every case.

## 1. The model and the two shapes of interaction

The model is that of Arends et al., for the mice alive at T42:

lifespan = site + cohort + treatment + locus 1 + locus 2 + interaction + error

Each locus has four genotypes, a quarter of the mice each: the mother passes on C or B, and the father H or D. The two loci are on different chromosomes. The cofactors enter the calculation through the spread of lifespan that they leave unexplained (Table 1).

| Group | Mice alive at T42 (number) | s.d. of lifespan after the cofactors (days) |
|---|---|---|
| Females | 3,037 | 172 |
| Males | 3,401 | 223 |
| Sexes pooled, sex as a cofactor | 6,438 | 202 |

**Table 1 | The mice of Arends et al. and the spread of lifespan.** The cofactors are site, cohort and treatment. The calculation assumes the same spread and the same sex ratio (47.2% female) in 25,000 mice.

An interaction can take many shapes among 16 genotype combinations. Two simple ones bracket the range:

- **Haplotype interaction.** The effect of one parent's allele at locus 1 depends on one parent's allele at locus 2. Its size is a difference of differences. Example: paternal D at locus 2 adds 30 days in mice with maternal C at locus 1 and takes away 10 days in mice with maternal B, so the interaction is 40 days. It explains (interaction)² / 16 of the variance.
- **One combination.** One of the 16 two-locus genotypes lives longer or shorter than the two loci predict separately. Its size is that deviation in days. It explains 9 × (deviation)² / 256 of the variance, which is about half as much as a haplotype interaction of the same number of days.

Power depends on one number, the signal: the number of mice times the share of the variance that the test can see. The signal is a pure number without units; it is not in days. For a haplotype interaction it converts to days as 4 × s.d. × √(signal / mice). The power figures below come from the noncentral *F* distribution.

## 2. The tests and their thresholds

A threshold is the LOD at which *P* = 0.05 / tests, on the test's own degrees of freedom (Table 2).

| Test | d.f. | Tests (number) | LOD needed | Signal needed for 80% power (mice × share of variance; no units) | That signal as a haplotype interaction with 25,000 mice (days, females / males) |
|---|---|---|---|---|---|
| Any interaction (the published test) | 9 | 1,471 | 7.90 | 38.7 | 40 / 48 |
| Haplotype by haplotype | 4 | 1,471 | 5.61 | 31.9 | 36 / 44 |
| Four single contrasts | 1 | 5,884 | 4.30 | 28.0 | 34 / 41 |
| Any interaction, 41 listed pairs | 9 | 41 | 5.94 | 28.2 | 34 / 41 |
| Both sexes, sex-aware | 18 | 1,471 | 11.35 | 47.1 | 34 to 53 (Table 4) |

**Table 2 | Thresholds for one scan of 1,471 pairs.** The signal is not in days: 38.7 is the number of mice times the share of the variance that a test needs, and it happens to resemble the 40 days that it amounts to in females. The haplotype test asks whether the maternal or paternal allele at one locus changes the effect of the maternal or paternal allele at the other. The four single contrasts are the same four questions asked one at a time. Correcting for both sexes (2,942 tests) raises the first signal to 40.6 (41 / 49 days), and for all eight scans of the paper (11,768 tests) to 44.4 (42 / 52 days).

## 3. Power against the size of the interaction and the number of mice

![Fig. 1](../output/UMHET3_power/Fig1_Power_by_effect_size.png)

**Fig. 1 | With 25,000 mice, a haplotype interaction of 40 days in females or 48 days in males is found four times in five.** **a**,**b**, Power of the 9 d.f. test for any interaction between two loci against the size of a haplotype interaction, in females (**a**) and males (**b**). Lines indicate power for four numbers of genotyped mice (both sexes together; 47.2% are female), from the noncentral *F* distribution at *P* = 0.05 / 1,471 (Bonferroni for one scan of all pairs of Vita and Soma loci on different chromosomes; LOD ≥ 7.90). The top axis gives the interaction as a share of the variance of lifespan after site, cohort and treatment; the s.d. is in each panel. The dotted line marks 80% power. Mice alive at T42; now *n* = 3,037 females and 3,401 males. A planning calculation: no interaction is fitted.

![Fig. 2](../output/UMHET3_power/Fig2_Power_by_mice.png)

**Fig. 2 | Halving the interaction takes four times the mice.** **a**,**b**, Power of the same test against the number of genotyped mice (log2 scale) in females (**a**) and males (**b**). Lines indicate power for haplotype interactions of 20 to 120 days. Vertical dotted lines mark the 6,438 mice of Arends et al. and 25,000 mice; the horizontal dotted line marks 80% power. Test, threshold and mice as in Fig. 1.

![Fig. 3](../output/UMHET3_power/Fig3_Power_surface.png)

**Fig. 3 | Power over the number of mice and the size of the interaction.** **a**,**b**, Power of the 9 d.f. test in females (**a**) and males (**b**). Shading deepens in steps of 10% power; lines indicate 20%, 50%, 80% (heavy) and 95% power. Vertical dotted lines mark 6,438 and 25,000 mice. Test, threshold and mice as in Fig. 1.

## 4. The choice of test

| Shape | Test | With 6,438 mice (days, F / M) | With 12,500 (days, F / M) | With 25,000 (days, F / M) | With 50,000 (days, F / M) |
|---|---|---|---|---|---|
| Haplotype | Any interaction (9 d.f.) | 78 / 95 | 56 / 68 | 40 / 48 | 28 / 34 |
| Haplotype | Haplotype by haplotype (4 d.f.) | 71 / 86 | 51 / 62 | 36 / 44 | 25 / 31 |
| Haplotype | Four single contrasts (1 d.f.) | 66 / 81 | 48 / 58 | 34 / 41 | 24 / 29 |
| Haplotype | Any interaction, 41 listed pairs | 67 / 81 | 48 / 58 | 34 / 41 | 24 / 29 |
| One combination | Any interaction (9 d.f.) | 104 / 127 | 75 / 91 | 53 / 64 | 37 / 45 |
| One combination | Haplotype by haplotype (4 d.f.) | 142 / 173 | 102 / 124 | 72 / 88 | 51 / 62 |
| One combination | Four single contrasts (1 d.f.) | 201 / 246 | 144 / 176 | 102 / 125 | 72 / 88 |

**Table 3 | The smallest interaction found with 80% power, in days, females / males.** One sex at a time, 1,471 pairs unless a list is named. As shares of the variance, the first row is 1.28% / 1.14% with 6,438 mice and 0.33% / 0.29% with 25,000.

![Fig. 4](../output/UMHET3_power/Fig4_Smallest_interaction_by_test.png)

**Fig. 4 | The 9 d.f. test loses little to narrower tests for a haplotype interaction and gains much when one genotype combination carries the effect.** **a**–**d**, The smallest interaction found with 80% power against the number of genotyped mice (both axes log2), for a haplotype interaction in females (**a**) and males (**b**), and for one deviating genotype combination in females (**c**) and males (**d**). Lines indicate the three tests of Table 2 at *P* = 0.05 / tests for 1,471 pairs, and the 9 d.f. test for a list of 41 pairs fixed in advance (dashed). In **a** and **b** the dashed line lies on the line for the four single contrasts. Vertical dotted lines mark 6,438 and 25,000 mice.

- **A narrow test is a bet on the shape.** The 4 d.f. test sees four-ninths of a one-combination interaction, and each single contrast sees one-ninth.
- **A short list beats a clever test.** Naming 41 pairs in advance gains as much as the best narrow test, without the bet.

## 5. Pooling the sexes

Rob: "We should have better power but at the cost of ignoring sex." That holds only when the interaction is the same in both sexes. Three analyses are compared (Table 4, Fig. 5):

- **Sexes pooled:** one interaction term for all mice, with sex as a cofactor (9 d.f.). A single term estimates the average of the two sexes.
- **Each sex on its own:** as published, with twice the tests. The pair counts as found if it passes in either sex.
- **Sex-aware:** both sexes in one test that lets the interaction differ between them (18 d.f.). It is the sum of the two sexes' test statistics.

| The interaction is | Sexes pooled (days) | Each sex on its own (days) | Sex-aware (days) |
|---|---|---|---|
| The same in both sexes | 32 (63) | 39 (76) | 34 (67) |
| In females only | 67 (133) | 41 (80) | 44 (86) |
| In males only | 60 (119) | 49 (98) | 53 (105) |
| Opposite in the two sexes | not found | 39 (76) | 34 (67) |

**Table 4 | The smallest haplotype interaction found with 80% power, in days, with 25,000 mice (and with 6,438).** The size is that in the sex or sexes that carry the interaction.

![Fig. 5](../output/UMHET3_power/Fig5_Pooling_the_sexes.png)

**Fig. 5 | Pooling the sexes gains power only when the interaction is the same in both.** **a**–**d**, Power against the size of a haplotype interaction that is the same in both sexes (**a**), present in females only (**b**), present in males only (**c**) or of opposite sign in the two sexes (**d**). Lines indicate three analyses: one interaction term for both sexes with sex as a cofactor (black; 9 d.f., 1,471 tests), each sex on its own with the pair passing in either (teal; 9 d.f., 2,942 tests), and both sexes in one test that lets the interaction differ between them (magenta; 18 d.f., 1,471 tests). Solid lines, 25,000 mice; dashed lines, 6,438 mice. All at *P* = 0.05 / tests. In **d** the pooled analysis stays near zero.

- **Why pooling loses for one sex:** the pooled term estimates the average interaction, which is about half the real one, and half the size is a quarter of the variance.
- **Females lose more than males:** female lifespans vary less, so adding the noisier males dilutes a female interaction more than the reverse.
- **The sex-aware test is the safe choice.** It never needs more than 4 days above the best analysis with 25,000 mice.

## 6. What the present data already say (exploratory)

**Each sex on its own** (the tests of 30 November, `output/UMHET3_tukey/`):

- **Interactions of 78 days in females or 95 days in males** would have been found four times in five, and no pair passes. Interactions that large among these pairs are unlikely. Smaller ones are untested.
- **Adding the two sexes' tests** (the sex-aware test) changes nothing: no pair of Vita or Soma loci passes at any of the four T-ages. The nearest is Vita17a with Soma13b at T905 (LOD 6.15 in females and 3.98 in males; *P* = 0.35 after correction for 1,471 pairs).

**The sexes pooled** (`UMHET3/pooled_interactions.R`, run on 2 December; results in `output/UMHET3_pooled/`). Rob: "I am curious what a reanalysis of Arends WITHOUT stratifying by sex might detect." One interaction term for both sexes was fitted to all mice alive at T42, T365, T740 and T905, in two ways: with sex, site, cohort and treatment as cofactors (the model as the paper's Methods write it), and with the cofactors and the two loci fitted to each sex. Pairs with VitaXa are left out. Each scan has 1,416 published pairs, 1,169 pairs of control markers and 1,000 permutations.

- **No pair passes.** In none of the eight scans does a pair of Vita or Soma loci reach the Bonferroni line (LOD 7.88) or the permutation threshold (LOD 7.7 to 8.0).
- **The counts match chance.** Of 1,416 pairs, 49 to 69 reach LOD 3.8, where permutations give 59 to 61 (central 95%: 40 to 83).
- **The nearest is Vita4a with Vita10a at T740:** LOD 7.46, *P* = 0.10 for its scan (0.21 with cofactors by sex). Both sexes contribute (LOD 4.17 in females, 4.08 in males), which is the case pooling was meant to catch. Vita10a with Soma4a, 22 Mb from Vita4a, is the nearest at T42 (LOD 7.15; *P* = 0.17), so the two are one signal between proximal Chr 4 and Chr 10. It is a candidate to name in advance for the new mice, not a finding.
- **Control pairs exceed chance, and I cannot say why.** Of 1,169 control pairs, 62 to 71 reach LOD 3.8, where permutations of the same pairs give about 50 (central 95%: 32 to 74); only 2% to 16% of permutations reach the count seen. The excess is spread over all 50 control markers. It may be diffuse real interaction, or genotype calls that differ between batches together with site-by-cohort effects that the model leaves out. Either way, Vita and Soma loci show less interaction than unlinked markers, not more.
- **No pooled scan was published.** Supplementary Table 12 has sheets for females and males only, and in the public code (`GxG_Mapping.R`, DannyArends/UM-HET3 at e6c268c) the block labeled "Combined" selects the females.

## 7. What this suggests for the 25,000 mice

- **Fix the list first.** Name the pairs, the survivorship, the test and the threshold before the new mice are analyzed, and record them here. With 41 pairs the 18,562 new mice form an independent test (Table 5).
- **Use the sex-aware test,** unless there is a reason to expect the same interaction in both sexes.
- **Keep the 9 d.f. test for discovery.** Add narrower tests only as named, counted extras.
- **Set thresholds on the test's own d.f. or by permutation,** and run the same scan on control markers.

| LOD of a pair now (one sex) | Its estimated share of variance (%) | Power if the true share is all of that (%) | Power if half (%) | Power if a quarter (%) |
|---|---|---|---|---|
| 4.0 | 0.3 | 77 | 26 | 6 |
| 5.0 | 0.4 to 0.5 | 97 | 53 | 14 |
| 5.5 | 0.5 | 99 | 66 | 19 |

**Table 5 | If a published pair were real: the power to confirm it in the 18,562 mice still to come.** The pair is one of 41 listed pairs (9 d.f. test, LOD ≥ 5.94). The estimate of the share takes off the 1.95 LOD that chance adds to every 9 d.f. test. Estimates from pairs chosen for their high LODs are too large, so the columns for half and a quarter are the realistic ones.

Later survivorships have fewer mice but less spread, so smaller interactions come within reach (Table 6). The four survivorships share mice and are not four independent chances.

| Survivorship | Mice now (number, F / M) | s.d. after cofactors (days, F / M) | Smallest interaction now (days, F / M) | With 25,000 mice (days, F / M) |
|---|---|---|---|---|
| T42 | 3,037 / 3,401 | 172 / 223 | 78 / 95 | 40 / 48 |
| T365 | 3,011 / 3,238 | 162 / 197 | 74 / 86 | 37 / 44 |
| T740 | 2,487 / 2,190 | 120 / 122 | 60 / 65 | 30 / 33 |
| T905 | 1,471 / 1,269 | 84 / 87 | 55 / 61 | 28 / 31 |

**Table 6 | The smallest haplotype interaction found with 80% power at each survivorship.** The 9 d.f. test, one sex at a time, 1,471 pairs, at the present survival to each T-age.

## 8. A scan anchored on Vita1a (exploratory)

Rob: "Based on other work we have talked about Vita1a is likely to involve Atp6v1h, and we would love to use this anchor point AND epistasis to highlight functional pairs. That impacts/contrains our ability to select specific tests (in interesting ways)."

An anchor changes the calculation in two ways (Table 7).

- **Fewer tests.** Vita1a has 25 partners among the Vita loci on other chromosomes, so the LOD needed falls from 7.90 to 5.66.
- **A named contrast.** If one parent's alleles carry the anchor's effect, that contrast can be named in advance and tested against the partner's four genotypes (3 d.f.; LOD 3.21 for 25 partners). The bet is that the interaction runs through the same alleles as the main effect.

| Design | With 6,438 mice (days, F / M) | With 25,000 (days, F / M) | In the 18,562 new mice (days, F / M) |
|---|---|---|---|
| Any interaction (9 d.f.), 25 partners | 65 / 79 | 33 / 40 | 38 / 47 |
| Any interaction (9 d.f.), 10 partners | 61 / 75 | 31 / 38 | 36 / 44 |
| Any interaction (9 d.f.), 1 partner named | 50 / 61 | 25 / 31 | 29 / 36 |
| Named contrast (3 d.f.), 25 partners | 56 / 68 | 28 / 34 | 33 / 40 |
| Named contrast (3 d.f.), 10 partners | 52 / 64 | 26 / 32 | 31 / 37 |
| Named contrast (3 d.f.), 1 partner named | 41 / 50 | 21 / 26 | 24 / 30 |

**Table 7 | A scan anchored on one locus: the smallest haplotype interaction found with 80% power.** Trimming the list from 25 partners to 10 gains 2 days, so a list should be trimmed for what it can explain, not for power.

**Vita1a in the published mice** (`UMHET3/anchor_pairs.R`; `output/UMHET3_pooled/anchor_Vita1a.txt`):

- **Its three best partners are in females at T42:** Vita6b (LOD 5.47; *P* = 0.003), Vita11a (4.68; 0.011) and Vita9a (4.65; 0.012). These are the Atp6v1h partnerships named in the legend of the paper's Fig. 5. That legend places Pex5, Phb2, Foxm1 and Etfrf1 in Vita6a; Supplementary Table 1 and the LODs place them in Vita6b.
- **None passes, even counting only Vita1a's 25 partners.** After that correction the three are at *P* = 0.07, 0.28 and 0.29. All 25 partners together give *P* = 0.08.
- **Vita1a does not stand out as an anchor.** With each Vita locus taken as the anchor in turn, in each sex, pooled, and at each T-age, Vita1a in females at T42 ranks 27th of 344 by its partners together and 20th by its best partner.
- **With the sexes pooled** the same three partners weaken (Vita6b LOD 4.53, Vita9a 4.23, Vita11a 3.18): in males Vita6b is at LOD 1.47.
- **The new mice can settle the three.** Named in advance as three tests in the 8,757 new females, Vita6b is confirmed 88% of the time if it explains half the variance it appears to, and the other two 75%. If a quarter, 48% and 34%.

**What an anchor can and cannot do:**

- **Most partner loci are too wide to name a gene.** Vita1a holds 14 protein-coding genes, but Vita6b holds 413, Vita9a 371 and Vita11a 154. Only four Vita loci hold fewer than 125: Vita1a, Vita1b (43), Vita14b (67) and Vita15b (123). The five pairs among those four show nothing in the published mice (smallest *P* = 0.03 of 60 tests).
- **The anchor's genotypes must be right first.** The Vita1a marker is one of those with miscalled paternal genotypes at two sites (errata draft, item A5).
- **A list cannot be chosen and tested in the same mice.** The 6,438 mice named the three partners; only the new mice can test them.
- **Only partners that vary can be seen.** A gene that works with Atp6v1h but has no functional variant among the four founders is invisible to this test.

## 9. Bins chosen from main effects (exploratory)

Rob: "Pick sets of Vita loci by sex AND by age-range of greatest effects AND by highest LOD AND smallest confidence interval in terms of protein-coding genes. Pair-scan bins of no more than 6 Vita loci. And no more than 3 bins per sex."

**What is sound in this.** The loci are chosen from main effects, and in a balanced cross a main effect and an interaction are separate contrasts. So choosing loci this way does not bias an interaction test in the same mice, which choosing pairs by their interaction LODs does.

**What needed fixing, and the rule used** (`UMHET3/nominate_bins.R`):

- **The four criteria pull apart.** Only four Vita loci hold fewer than 125 genes, and the loci with the highest LODs are wide. So sex and age define the bins, the LOD decides which loci enter and fill them, and the gene count names each bin's anchor: the locus with the fewest genes.
- **Sex:** a locus enters a sex if its largest LOD in that sex, over all T-ages, is at least 3.0 (Supplementary Table 9). That is a filter, not a claim.
- **Age:** the class of the T-age at which that LOD is largest: early (before T365), mid (T365 to T739) or late (from T740). The pairs of a bin are tested among the mice alive at the start of its class (T42, T365, T740).
- **One locus per chromosome in a bin,** since linked loci cannot be paired, and at most six loci, by LOD.
- **Every test counts.** The threshold is set over all pairs of all bins and both sexes.

| Bin (tested at) | Loci: largest LOD; protein-coding genes (anchor in bold) | Pairs (number) |
|---|---|---|
| Females, early (T42) | **Vita9a** 5.71; 371. Vita2a 4.96; 431 | 1 |
| Females, mid (T365) | Vita2c 8.13; 238. **Vita1a** 3.35; 14. Vita12a 3.02; 172 | 3 |
| Females, late (T740) | **Vita1b** 4.55; 43. Vita9b 4.12; 259. Vita11b 4.07; 896 | 3 |
| Males, early (T42) | **Vita15b** 5.73; 123. Vita2a 5.54; 431. Vita1c 5.51; 200. Vita14a 5.36; 165. Vita6b 5.27; 413. Vita11c 4.91; 410 | 15 |
| Males, mid (T365) | Vita4a 9.00; 233. **Vita11a** 4.21; 154. Vita17a 4.02; 899 | 3 |
| Males, late (T740) | Vita9c 4.98; 206. **Vita1a** 4.84; 14. Vita10a 4.29; 421. Vita5a 4.05; 213. Vita3a 3.83; 628 | 10 |

**Table 8 | Six bins of Vita loci nominated from the main effects of Arends et al. (an example): 35 pairs, 7 in females and 28 in males.** LODs are the largest in that sex over all T-ages (Supplementary Tables 9.2 and 9.3); gene counts are from Supplementary Table 13. Vita1a and Vita12a in females are below LOD 3.74, the genome-wide 10% line of the errata draft. Vita3a, Vita5a and Vita11b lose support in that draft.

| Bin | Any interaction, 9 d.f.: now (days) | With 25,000 mice (days) | Named contrasts, 1 d.f.: now (days) | With 25,000 mice (days) |
|---|---|---|---|---|
| Females, early | 66 | 33 | 50 | 26 |
| Females, mid | 62 | 31 | 48 | 24 |
| Females, late | 51 | 26 | 39 | 20 |
| Males, early | 80 | 41 | 62 | 31 |
| Males, mid | 73 | 37 | 56 | 28 |
| Males, late | 55 | 28 | 42 | 21 |

**Table 9 | The smallest haplotype interaction found with 80% power in each bin.** Bonferroni over the 35 pairs: LOD 5.85 on 9 d.f. The last two columns are for a test of one allele contrast named at each locus (LOD 2.21 on 1 d.f.). A blind scan of 1,471 pairs at T42 finds 78 / 95 days now and 40 / 48 with 25,000 mice.

**What the strategy does going forward:**

- **As much as doubling the mice, or more.** With 25,000 mice the bins find interactions 15% to 40% smaller than a blind scan does, and 35% to 55% smaller with named contrasts. Doubling the mice gives 29%. Later bins gain most, because lifespan varies less among mice that are already old.
- **It makes a result believable.** Thirty-five tests, written down before the mice are typed, leave little room to choose among analyses afterward.
- **It finds only what it looks at.** The strongest pair of the pooled scan, Vita4a with Vita10a, falls in two different male bins and would not have been tested.
- **Females fill one bin, not three.** Seven female loci pass LOD 3.74, on four chromosomes. Six of them have LODs within 1 of their largest from about T35 to T590 or later, so they do not sort by age. Male loci do.
- **The age class is fragile.** A locus whose LOD is flat over hundreds of days changes class with a small change in the data. The ranges are in `output/UMHET3_bins/vita_main_effects.txt`.
- **A bin points to loci, not genes.** The 35 pairs span 2,400 to 264,000 pairs of genes. Only the three bins that hold Vita1a or Vita1b come near a gene.

**The bins in the published mice.** None of the 35 pairs passes (smallest *P* = 0.81 after correction). Four have *P* < 0.05 where chance gives 1.8, and the mean LOD is 2.04 where chance gives 1.95. The nearest are Vita15b with Vita6b (males, T42; LOD 4.21) and Vita1a with Vita3a (males, T740; LOD 4.16).

## 10. Limits

- **Genotypes** are taken as known, a quarter each, at unlinked loci. Uncertain genotypes and linked loci lower the power a little. Pairs with VitaXa (3 d.f.) are not covered.
- **The spread of lifespan** is taken as unchanged in 25,000 mice. More cohorts and treatments could change it.
- **Lifespan is not normally distributed.** With thousands of mice the *F* test still holds: the permutations of 30 November gave counts within 4% of theory.
- **The power is for one named pair.** With several real interactions, the chance of finding at least one is higher.
- **The scale for main effects** (20 and 42 days) comes from fitted genotype means at loci chosen for their effects, so it is too high.
- **The scan's behavior with no interaction is not fully understood.** Pairs of control markers reach LOD 3.8 more often than their own permutations do (section 6).
- **Tukey's 1 d.f. test** is not covered. Its power depends on the two main effects as well as the interaction.

## Files

- `UMHET3/epistasis_power.R`: the power calculation and the figures. Run from the repository root with no arguments.
- `output/UMHET3_power/power_tables.txt`: every number of sections 1 to 5, 7 and Table 7 (Tables A to J).
- `UMHET3/pooled_interactions.R` and `output/UMHET3_pooled/`: the scan with the sexes pooled, its report and its permutations.
- `UMHET3/anchor_pairs.R` and `output/UMHET3_pooled/anchor_Vita1a.txt`: Vita1a against the other Vita loci.
- `UMHET3/nominate_bins.R` and `output/UMHET3_bins/`: the bins, their pairs and their power.
- `output/UMHET3_power/Fig1` to `Fig5` (.svg, with .png previews) and `power_run_info.txt`.
