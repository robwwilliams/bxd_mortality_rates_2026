# Power to detect two-locus epistasis in UM-HET3 mice

2 December 2026, version 4. New in this version: two more factors for choosing loci, replication in BXD females and the ITP drug subgroups (section 10), with the bins of section 9 redrawn under them. Version 3 chose the bins from the LODs and intervals expected with 25,000 mice. Version 2 added units in every table column, small ticks on Fig. 1, the scan with the sexes pooled (section 6), a scan anchored on Vita1a (section 8) and the first bins. Sections 1 to 5 are a planning calculation: no interaction is fitted, and the data supply only the numbers of mice and the spread of lifespan. Sections 6, 8, 9 and 10 use the published mice and are exploratory. Prepared by Fable 5.2 (Claude, Anthropic) at the request of Robert W Williams.

## Question

Rob asked for "power versus sample size versus interaction effect size for two-locus epistasis among the four genotypes", with 25,000 genotyped UM-HET3 mice in view. He also asked what an analysis "WITHOUT stratifying by sex might detect. We should have better power but at the cost of ignoring sex."

## Summary

- **With 25,000 mice,** a scan of all 1,471 pairs of Vita and Soma loci finds an interaction of 40 days in females and 48 days in males four times in five. That is 0.3% of the variance of lifespan.
- **With the 6,438 mice of Arends et al. (2026),** the same scan finds 78 and 95 days, which is 1.2% of the variance.
- **The rule:** the smallest interaction found falls with the square root of the number of mice. Four times the mice halve it.
- **For scale:** the four genotype means at a typical Vita locus span about 20 days in females and 42 days in males. Even with 25,000 mice, an interaction must be about as large as a main effect to be found.
- **The test:** narrower tests find interactions 10% to 15% smaller when the interaction lies between two haplotypes. They need one up to twice as large when a single genotype combination carries it. The 9 d.f. test is the safe choice for a scan.
- **A list fixed in advance** is worth about 40% more mice: with 41 listed pairs, the 40 days become 34.
- **Focusing the scan** helps about as much as doubling the mice. Anchored on Vita1a and its 25 partners, 25,000 mice find 33 / 40 days. In bins chosen from main effects (27 pairs), they find 25 to 40 days, and 19 to 31 if one allele contrast is named at each locus.
- **The Vita loci themselves should sharpen with 25,000 mice:** LODs about 3.9 times as high, and intervals about a quarter of today's size (from 35 Mb to 9 Mb on average, and from a median of 258 protein-coding genes to 66). A cautious reading puts the intervals at 40% to 53% of today's size.
- **Four Vita loci also show in BXD females:** Vita1a, Vita1b, Vita2c and Vita9b. They hold the only four BXD loci that are genome-wide significant at one T-age, and all four act in UM-HET3 females. Today the BXD intervals cut Vita1a from 14 genes to 9 (to 3 with the F1 hybrids, Atp6v1h among them) and Vita1b from 42 to 11 (Sdhaf4 among them).
- **Drug subgroups:** no published mouse had rapamycin. Between controls and mice on drugs with no effect of their own, Vita1b alone hints at a locus-by-treatment interaction, in both sexes. But the genotype fault on proximal Chr 1 differs between controls and treated mice, and that alone can produce such a hint. The rapamycin result at Vita1a and Vita1b needs the same check.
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

## 9. Bins chosen from main effects, as expected with 25,000 mice (exploratory)

Rob: "Pick sets of Vita loci by sex AND by age-range of greatest effects AND by highest LOD AND smallest confidence interval in terms of protein-coding genes. Pair-scan bins of no more than 6 Vita loci. And no more than 3 bins per sex." And, on the bins of version 2, which were chosen from today's LODs and intervals: "Select by Arends, but using LODs and intervals we expect to have with 25,000 line. The intervals will be much smaller, the LODs much higher." He then added two factors, replication in BXD females and in the ITP drug subgroups. Section 10 gives the evidence for them, and the bins below already use them.

**What is sound in this.** The loci are chosen from main effects, and in a balanced cross a main effect and an interaction are separate contrasts. So choosing loci this way does not bias an interaction test in the same mice, which choosing pairs by their interaction LODs does.

**The projection from 6,438 mice to 25,000** (3.88 times as many, with the same sexes, sites, treatments and survival):

- **A LOD has two parts.** Chance alone gives a main effect about 0.65 LOD (3 d.f.). The rest is signal, and the signal grows in proportion to the mice. So a LOD of 5 today is expected to be (5 − 0.65) × 3.88 + 0.65 = 17.5.
- **An interval shrinks as the signal grows.** The 1.5-LOD interval is in inverse proportion to the signal, so every interval is expected to be 1/3.88 of today's, about a quarter.
- **The paper's own intervals follow this law.** Across the 28 autosomal Vita loci, the size of the interval falls with the signal with a slope of −1.19 on a log scale (standard error 0.45), where the law says −1. The sizes are 1.13 times the law's prediction at the median, and 0.17 to 2.3 times across loci.
- **Genes are counted, not named.** A new interval will be drawn about a new peak, somewhere in today's interval. Vita1a's 14 protein-coding genes should become about 4, but the projection cannot say whether Atp6v1h will be one of them.
- **Each projection has a cautious end.** Today's LODs are estimates, and loci chosen for a high LOD run high. The cautious end uses the lower 90% confidence limit of each signal in place of its estimate. It gives about half the expected LOD, and intervals of 40% to 53% of today's size in place of 26%.
- **The assumption about markers:** enough of them that the mice set the interval, not the gaps between markers. The 891 markers of the paper lie about 3 Mb apart.

| LOD today | Expected LOD with 25,000 mice | Cautious end (LOD) | Interval and genes expected (% of today's) | Cautious end (% of today's) |
|---|---|---|---|---|
| 3.0 | 9.8 | 4.3 | 26 | 65 |
| 4.0 | 13.7 | 6.9 | 26 | 54 |
| 5.0 | 17.5 | 9.6 | 26 | 48 |
| 6.0 | 21.4 | 12.5 | 26 | 45 |
| 7.0 | 25.3 | 15.5 | 26 | 43 |
| 8.0 | 29.2 | 18.5 | 26 | 41 |
| 9.0 | 33.1 | 21.6 | 26 | 40 |

**Table 8 | What a main-effect LOD of today is expected to become with 25,000 mice.** The cautious end uses the lower 90% confidence limit of the signal. The 28 autosomal Vita loci have intervals of 35 ± 19 Mb today (mean ± s.d.) and are expected to have 8.9 ± 4.8 Mb. Their median count of protein-coding genes falls from 258 to 66.

**The rule, with Rob's four criteria and his two added factors in force** (`UMHET3/nominate_bins.R`):

- **Sex and LOD:** a locus enters a sex if even the cautious end of its expected LOD in that sex passes the genome-wide 5% line (LOD 4.10 by permutation; the 3.95 printed in the paper gives the same loci). That needs a largest LOD of 2.93 in that sex today.
- **Interval:** it must be expected to hold at most 125 protein-coding genes. Four of the 28 loci meet that today. With 25,000 mice 25 should, and 16 at the cautious end.
- **Age:** the class of the T-age at which the LOD in that sex is largest: early (before T365), mid (T365 to T739) or late (from T740). The pairs of a bin are tested among the mice alive at the start of its class (T42, T365, T740).
- **A bin keeps one locus per chromosome and at most six loci,** taken in this order: loci whose effect a drug changes (Vita1a and Vita1b, on Rob's statement about rapamycin), then loci replicated in BXD females, then the loci expected to hold the fewest genes. Its anchor is the first of them.
- **A locus replicated in BXD** holds no more genes than its BXD interval overlaps.
- **Every test counts.** The threshold is set over all pairs of all bins and both sexes.

| Bin (tested at) | Locus (anchor in bold) | Largest LOD in that sex today | Expected LOD (cautious end) | Genes today (number) | Genes expected (cautious end) | Added factor |
|---|---|---|---|---|---|---|
| Females, early (T42) | **Vita9a** | 5.71 | 20.3 (11.7) | 371 | 96 (171) | |
| | Vita2a | 4.96 | 17.4 (9.5) | 431 | 111 (200) | |
| Females, mid (T365) | **Vita1a** | 3.35 | 11.1 (5.2) | 14 | 4 (6) | drug; BXD |
| | Vita2c | 8.13 | 29.7 (18.9) | 238 | 61 (98) | BXD |
| | Vita12a | 3.02 | 9.8 (4.3) | 172 | 44 (82) | |
| Females, late (T740) | **Vita1b** | 4.55 | 15.8 (8.4) | 43 | 11 (18) | drug; BXD |
| | Vita9b | 4.12 | 14.1 (7.2) | 259 | 67 (113) | BXD |
| Males, early (T42) | **Vita14b** | 3.77 | 12.8 (6.3) | 67 | 17 (33) | |
| | Vita15b | 5.73 | 20.4 (11.7) | 123 | 32 (56) | |
| | Vita6a | 4.14 | 14.2 (7.3) | 143 | 37 (76) | |
| | Vita1c | 5.51 | 19.5 (11.1) | 200 | 52 (93) | |
| | Vita2b | 3.74 | 12.6 (6.2) | 265 | 68 (114) | |
| | Vita18a | 3.73 | 12.6 (6.2) | 352 | 91 (178) | |
| Males, mid (T365) | **Vita11a** | 4.21 | 14.5 (7.4) | 154 | 40 (81) | |
| | Vita4a | 9.00 | 33.1 (21.6) | 233 | 60 (93) | |
| Males, late (T740) | **Vita1a** | 4.84 | 16.9 (9.2) | 14 | 4 (6) | drug; BXD |
| | Vita9b | 3.79 | 12.8 (6.3) | 259 | 67 (113) | BXD |
| | Vita5a | 4.05 | 13.8 (7.0) | 213 | 55 (114) | |
| | Vita10a | 4.29 | 14.8 (7.7) | 421 | 108 (214) | |

**Table 9 | Six bins of Vita loci chosen from the main effects of Arends et al. as expected with 25,000 mice (an example): 19 places, 27 pairs, 5 in females and 22 in males.** Loci are in the order of the rule. Added factor: "drug" is Rob's statement that rapamycin changes the locus's effect, which no data here can test; "BXD" is replication in BXD females (section 10). LODs are the largest in that sex over all T-ages (Supplementary Tables 9.2 and 9.3). Intervals and peak LODs are from Table 1 of the paper, and gene counts from Supplementary Table 13. Vita5a loses support in the errata draft.

**Loci that passed the LOD line but were left out:**

- **Too many genes even then:** Vita11b in females (231 expected), and Vita17a (232) and Vita3a (162) in males.
- **A locus on the same chromosome was kept ahead of it.** In females: Vita2b (Vita2c kept) and Vita9c (Vita9b). In males: Vita14a (Vita14b), Vita1d (Vita1c), Vita15a (Vita15b), Vita6b (Vita6a), Vita2a (Vita2b), Vita4b (Vita4a), Vita1b (Vita1a), and Vita9c and Vita9a (Vita9b).
- **The bin was full:** Vita13a and Vita11c in males, early.

| Bin | Any interaction, 9 d.f.: now (days) | With 25,000 mice (days) | Named contrasts, 1 d.f.: now (days) | With 25,000 mice (days) |
|---|---|---|---|---|
| Females, early | 65 | 33 | 50 | 25 |
| Females, mid | 61 | 31 | 47 | 24 |
| Females, late | 50 | 25 | 38 | 19 |
| Males, early | 79 | 40 | 60 | 31 |
| Males, mid | 72 | 36 | 55 | 28 |
| Males, late | 54 | 27 | 41 | 21 |

**Table 10 | The smallest haplotype interaction found with 80% power in each bin.** Bonferroni over the 27 pairs: LOD 5.70 on 9 d.f. The last two columns are for a test of one allele contrast named at each locus (LOD 2.10 on 1 d.f.). A blind scan of 1,471 pairs at T42 finds 78 / 95 days now and 40 / 48 with 25,000 mice.

**What the projection changes, and what it leaves alone:**

- **It does not reorder the loci.** Every signal is multiplied by the same 3.88 and every interval divided by it. The strongest locus today is expected to be the strongest then, and the tightest the tightest.
- **It changes how many loci clear a bar.** That is what lets all four criteria hold at once. Today the gene criterion leaves four loci. With 25,000 mice it should leave 25.
- **Who enters a sex is as in version 2.** The cautious rule needs a LOD of 2.93 today, close to the 3.0 used there.
- **Gene count fills the bins, after the two added factors.** Where two candidates share a chromosome, the tighter one is kept even where the other has the higher LOD: Vita14b over Vita14a, Vita6a over Vita6b and Vita2b over Vita2a in males. On Chr 9 the BXD females now decide: Vita9b, which they replicate, is kept over the tighter Vita9c in both late bins. That is the one change from version 3.

**What the strategy does going forward:**

- **As much as doubling the mice, or more.** With 25,000 mice the bins find interactions 17% to 44% smaller than a blind scan does, and 35% to 56% smaller with named contrasts. Doubling the mice gives 29%. Later bins gain most, because lifespan varies less among mice that are already old.
- **It makes a result believable.** Twenty-seven tests, written down before the mice are typed, leave little room to choose among analyses afterward.
- **It comes much nearer to genes.** A pair of loci holds 2,400 to 160,000 pairs of genes today (median 28,600). With 25,000 mice that should be 160 to 10,600 (median 1,900), about a fifteenth. Pairs with Vita1a should hold 160 to 390.
- **It finds only what it looks at.** The strongest pair of the pooled scan, Vita4a with Vita10a, falls in two different male bins and would not have been tested.
- **The female bins are where the new mice will change most.** Nine loci enter in females, in five pairs. Eight more have a largest LOD between 2.0 and 2.93 in females today: Vita1c, Vita3a, Vita11a, Vita11c, Vita13a, Vita14a, Vita15a and Vita18a. If those LODs hold up they will pass easily, but chance alone gives a LOD of 2.0 to one test in 38, and each locus had 72 T-ages to reach it. In males only Vita2c and Vita12a are in that range.
- **The age class is fragile.** A locus whose LOD is flat over hundreds of days changes class with a small change in the data. The ranges are in `output/UMHET3_bins/vita_main_effects.txt`.

**The bins in the published mice.** None of the 27 pairs passes (smallest *P* = 0.34 after correction). One has *P* < 0.05 where chance gives 1.4, and the mean LOD is 1.94 where chance gives 1.95. The nearest is Vita14b with Vita2b (males, T42; LOD 4.60, *P* = 0.0125). The one pair of two loci that both replicate in BXD, Vita1b with Vita9b in females at T740, has LOD 3.21 (*P* = 0.10).

## 10. Two more factors: BXD females and the ITP drug subgroups (exploratory)

Rob: "Two other factors: 1. Replication of loci in BXD females and 1.5 BXD confidence interval 2. Replication of loci is ITP drug treatment subgroups. Rapamycin has a pure interaction effect at Vita1a and Vita1b. That is a huge mechanistic clue that screams 'yep Atp6v1h is a wonderful candidate'. And Sdhaf4 in Vita1b."

### Factor 1: BXD females

**What was done** (`UMHET3/bxd_support.R`; no model fitted). The BXD maps of lifespan are strain means of females, on chow and on high fat, at T-ages 30 days apart. For each Vita locus the script takes the largest −log10 *P* among the BXD markers inside the locus's interval in UM-HET3. It then asks how often a window of the same length, placed anywhere else in the BXD genome, does as well. A locus counts as replicated if fewer than 2.5% of windows do, on either diet.

**Four loci replicate, where chance gives 1.4:**

| Vita locus | Diet | BXD peak (Mb) | −log10 *P* | T-age (days) | Allele that lives longer | Windows that do as well (%) | BXD 1.5-LOD interval (Mb): strain means; with F1s | Genes of the locus inside it (number): strain means; with F1s |
|---|---|---|---|---|---|---|---|---|
| Vita1a | chow | 5.0 | 6.26 | 770 | *D* | 0.1 | 4.86 to 10.43; 4.86 to 5.52 | 9 of 14; 3 |
| Vita1b | high fat | 23.5 | 5.01 | 20 | *D* | 0.6 | 22.37 to 25.53; 22.37 to 25.38 | 11 of 42; 11 |
| Vita2c | high fat | 157.5 | 4.85 | 260 | *B* | 1.4 | 152.47 to 159.04; the same | 123 of 238; 123 |
| Vita9b | chow | 106.9 | 4.47 | 680 | *B* | 1.5 | 103.89 to 110.36; 103.89 to 107.69 | 144 of 259; 66 |

**Table 11 | The four Vita loci that replicate in BXD females.** The BXD interval is drawn from strain means, and again with the BXD × BXD F1 hybrids added at the same T-age. Genes are the protein-coding genes of the Vita locus (Supplementary Table 1) that the interval overlaps. Vita1a, strain means: Atp6v1h, Rb1cc1, Rgs20, St18, Tcea1, Oprk1, Pcmtd1, Alkal1 and Npbwr1; with F1s: Tcea1, Rgs20 and Atp6v1h. Vita1b: Rims1, Ogfrl1, B3gat2, Smap1, Sdhaf4, Fam135a, Col9a1, Col19a1, Lmbrd1, Adgrb3 and Ppp1r14bl.

**Three checks that this is more than chance:**

- **From the BXD side.** Four BXD loci reach the genome-wide 5% line at one T-age, and all four lie inside Vita intervals. The Vita intervals cover 39% of the BXD map, so the chance of four in four is 0.024.
- **The sexes fit.** BXD mice with lifespans are all females. All four replicated loci are among the 10 that pass the LOD line in UM-HET3 females, and none is among the 18 that do not (Fisher's exact test, *P* = 0.010).
- **The near misses are the same loci.** Next in line are Vita9c on chow (2.7% of windows; its interval overlaps Vita9b's, but the BXD peak at 106.9 Mb lies in Vita9b's alone), Vita1a on high fat (5.0%) and Vita2c on chow (5.8%).

**What "replicated" means here, and what it does not:**

- **By position, not by allele.** BXD maps set *D* against *B*. UM-HET3 sets *B* against *C* in mothers and *D* against *H* in fathers. The two families never test the same contrast, so the sign of an effect cannot be compared. At Vita1a the families differ in sign, as the earlier note on founder effects explains.
- **Rob's two candidates are both inside.** Atp6v1h lies in the BXD interval at Vita1a under either drawing, and Sdhaf4 is one of 11 genes in the BXD interval at Vita1b.
- **Rb1cc1 is the gene to watch at Vita1a.** It is inside the BXD interval from strain means and outside the one with F1s. That narrowing rests on one cross (BXD73b × BXD77).
- **Chr 1 on high fat may be two loci.** The BXD signal runs from 22 to 39 Mb, with peaks at 23.5 and near 37 Mb. Only the first lies in Vita1b.

**What it adds to the bins:**

- **Today, gene lists.** In the nine nominated pairs that hold a replicated locus, the median number of gene pairs falls from 5,900 to 1,900. Vita1b with Vita9b falls from 11,100 to 1,600.
- **With 25,000 mice, confirmation more than resolution.** The UM-HET3 intervals are then expected to be as tight as the BXD intervals or tighter at all four loci (4 genes against 9, 11 against 11, 61 against 123, 67 against 144).
- **In the rule,** a replicated locus is kept ahead of others on its chromosome. That changes one choice: Vita9b in place of Vita9c.

### Factor 2: the ITP drug subgroups

**What the published mice can and cannot show.** They are 2,954 controls and 3,290 mice given one of 21 drugs that had no effect of their own. The 22 genotyped mice on an effective drug were removed before mapping. So no mouse here had rapamycin, and Rob's result at Vita1a and Vita1b cannot be checked in these data. I have not seen it. The script `UMHET3/treatment_subgroups.R` asks his two questions of the subgroups that exist. Each locus is taken in each sex at the T-age of its largest LOD.

- **The loci hold up across the subgroups.** For 34 of the 35 cases in which a locus passes the LOD line in a sex, the four genotype effects point the same way in controls and in treated mice (median correlation 0.87 in females and 0.90 in males). Only 10 of the 35 reach *P* < 0.05 in both halves, because each half has half the signal. With 25,000 mice each half will be twice today's whole.
- **One locus hints at a change with treatment: Vita1b, in both sexes.** Its locus-by-treatment test has the smallest *P* of the 28 loci in females (0.0064) and in males (0.021). Neither passes alone (0.18 and 0.59 after correction). Together they give *P* = 0.0013, and 0.038 after correction over the 28 loci. The effect is in the treated mice only, which is the shape Rob describes.

| Locus | Sex | LOD in controls | LOD in treated mice | Locus by treatment (*P*) | Paternal *D* at UM, controls (share) | Paternal *D* at UM, treated (share) |
|---|---|---|---|---|---|---|
| Vita1a | Females | 0.60 | 1.29 | 0.24 | 0.19 | 0.51 |
| Vita1a | Males | 0.63 | 4.10 | 0.47 | 0.19 | 0.51 |
| Vita1b | Females | 1.00 | 4.04 | 0.0064 | 0.27 | 0.46 |
| Vita1b | Males | 0.27 | 3.72 | 0.021 | 0.27 | 0.46 |

**Table 12 | Vita1a and Vita1b in controls and in mice on drugs with no effect of their own.** The last two columns give the share of mice at the Michigan site (both sexes together) called as carrying the paternal *D* allele at the locus's marker. The expected share is 0.50. A marker on Chr 2 (Vita2c) gives 0.49 to 0.52 in every site and subgroup.

**The caution that matters most.** The paternal calls on proximal Chr 1 are faulty in one of the two genotyping sets (note of 26 October 2026). Table 12 shows that at Michigan the fault goes with treatment: controls are called paternal *D* in 19% and 27% of mice, and treated mice in 51% and 46%. At the Texas site both subgroups are low (28% to 37%), and at the Jackson Laboratory both are near 50%. Over all sites the shares are 32% to 33% in controls and 44% to 47% in treated mice.

- **This fault alone can make a locus-by-treatment interaction.** Wrong calls in the controls erase the locus's effect there and leave it in the treated mice.
- **Vita1a and Vita1b are the two Vita loci in the faulty region.** So the hint at Vita1b cannot be trusted until it is rerun on corrected calls.
- **The rapamycin result needs the same check.** A drug interaction at exactly these two loci is what this fault would produce if the rapamycin mice and their controls were typed with different sets. Two numbers settle it: the set each group was typed with, and the share of paternal *D* in each.

**Why the clue would matter if it holds.**

- **Atp6v1h.** The V-ATPase is needed for amino acids to switch on mTORC1 at the lysosome (Zoncu et al. 2011, *Science* 334:678), and rapamycin blocks mTORC1. Atp6v1h encodes the H subunit of that pump. A locus whose effect depends on rapamycin is what a gene on this path would give.
- **The same clue fits Rb1cc1.** Rb1cc1 (FIP200) is part of the ULK1 complex that mTORC1 holds back to stop autophagy, and it lies 1.1 Mb from Atp6v1h inside Vita1a. Rapamycin does not separate the two genes. The BXD interval with F1s does, and it favors Atp6v1h.
- **Sdhaf4** helps assemble complex II of mitochondria (Van Vranken et al. 2014, *Cell Metabolism* 20:241). I know of no direct tie to rapamycin as close as that of the V-ATPase, so here the BXD interval is the stronger evidence: it leaves Sdhaf4 as one of 11 genes.

**In the rule,** a locus that a drug changes is taken first in its bin. Vita1a and Vita1b were already anchors by gene count, so this changes no bin today. It will matter when a drug marks a locus with many genes.

**Going forward: locus-by-drug tests with 25,000 mice.** They are cheap in tests (28 loci for one drug in one sex) but need mice on the drug:

| Mice of one sex on the drug (number) | Females, all ages (days) | Males, all ages (days) | Females alive at T740 (days) | Males alive at T740 (days) |
|---|---|---|---|---|
| 250 | 87 | 113 | 61 | 62 |
| 500 | 62 | 81 | 44 | 45 |
| 1,000 | 45 | 58 | 32 | 33 |
| 2,000 | 33 | 43 | 24 | 25 |

**Table 13 | The smallest change in one allele's effect between mice on a drug and the other mice of that sex, found with 80% power.** One allele contrast is named (1 d.f.), and the threshold is corrected over 28 loci. The 3 d.f. test needs a change about 13% larger. For scale, the four genotype means at a typical Vita locus span about 20 days in females and 42 days in males.

- **A drug must do more than erase a typical locus effect** to be found with fewer than about 1,000 mice of one sex on it.
- **Pairs within a drug group will have little power.** A drug is better used to choose anchors, with the pairs then tested in all mice.

## 11. Limits

- **Genotypes** are taken as known, a quarter each, at unlinked loci. Uncertain genotypes and linked loci lower the power a little. Pairs with VitaXa (3 d.f.) are not covered.
- **The spread of lifespan** is taken as unchanged in 25,000 mice. More cohorts and treatments could change it.
- **Lifespan is not normally distributed.** With thousands of mice the *F* test still holds: the permutations of 30 November gave counts within 4% of theory.
- **The power is for one named pair.** With several real interactions, the chance of finding at least one is higher.
- **The scale for main effects** (20 and 42 days) comes from fitted genotype means at loci chosen for their effects, so it is too high.
- **The scan's behavior with no interaction is not fully understood.** Pairs of control markers reach LOD 3.8 more often than their own permutations do (section 6).
- **The projection of section 9** takes today's effects as the true ones. Loci were chosen for high LODs, so their effects are overestimated, and the cautious end allows for noise but not fully for that choice. It also takes the sexes, sites, treatments and survival of the 25,000 mice to be those of the paper.
- **The BXD replication of section 10** uses the genome as its own null, and its 2.5% line was set after both families' maps had been seen. A null from permutations of strains within each Vita interval has not been run. It is BXD compute and would go to ATHENA.
- **The drug subgroups of section 10** inherit the genotype fault on proximal Chr 1, which differs between controls and treated mice.
- **Tukey's 1 d.f. test** is not covered. Its power depends on the two main effects as well as the interaction.

## Files

- `UMHET3/epistasis_power.R`: the power calculation and the figures. Run from the repository root with no arguments.
- `output/UMHET3_power/power_tables.txt`: every number of sections 1 to 5, 7 and Table 7 (Tables A to J).
- `UMHET3/pooled_interactions.R` and `output/UMHET3_pooled/`: the scan with the sexes pooled, its report and its permutations.
- `UMHET3/anchor_pairs.R` and `output/UMHET3_pooled/anchor_Vita1a.txt`: Vita1a against the other Vita loci.
- `UMHET3/nominate_bins.R` and `output/UMHET3_bins/`: the projection, the bins, their pairs and their power (`bins_report.txt`; one row per locus and sex in `vita_main_effects.txt`).
- `UMHET3/bxd_support.R`, `data/bxd_maps/` and `output/UMHET3_bins/bxd_support_report.txt`: the Vita loci in BXD females.
- `UMHET3/treatment_subgroups.R` and `output/UMHET3_bins/treatment_subgroups_report.txt`: the Vita loci in controls and in treated mice, and the power of a locus-by-drug test.
- `output/UMHET3_power/Fig1` to `Fig5` (.svg, with .png previews) and `power_run_info.txt`.
