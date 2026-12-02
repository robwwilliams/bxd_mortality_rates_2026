# Power to detect two-locus epistasis in UM-HET3 mice

2 December 2026. A planning calculation: no interaction is fitted, and the data supply only the numbers of mice and the spread of lifespan. Section 6 is exploratory. Prepared by Fable 5.2 (Claude, Anthropic) at the request of Robert W Williams.

## Question

Rob asked for "power versus sample size versus interaction effect size for two-locus epistasis among the four genotypes", with 25,000 genotyped UM-HET3 mice in view. He also asked what an analysis "WITHOUT stratifying by sex might detect. We should have better power but at the cost of ignoring sex."

## Summary

- **With 25,000 mice,** a scan of all 1,471 pairs of Vita and Soma loci finds an interaction of 40 days in females and 48 days in males four times in five. That is 0.3% of the variance of lifespan.
- **With the 6,438 mice of Arends et al. (2026),** the same scan finds 78 and 95 days, which is 1.2% of the variance.
- **The rule:** the smallest interaction found falls with the square root of the number of mice. Four times the mice halve it.
- **For scale:** the four genotype means at a typical Vita locus span about 20 days in females and 42 days in males. Even with 25,000 mice, an interaction must be about as large as a main effect to be found.
- **The test:** narrower tests find interactions 10% to 15% smaller when the interaction lies between two haplotypes. They need one up to twice as large when a single genotype combination carries it. The 9 d.f. test is the safe choice for a scan.
- **A list fixed in advance** is worth about 40% more mice: with 41 listed pairs, the 40 days become 34.
- **Pooling the sexes** gains only when the interaction is the same in both: 32 days in place of 39. It loses when one sex carries the interaction (60 to 67 days in place of 41 to 49), and it finds nothing when the sexes are opposite. With 25,000 mice, a test of both sexes that lets them differ is within 4 days of the best analysis in every case.

## 1. The model and the two shapes of interaction

The model is that of Arends et al., for the mice alive at T42:

lifespan = site + cohort + treatment + locus 1 + locus 2 + interaction + error

Each locus has four genotypes, a quarter of the mice each: the mother passes on C or B, and the father H or D. The two loci are on different chromosomes. The cofactors enter the calculation through the spread of lifespan that they leave unexplained (Table 1).

| Group | Mice alive at T42 | s.d. of lifespan after the cofactors (days) |
|---|---|---|
| Females | 3,037 | 172 |
| Males | 3,401 | 223 |
| Sexes pooled, sex as a cofactor | 6,438 | 202 |

**Table 1 | The mice of Arends et al. and the spread of lifespan.** The cofactors are site, cohort and treatment. The calculation assumes the same spread and the same sex ratio (47.2% female) in 25,000 mice.

An interaction can take many shapes among 16 genotype combinations. Two simple ones bracket the range:

- **Haplotype interaction.** The effect of one parent's allele at locus 1 depends on one parent's allele at locus 2. Its size is a difference of differences. Example: paternal D at locus 2 adds 30 days in mice with maternal C at locus 1 and takes away 10 days in mice with maternal B, so the interaction is 40 days. It explains (interaction)² / 16 of the variance.
- **One combination.** One of the 16 two-locus genotypes lives longer or shorter than the two loci predict separately. Its size is that deviation in days. It explains 9 × (deviation)² / 256 of the variance, which is about half as much as a haplotype interaction of the same number of days.

Power depends on one number, the signal: the number of mice times the share of the variance that the test can see. The power figures below come from the noncentral *F* distribution.

## 2. The tests and their thresholds

A threshold is the LOD at which *P* = 0.05 / tests, on the test's own degrees of freedom (Table 2).

| Test | d.f. | Tests | LOD needed | Signal for 80% power |
|---|---|---|---|---|
| Any interaction (the published test) | 9 | 1,471 | 7.90 | 38.7 |
| Haplotype by haplotype | 4 | 1,471 | 5.61 | 31.9 |
| Four single contrasts | 1 | 5,884 | 4.30 | 28.0 |
| Any interaction, 41 listed pairs | 9 | 41 | 5.94 | 28.2 |
| Both sexes, sex-aware | 18 | 1,471 | 11.35 | 47.1 |

**Table 2 | Thresholds for one scan of 1,471 pairs.** The haplotype test asks whether the maternal or paternal allele at one locus changes the effect of the maternal or paternal allele at the other. The four single contrasts are the same four questions asked one at a time. Correcting for both sexes (2,942 tests) raises the first signal to 40.6, and for all eight scans of the paper (11,768 tests) to 44.4.

## 3. Power against the size of the interaction and the number of mice

![Fig. 1](../output/UMHET3_power/Fig1_Power_by_effect_size.png)

**Fig. 1 | With 25,000 mice, a haplotype interaction of 40 days in females or 48 days in males is found four times in five.** **a**,**b**, Power of the 9 d.f. test for any interaction between two loci against the size of a haplotype interaction, in females (**a**) and males (**b**). Lines indicate power for four numbers of genotyped mice (both sexes together; 47.2% are female), from the noncentral *F* distribution at *P* = 0.05 / 1,471 (Bonferroni for one scan of all pairs of Vita and Soma loci on different chromosomes; LOD ≥ 7.90). The top axis gives the interaction as a share of the variance of lifespan after site, cohort and treatment; the s.d. is in each panel. The dotted line marks 80% power. Mice alive at T42; now *n* = 3,037 females and 3,401 males. A planning calculation: no interaction is fitted.

![Fig. 2](../output/UMHET3_power/Fig2_Power_by_mice.png)

**Fig. 2 | Halving the interaction takes four times the mice.** **a**,**b**, Power of the same test against the number of genotyped mice (log2 scale) in females (**a**) and males (**b**). Lines indicate power for haplotype interactions of 20 to 120 days. Vertical dotted lines mark the 6,438 mice of Arends et al. and 25,000 mice; the horizontal dotted line marks 80% power. Test, threshold and mice as in Fig. 1.

![Fig. 3](../output/UMHET3_power/Fig3_Power_surface.png)

**Fig. 3 | Power over the number of mice and the size of the interaction.** **a**,**b**, Power of the 9 d.f. test in females (**a**) and males (**b**). Shading deepens in steps of 10% power; lines indicate 20%, 50%, 80% (heavy) and 95% power. Vertical dotted lines mark 6,438 and 25,000 mice. Test, threshold and mice as in Fig. 1.

## 4. The choice of test

| Shape | Test | 6,438 mice | 12,500 | 25,000 | 50,000 |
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

| The interaction is | Sexes pooled | Each sex on its own | Sex-aware |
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

These statements use the per-sex tests of 30 November (`output/UMHET3_tukey/`); no new model was fitted.

- **Interactions of 78 days in females or 95 days in males** would have been found four times in five in the published data, and no pair passes. Interactions that large among these pairs are unlikely. Smaller ones are untested.
- **Adding the two sexes' tests** (the sex-aware test) changes nothing: no pair of Vita or Soma loci passes at any of the four T-ages. The nearest is Vita17a with Soma13b at T905 (LOD 6.15 in females and 3.98 in males; *P* = 0.35 after correction for 1,471 pairs).
- **One pair of control markers passes** at T42 (Chr 3 at 27.9 Mb with Chr 5 at 24.4 Mb; LOD 6.87 and 4.50; *P* = 0.04 after correction for 1,169 pairs, but not for the eight families examined). So this test, like the per-sex tests, does not set Vita and Soma loci apart from unlinked markers.
- **A pooled scan has not been run.** Supplementary Table 12 has sheets for females and males only, and in the public code (`GxG_Mapping.R`, DannyArends/UM-HET3 at e6c268c) the block labeled "Combined" selects the females.

## 7. What this suggests for the 25,000 mice

- **Fix the list first.** Name the pairs, the survivorship, the test and the threshold before the new mice are analyzed, and record them here. With 41 pairs the 18,562 new mice form an independent test (Table 5).
- **Use the sex-aware test,** unless there is a reason to expect the same interaction in both sexes.
- **Keep the 9 d.f. test for discovery.** Add narrower tests only as named, counted extras.
- **Set thresholds on the test's own d.f. or by permutation,** and run the same scan on control markers.

| LOD of a pair now (one sex) | Its estimated share of variance | Power if the true share is all of that | Half | A quarter |
|---|---|---|---|---|
| 4.0 | 0.3% | 77% | 26% | 6% |
| 5.0 | 0.4% to 0.5% | 97% | 53% | 14% |
| 5.5 | 0.5% | 99% | 66% | 19% |

**Table 5 | If a published pair were real: the power to confirm it in the 18,562 mice still to come.** The pair is one of 41 listed pairs (9 d.f. test, LOD ≥ 5.94). The estimate of the share takes off the 1.95 LOD that chance adds to every 9 d.f. test. Estimates from pairs chosen for their high LODs are too large, so the columns for half and a quarter are the realistic ones.

Later survivorships have fewer mice but less spread, so smaller interactions come within reach (Table 6). The four survivorships share mice and are not four independent chances.

| Survivorship | Mice now, females / males | s.d. after cofactors (days) | Smallest interaction now (days) | With 25,000 mice (days) |
|---|---|---|---|---|
| T42 | 3,037 / 3,401 | 172 / 223 | 78 / 95 | 40 / 48 |
| T365 | 3,011 / 3,238 | 162 / 197 | 74 / 86 | 37 / 44 |
| T740 | 2,487 / 2,190 | 120 / 122 | 60 / 65 | 30 / 33 |
| T905 | 1,471 / 1,269 | 84 / 87 | 55 / 61 | 28 / 31 |

**Table 6 | The smallest haplotype interaction found with 80% power at each survivorship.** The 9 d.f. test, one sex at a time, 1,471 pairs, at the present survival to each T-age.

## 8. Limits

- **Genotypes** are taken as known, a quarter each, at unlinked loci. Uncertain genotypes and linked loci lower the power a little. Pairs with VitaXa (3 d.f.) are not covered.
- **The spread of lifespan** is taken as unchanged in 25,000 mice. More cohorts and treatments could change it.
- **Lifespan is not normally distributed.** With thousands of mice the *F* test still holds: the permutations of 30 November gave counts within 4% of theory.
- **The power is for one named pair.** With several real interactions, the chance of finding at least one is higher.
- **The scale for main effects** (20 and 42 days) comes from fitted genotype means at loci chosen for their effects, so it is too high.
- **Tukey's 1 d.f. test** is not covered. Its power depends on the two main effects as well as the interaction.

## Files

- `UMHET3/epistasis_power.R`: the calculation and the figures. Run from the repository root with no arguments.
- `output/UMHET3_power/power_tables.txt`: every number above (Tables A to I).
- `output/UMHET3_power/Fig1` to `Fig5` (.svg, with .png previews) and `power_run_info.txt`.
