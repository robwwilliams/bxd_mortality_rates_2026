# bxd_mortality_rates_2026
An analysis of variation in mortality rate doubling time in BXD females by diet and genotype. Data from Roy et al. 2021 and new 2026 data for ~2000 mice.  
See GeneNetwork.org trait 10002:  https://genenetwork.org/show_trait?trait_id=10002&dataset=BXD-LongevityPublish

**Key findings, with F1 hybrids, ready for the Results:** [notes/BXD_mapping_status_2026-11-23.md](notes/BXD_mapping_status_2026-11-23.md#key-findings-for-the-results-start-here) (24 November 2026).

### First result

Pooled over strains, BXD family females on a high-fat diet die at 1.4 times the rate of chow-fed females at every age, and the mortality rate doubling time (MRDT) does not change: 153 d on chow, 149 d on high fat (p = 0.55 for equal slopes). See [notes/MRDT_diet_initial.md](notes/MRDT_diet_initial.md).

Within strains (exploratory), high fat raises mortality 1.8-fold, strains differ in how much (P = 0.0002), and the MRDT is 113 d rather than the pooled 151 d. Given an MRDT for each diet, high fat also shortens it within strains, from 117 to 91 d (ratio 0.78, 95% CI 0.69–0.88), which the pooled fit hides. See Part 1 of the [report](notes/Report_BXD_Mortality_Parts1-5_28Oct2026_v2.2.md), Fig. 5 and Fig. 15d.

Beni Mozhui's independent analysis ([squirrelb.github.io/BXD-Diet-Gompertz](https://squirrelb.github.io/BXD-Diet-Gompertz/), 20 November 2026) agrees that high fat steepens the rise of mortality within strains (MRDT 119.5 against 104 d). Her model gives a smaller change than ours (ratio 0.87 against 0.78) and measures the level at birth, where the diets barely differ. At 600 d her fit puts high-fat mortality at 1.76-fold that of chow. See [notes/Mozhui_comparison_results.md](notes/Mozhui_comparison_results.md).

### Planned secondary analyses

Two tests of whether genotype changes MRDT were fixed in an analysis plan before any fit was made ([notes/PREREGISTRATION_secondary.md](notes/PREREGISTRATION_secondary.md), 24 October 2026). Claude wrote the plan; its opening and Amendments say what was and was not agreed:
- **H1:** strains that are D across all of proximal Chr 1 (Vita1a and Vita1b) against strains that are B across all of it.
- **H2:** BXD × BXD F1 hybrids against their inbred parents.

Results ([notes/MRDT_secondary_results.md](notes/MRDT_secondary_results.md)):
- **H1:** the haplotype changes the level of mortality, not its doubling time. On high fat, B strains die at twice the rate of D strains at 600 d, but MRDT is 141 d against 154 d (P = 0.57).
- **H2:** the planned direction, a longer F1 MRDT, is not supported (one-tailed P = 0.98). That direction was Claude's reading, not Rob's prediction. The estimate goes the other way: 107 d in F1s against 165 d in their parents, and the difference comes from the short-by-short crosses. Rob's prediction, lower F1 mortality at every age, holds for those crosses up to about 1,000 d.

### Genetic mapping of lifespan (exploratory)

Actuarial maps of lifespan in BXD females on chow and high fat, with R/qtl2 and kinship: strain means, individual mice, and strains with BXD × BXD F1s. Where each part stands, why each model was chosen, and the results so far: [notes/BXD_mapping_status_2026-11-23.md](notes/BXD_mapping_status_2026-11-23.md).
- **Near final:** the strain-mean maps, with thresholds from 1,000 permutations of strains. Four loci pass at a single T-age: proximal Chr 1 on both diets (*D* lives longer), Chr 9 at 107 Mb on chow and Chr 2 at 157.5 Mb on high fat (*B*).
- **Preliminary, with the BXD × BXD F1s:** mapped with the strains, the F1s narrow the chow Chr 1 locus (5.0 Mb, T770) from 4.9–10.4 Mb to 4.9–5.5 Mb. On high fat, proximal Chr 1 peaks near 23.5 and 37.6 Mb; a two-locus scan can neither split nor merge them.
- **Running:** genome-wide thresholds for the individual-mouse maps, 200 permutations of strains on ATHENA ([QTL/](QTL/README.md)).
- **The maps are made** in Rob's fork of Danny Arends's code, [robwwilliams/BxDLifeSpan](https://github.com/robwwilliams/BxDLifeSpan).

### UM-HET3 Vita1a and Vita1b (exploratory)

Part 3 of the report ([notes/Report_BXD_Mortality_Parts1-5_28Oct2026_v2.2.md](notes/Report_BXD_Mortality_Parts1-5_28Oct2026_v2.2.md), also as PDF and Word) asks the same level-or-slope question of the Vita1a and Vita1b loci of Arends et al. 2026:
- **The paternal genotype calls on proximal Chr 1 are biased toward H at UM and UT, not at JL.** This is the source of the 2:1 excess of paternal H over D in Supplementary Table 2, and of the near-absence of BD calls at Vita1b at those sites.
  - The bias follows the genotyping set, not the site. One of the two MonsterPlex marker sets loses heterozygous calls at a few SNPs. It typed half of the UM mice and all of the UT mice; JL is all in the other set.
  - See [notes/Message_Chr1_genotype_error_2026-10-26.md](notes/Message_Chr1_genotype_error_2026-10-26.md).
- **Paternal D at Vita1a raises mortality about 1.2-fold** within sites and cohorts. Its apparent effect on MRDT does not survive a check by site and cohort.
- **In BXD chow females, proximal Chr 1 D lowers mortality** relative to B (0.79-fold at 600 d). In UM-HET3 females, paternal D raises it relative to H.

### Terminal weight loss and the per diem cost of late life (exploratory)

Rob's per diem model: a mouse is free until 500 days, then costs 1 unit per day alive plus a surcharge for each day of terminal weight loss. The plan ([notes/PLAN_terminal_decline.md](notes/PLAN_terminal_decline.md)) was fixed before any comparison was run. Results are in Part 4 of the report and in [notes/Terminal_decline_results.md](notes/Terminal_decline_results.md), Fig. 12:
- **Longer-lived BXD strains spend longer in decline,** about 11–13 days per 100 days of life. That is close to proportional, not compression.
- **Short × short F1 hybrids live 171 days longer than their parents, with the same length of decline.**
- **High fat shortens both life (76 days) and the decline (42 days).**
- **Two corrections to the F1 data** (Rob, 27 October 2026) are in [data/corrected/](data/corrected/README.md): six F1s recorded as BXD73 crosses are BXD73b crosses, and F1s euthanized at end of life count as natural deaths.

### Definitions of terminal decline, and nicotinamide (exploratory)

Part 5 of the report covers this section. Both plans were approved by Rob on 27 October 2026, before they were run. The reading behind them is in [notes/reading_notes_frailty.md](notes/reading_notes_frailty.md).

**How much the Part 4 conclusions depend on the definition of terminal decline.** Plan: [notes/PLAN_morbidity_definitions.md](notes/PLAN_morbidity_definitions.md). Results: [notes/Onset_definitions_results.md](notes/Onset_definitions_results.md), Fig. 13. 568 definitions were tested.
- **Graded percent below peak predicts death best.**
- **Robust:**
  - on high fat, longer-lived strains spend longer in decline;
  - short × short F1s add life without adding days of decline;
  - long × long F1s do not differ from their parents.
- **Sensitive:**
  - the chow slope, which is a slope of mild weight loss;
  - high fat's shorter decline, which is shorter in days but steeper and riskier.

**Nicotinamide (NAM), rectangularization and the decline.** Plan: [notes/PLAN_NAM_rectangularization.md](notes/PLAN_NAM_rectangularization.md). Results: [notes/NAM_rectangularization_results.md](notes/NAM_rectangularization_results.md), Fig. 14.
- Within 9 BXD strains at TSRB, 1% NAM on high fat changed none of the following detectably: lifespan, the Gompertz level and MRDT, the spread of ages at death, or the days in decline.
- NAM mice were born about three years after their controls, and later births died younger, so a moderate NAM effect is neither shown nor excluded.

**Rectangularization side by side with de Cabo's studies** (exploratory). Results: [notes/Rectangularization_results.md](notes/Rectangularization_results.md), Fig. 15. Survival curves of Mitchell et al. 2018 (nicotinamide) and Martin-Montalvo et al. 2013 (metformin) were read from the published figures into [data/digitized/](data/digitized/).
- Hybrid vigor lengthens life and concentrates deaths relative to lifespan.
- Nicotinamide, in either laboratory, changes nothing.
- Metformin at 0.1% shifts the curve later; at 1% it concentrates deaths while shortening life, by steepening the rise of mortality.
- Within strains, high fat shortens the MRDT (117 to 91 days), which pooled fits (Part 1) do not show.

**Tumors and terminal weight.** Results: [notes/Masses_and_terminal_weight.md](notes/Masses_and_terminal_weight.md). A large tumor or abdominal fluid can hold a dying mouse at its peak weight, but mice with a recorded mass lost as much weight as the rest.

**Odd body weighings** are listed for Suheeta's review in [qc/BodyWeight_QC.md](qc/BodyWeight_QC.md), now including the NAM workbook.

**Danny Arends's mapping files** (4 November 2026) are checked against ours and Beni Mozhui's in [qc/Mapping_files_QC.md](qc/Mapping_files_QC.md). Chow and high-fat ages are the same in all three; Danny's file has one of the four NAM corrections in Beni's, and his body-weight file has a slipped row in 6 NAM mice.

**GN4AI-beta test drive** (exploratory, 21 November 2026): Danny's strain-means maps repeated through GeneNetwork's new interface for AI agents, with strain means from Beni's corrected file. See [notes/GN4AI_test_drive_2026-11-21.md](notes/GN4AI_test_drive_2026-11-21.md).
- **High fat:** GeneNetwork finds Danny's two peaks, Chr 1 at 23.5 Mb and Chr 2 at 157.5 Mb, both significant.
- **Chow:** neither finds a significant peak. Their maps differ because Danny weights strain means by the number of mice, which Rob advises against: equal weights with at least 3 mice per strain, or better, individual mice with full kinship.

### Installation

To obtain the code, run the following command in your terminal:

```
git clone https://github.com/robwwilliams/bxd_mortality_rates_2026.git
```

To install the R package dependencies (readxl, survival, svglite), go into the bxd_mortality_rates_2026 directory and run:

```
Rscript installer.R
```

SVG figures are converted to PNG previews with the Python package CairoSVG (`pip install cairosvg`).

### Running the analysis

All scripts run from the repository root:

```
Rscript Gompertz/test_gompertz.R          # checks the fitting code on simulated data (about 10 s)
Rscript Gompertz/MRDT_Diet.R              # fits, tests and bootstrap; writes tables to output/ (about 30 s)
Rscript Gompertz/Diet_by_strain.R         # exploratory: the diet effect within and across strains (about 5 s)
Rscript Gompertz/Figures_MRDT_Diet.R      # writes SVG figures to output/
python3 tools/svg2png.py output/*.svg     # PNG previews
Rscript Genotypes/Chr1_haplotypes.R data/genotypes/BXD_genotypes_Chr1_0to35Mb.txt output/Chr1_haplotypes.txt
Rscript Gompertz/MRDT_Secondary.R         # the pre-registered secondary tests (about 10 s)
Rscript Gompertz/Figures_MRDT_Secondary.R # Figs 6 and 7
Rscript Models/effective_factors.R         # exploratory model of F1 heterosis (about 40 s)
Rscript Models/fig_effective_factors.R
Rscript BodyWeight/F1_weights_corrected.R # the F1 weight table with our corrections, in data/corrected/
Rscript BodyWeight/terminal_decline.R      # terminal weight loss and per diem cost (about 10 s)
Rscript BodyWeight/Figures_terminal_decline.R   # Fig. 12
Rscript BodyWeight/weights_QC.R           # odd weighings, listed in qc/ for review
Rscript BodyWeight/onset_definitions.R     # 568 definitions of terminal decline against the Part 4 conclusions (about 25 s)
Rscript BodyWeight/Figures_onset_definitions.R  # Fig. 13
Rscript Gompertz/NAM_rectangularization.R  # nicotinamide against high fat within strains (about 5 s)
Rscript Gompertz/NAM_rectangularization.R mozhui   # exploratory: the same with four corrected NAM ages at death
Rscript Gompertz/Figures_NAM.R             # Fig. 14
.venv/bin/python tools/digitize_km.py      # reads de Cabo's published survival curves into data/digitized/
Rscript Gompertz/Rectangularization.R      # rectangularization side by side (about 10 s)
Rscript Gompertz/Figures_Rectangularization.R   # Fig. 15
Rscript BodyWeight/masses_notes.R          # tumors, swelling and terminal weight, from the free-text notes
Rscript Gompertz/Mozhui_comparison.R       # exploratory: Beni Mozhui's strain-adjusted fits beside ours (about 6 s)
Rscript Gompertz/Reciprocal_F1.R           # exploratory: B6D2F1 against D2B6F1, by diet
Rscript qc/mapping_files_QC.R             # exploratory: Danny Arends's mapping files against ours and Beni's
Rscript GN4AI/strain_means.R               # exploratory: strain means for the GN4AI test drive, as baskets
GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/test_drive.sh   # maps them in GeneNetwork (needs a GN4AI token; about 15 min)
Rscript GN4AI/compare_Danny.R             # the scans beside Danny's strain-means maps
Rscript GN4AI/actuarial_means.R           # exploratory: strain means at every T-age, 20 to 800 days
GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/actuarial_scan.sh   # 108 R/qtl2 scans in GeneNetwork (about 6 min)
Rscript GN4AI/actuarial_compare.R         # the actuarial scans beside Danny's, and the heat maps
```

The UM-HET3 analyses read Arends et al. Supplementary Table 7 (the R/qtl cross file), kept in `data/local/`:

```
X="data/local/Arends_Supplementary_Tables_10Apr2026/S_Table_7_R:qtl_v1_cross-object_for_mapping_18Aug2025.csvr"
Rscript UMHET3/clean_table2.R data/original/Arends_2026_Supplementary_Table_2.zip data/umhet3/Table2
Rscript UMHET3/chr1_marker_check.R "$X"    # genotype calls on proximal Chr 1, by site
D="data/local/Arends_Supplementary_Tables_10Apr2026"
Rscript UMHET3/vcf_set_check.R "$D/S_Table_5_VCF_coded_genotypes_metadata_18Aug2025.xlsx" "$D/S_Table_4_Primers_MonsterPlex_Mouse_20Aug2025.xlsx" "$X"   # raw calls, by genotyping set
Rscript UMHET3/vita_sex_stratified.R data/umhet3/Table2/Vita1a_deathsIn15Dwindows_female.txt data/umhet3/Table2/Vita1a_deathsIn15Dwindows_male.txt paternalD
Rscript UMHET3/vita1_site_check.R "$X"     # individual mice, by sex, site and cohort
Rscript UMHET3/Figures_Part3.R             # Figs 9-11
.venv/bin/python tools/build_report.py notes/Report_BXD_Mortality_Parts1-5_28Oct2026_v2.2.md reports   # PDF, Word, figures and ZIP
```

### Structure

- [Gompertz/](./Gompertz/) contains the Gompertz code. `gompertz.R` holds the functions: maximum-likelihood fits with left truncation at the age of set up, likelihood-ratio tests between groups, the bootstrap, and the classic binned regression of de Magalhães et al. `MRDT_Diet.R` compares chow and high-fat females, and `Figures_MRDT_Diet.R` draws the figures. `MRDT_Secondary.R` runs the pre-registered secondary tests, and `Figures_MRDT_Secondary.R` draws their figures. `NAM_rectangularization.R` compares high fat with and without nicotinamide (Fig. 14). `Rectangularization.R` sets the BXD comparisons beside de Cabo's studies (Fig. 15). `Mozhui_comparison.R` refits Beni Mozhui's strain-adjusted model beside ours. `Reciprocal_F1.R` compares the survival of B6D2F1 and D2B6F1 (exploratory).
- [output/](./output/) contains the result tables (tab-separated `.txt`) and figures (`.svg` with editable text in Arial, and `.png` previews).
- [notes/](./notes/) contains write-ups: `Report_BXD_Mortality_Parts1-5_28Oct2026_v2.2` (Markdown, PDF and Word) for beginners, covering all five parts, with version 2 (28 October) and version 1 (Parts 1–4, 27 October) kept for the record; `MRDT_diet_initial.md` for the first analysis, `PREREGISTRATION_secondary.md` for the registered secondary tests, `MRDT_secondary_results.md` for their results, `Mozhui_comparison_results.md` for Beni Mozhui's diet analysis beside ours, `BXD_mapping_status_2026-11-23.md` for where the lifespan mapping stands, `GN4AI_test_drive_2026-11-21.md` for the GN4AI-beta test drive, `Reciprocal_F1_results.md` for B6D2F1 against D2B6F1, `Cauchy_review_2026-11-21.md` for the Cauchy correction of Arends et al. 2026, `Vita1a_founder_variants_2026-11-24.md` for the founder sequence behind Vita1a's opposite signs in BXD and UM-HET3, `PLAN_BXD_UMHET3_concordance.md` (draft) for testing BXD loci in UM-HET3 females, the `Message_*` drafts to colleagues, `HANDOFF_2026-10-24.md` on where the work stands and what comes next, `reading_notes.md` on the three papers below, and `reading_notes_frailty.md` on mouse frailty, terminal weight loss and rectangularization.
- [Genotypes/](./Genotypes/) contains `Chr1_haplotypes.R`, which classifies strains as B, D or recombinant across proximal Chr 1.
- [BodyWeight/](./BodyWeight/) contains the analysis of terminal weight loss and Rob's per diem model of the cost of late life (Fig. 12). It also holds the comparison of definitions of terminal decline (`morbidity_functions.R`, `onset_definitions.R`; Fig. 13), the weight QC (`weights_QC.R`) and the look at tumors and terminal weight (`masses_notes.R`).
- [Models/](./Models/) contains an exploratory model of Sewall Wright's question for the F1 experiment: do 10 or 200 recessive loci predict different lifespan gains for short-by-short and long-by-long F1s?
- [UMHET3/](./UMHET3/) contains the exploratory UM-HET3 analyses of Part 3:
  - the clean copy of Supplementary Table 2;
  - the check of genotype calls on proximal Chr 1;
  - fits of mortality level and MRDT by Vita1a and Vita1b genotype, by sex, and by site and cohort;
  - Figs 9–11;
  - the pairwise interaction tests of Arends et al. 2026 on their own degrees of freedom, with Tukey's 1 d.f. test, control markers and permutations (`tukey_inputs.R`, `tukey_interactions.R`; inputs in `UMHET3/inputs/`).
  - power to detect an interaction between two loci, against the number of mice and the size of the interaction (`epistasis_power.R`; report in `notes/Report_UMHET3_Epistasis_Power_02Dec2026_v4`).
  - the same interaction test with the sexes pooled, with control markers and permutations (`pooled_interactions.R`); one anchor locus against the other Vita loci (`anchor_pairs.R`); and bins of Vita loci for a focused pair scan, nominated from main effects as expected with 25,000 mice (`nominate_bins.R`, which reads Supplementary Tables 1, 9 and 13 from `data/local/`). All exploratory.
  - two more factors for those bins: which Vita loci also show in BXD females, with the BXD 1.5-LOD interval of each (`bxd_support.R`), and each Vita locus in controls and in drug-treated mice, with the power of a locus-by-drug test (`treatment_subgroups.R`). Exploratory.
- [data/bxd_maps/](./data/bxd_maps/) holds copies of four BXD lifespan maps (strain means, chow and high fat, without and with the F1s) made in the fork robwwilliams/BxDLifeSpan, for `UMHET3/bxd_support.R`.
- [data/corrected/](./data/corrected/) holds our corrections to tables in `data/original/` (which stay as received), with the recorded values kept alongside.
- [data/umhet3/](./data/umhet3/) holds the clean copy of Arends et al. Supplementary Table 2, with a README on its columns and on the genotype problem.
- [tools/](./tools/) holds `svg2png.py`, `build_report.py` (Markdown note to HTML, Word, PDF and ZIP), `html2pdf.swift` and `pdftext.swift` (PDFs with macOS's own WebKit and PDFKit), and `digitize_km.py` (survival curves read from published figures).
- [data/digitized/](./data/digitized/) holds those readings, with images that lay each reading over its figure.
- [data/genotypes/](./data/genotypes/) holds the proximal Chr 1 slice of the sequence-based BXD genotypes, with its provenance.
- [data/original/](./data/original/) holds data exactly as received:
  - the GeneNetwork export of BDL_10002 (natural lifespan, 22 October 2026);
  - Suheeta Roy's curated file of females used for actuarial mapping;
  - Supplementary Table 2 of Arends et al. 2026, as published.
- [GN4AI/](./GN4AI/) contains the test drive of GN4AI-beta, GeneNetwork's interface for AI agents; its outputs are in `output/GN4AI/`.
- [qc/](./qc/) contains quality checks of the GeneNetwork export, of the body weights and of Danny Arends's mapping files, the annotated workbooks for curation, and the scripts that produce them.
- [papers/](./papers/) contains the papers that frame this analysis, with citations, licenses and links to their data and code.

### Related repositories

- [genenetwork/bxd_gxelongevity_2020](https://github.com/genenetwork/bxd_gxelongevity_2020): data and R code for Roy et al. 2021.
- [DannyArends/UM-HET3](https://github.com/DannyArends/UM-HET3): code for Arends et al. 2026.
