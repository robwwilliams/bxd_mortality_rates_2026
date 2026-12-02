#!/bin/bash
#
# 1_fetch.sh
#
# copyright (c) 2026 - Rob Williams
#
# Step 1 of 4 of an exploratory look at a Chr 8 locus for APOE protein in the hippocampus of BXD females
# (notes/Report_GN4AI_APOE_Chr8_01Dec2026_v1.md). Fetches everything the later steps read:
#   - GeneNetwork data through GN4AI (https://vesuvio.pu.ac.ke/gn4): the APOE peptide and its mice, every APOE, Acaa2
#     and Gfap peptide of the hippocampal proteome, hippocampal mRNA of the candidate genes, the Arhgap10 assays in Rob's
#     table of 1 December 2026, and every Hippocampus Consortium M430v2 probe set on Chr 8 at 74-81 Mb;
#   - RefSeq gene models and one stretch of sequence (mm10) from UCSC, and ARHGAP10 (mouse, human) from UniProt;
#   - DBA/2J and C57BL/6J variants on Chr 8 from the Arends founder file (data/local, not committed).
# Raw replies go to data/local/GN4AI/apoe_chr8/ (not committed). Every GN4AI call is logged with its status, time and
# request id in output/GN4AI/apoe_chr8/calls.txt.
#
# The token is never written here: put it in a file outside the repository and pass its path.
# Run from the repository root:  GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/apoe_chr8/1_fetch.sh
#

set -u

# ---- Settings ----
API=https://vesuvio.pu.ac.ke/gn4
RAW=data/local/GN4AI/apoe_chr8                               # raw replies (not committed)
OUT=output/GN4AI/apoe_chr8                                   # call log
PROTEOME=JAX-BXD-Hip-Pro-0219                                # GN873, Gomez-Pascual et al. 2026
PEPTIDE=8721_LQAEIFQAR_2                                     # the APOE peptide that maps to Chr 8
PROTEOME_2023=JAX-BXD-Hip-Pro-0723                           # July 2023 version, whole-protein values
APOE_2023=P08226                                             # UniProt id of mouse APOE
CANDIDATES="Nr3c2 Arhgap10 Prmt9 Tmem184c Ednra Apoe"        # Rob's five genes, and Apoe itself
AGE_GENES="Acaa2 Gfap"                                       # Li et al. 2026's Acaa2, and Gfap as a positive control
HIPPOCAMPUS_MRNA='["HC_M2_0606_P","UTHSC_BXD_AgeHipp0515","NIAAA_BXD_Hip_CTL_RNAseq1020"]'
ARHGAP10_ASSAYS="UTHSC_BXDAgedEx_1116:10579781 UTHSC_BXDAgedEx_1116:10579790 UMUTAffyExon_0209_RMA:5609573 UT_ILM_BXD_hipp_5T_1112:ILM780324"
WINDOW_DATASET=HC_M2_0606_P                                  # every probe set of this dataset on Chr 8 at 74-81 Mb
WINDOW_FROM_MB=74; WINDOW_TO_MB=81
FOUNDER_ZIP=data/local/Arends_Supplementary_Table_17_Founder_sequence_variants_18Aug2025.zip
FOUNDER_CHR8='S_Table_1_founder_sequence_variarnts_18Aug2025./Founders.snps.8.vcf.gz'
UCSC_GENES='https://api.genome.ucsc.edu/getData/track?genome=mm10;track=ncbiRefSeqCurated;chrom=chr8;start=60000000;end=80000000'
UCSC_S668N='https://api.genome.ucsc.edu/getData/sequence?genome=mm10;chrom=chr8;start=77277150;end=77277200'

TOKEN=$(tr -d '\n' < "$GN4AI_TOKEN_FILE")
mkdir -p $RAW/genes $RAW/values $OUT
echo -e "when\tpath\thttp\tseconds\tbytes\trequest_id" > $OUT/calls.txt

# gn_get PATH OUTFILE: one GET to GN4AI with the token; logs the call
gn_get() {
  local result=$(curl -s -m 900 -H "Authorization: Bearer $TOKEN" -D "$2.h" -o "$2" -w '%{http_code}\t%{time_total}\t%{size_download}' "$API$1")
  local request_id=$(grep -i '^x-request-id' "$2.h" | tr -d '\r' | cut -d' ' -f2); rm -f "$2.h"
  echo -e "$(date -u +%FT%TZ)\t$1\t$result\t$request_id" >> $OUT/calls.txt
}
# fetch_values DATASET PROBESET: one trait's values, to values/DATASET__PROBESET.json
fetch_values() {
  local encoded=$(jq -rn --arg s "$2" '$s | @uri')
  gn_get "/datasets/$1/probesets/$encoded/values" "$RAW/values/$1__$2.json"
}

# ---- Step 1a: GN4AI build, the APOE peptide, and the mice's case attributes ----
curl -s $API/version > $RAW/version.json
echo "GN4AI build: $(jq -r .data.git $RAW/version.json)"
gn_get /datasets/$PROTEOME/probesets/$PEPTIDE $RAW/peptide_metadata.json
gn_get /groups/BXD-Longevity/case-attributes $RAW/case_attributes_BXD-Longevity.json

# ---- Step 1b: every expression trait carrying each gene symbol, in the aging colony and in the BXD group ----
for symbol in $CANDIDATES $AGE_GENES; do
  for group in BXD-Longevity BXD; do
    gn_get "/genes/$symbol/traits?group=$group&limit=5000" $RAW/genes/${symbol}_$group.json
  done
done

# ---- Step 1c: values of the proteome peptides (APOE, Acaa2, Gfap) and of APOE in the 2023 version ----
for symbol in Apoe $AGE_GENES; do
  for peptide in $(jq -r --arg ds $PROTEOME '.data[] | select(.[0] == $ds) | .[4]' $RAW/genes/${symbol}_BXD-Longevity.json); do
    fetch_values $PROTEOME $peptide
  done
done
fetch_values $PROTEOME_2023 $APOE_2023

# ---- Step 1d: hippocampal mRNA of the candidates, and the four other Arhgap10 assays of Rob's table ----
for symbol in $CANDIDATES; do
  jq -r --argjson datasets "$HIPPOCAMPUS_MRNA" '.data[] | select(.[0] as $d | $datasets | index($d)) | "\(.[0]) \(.[4])"' \
     $RAW/genes/${symbol}_BXD.json > $RAW/genes/${symbol}_hippocampus.txt
  while read dataset probeset; do fetch_values $dataset $probeset; done < $RAW/genes/${symbol}_hippocampus.txt
done
for assay in $ARHGAP10_ASSAYS; do
  gn_get /datasets/${assay%%:*}/probesets/${assay##*:} $RAW/values/${assay%%:*}__${assay##*:}.metadata.json
  fetch_values ${assay%%:*} ${assay##*:}
done

# ---- Step 1e: every probe set of the window dataset (one bulk call), then values for those on Chr 8 at 74-81 Mb ----
gn_get /datasets/$WINDOW_DATASET/probesets $RAW/${WINDOW_DATASET}_probesets.json
for probeset in $(jq -r --argjson lo $WINDOW_FROM_MB --argjson hi $WINDOW_TO_MB '.data[] | select(.chr == "8" and .mb >= $lo and .mb <= $hi) | .name' $RAW/${WINDOW_DATASET}_probesets.json); do
  fetch_values $WINDOW_DATASET $probeset
done

# ---- Step 1f: UCSC gene models and sequence, UniProt ARHGAP10, founder variants ----
curl -s -m 120 "$UCSC_GENES" -o $RAW/ucsc_refseq_chr8_60_80Mb.json
curl -s -m 120 "$UCSC_S668N" -o $RAW/ucsc_sequence_chr8_77277150_77277200.json
curl -s -m 120 https://rest.uniprot.org/uniprotkb/Q6Y5D8.json -o $RAW/uniprot_Q6Y5D8_mouse_ARHGAP10.json
curl -s -m 120 https://rest.uniprot.org/uniprotkb/A1A4S6.json -o $RAW/uniprot_A1A4S6_human_ARHGAP10.json
unzip -p $FOUNDER_ZIP "$FOUNDER_CHR8" | gzip -dc | awk -F'\t' '/^#CHROM/ {print; next} /^#/ {next} $2 >= 74000000 && $2 <= 81000000' > $RAW/founders_chr8_74_81Mb.vcf

echo "GN4AI calls: $(($(wc -l < $OUT/calls.txt) - 1)), not 200: $(awk -F'\t' 'NR > 1 && $3 != 200' $OUT/calls.txt | wc -l | tr -d ' ')"
echo "Values files: $(ls $RAW/values | grep -v metadata | wc -l | tr -d ' '); founder variants: $(($(wc -l < $RAW/founders_chr8_74_81Mb.vcf) - 1))"
