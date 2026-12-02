#!/bin/bash
#
# 3_map.sh
#
# copyright (c) 2026 - Rob Williams
#
# Step 3 of 4. Sends the three mapping requests of 2_map_bodies.R to GeneNetwork, which runs them on its own server:
# GEMMA per mouse (raw and adjusted values) and R/qtl on strain means with 1,000 permutations. Takes about 5 minutes.
# GN4AI's /compute/rqtl takes no permutation seed, so its thresholds differ slightly from run to run; the 1,000
# permutation maxima are kept in the reply.
#
# Run from the repository root after step 2:  GN4AI_TOKEN_FILE=/path/to/token bash GN4AI/apoe_chr8/3_map.sh
# Writes data/local/GN4AI/apoe_chr8/maps/*.json; appends each call to output/GN4AI/apoe_chr8/calls.txt
#

set -u
API=https://vesuvio.pu.ac.ke/gn4
MAPS=data/local/GN4AI/apoe_chr8/maps
OUT=output/GN4AI/apoe_chr8
TOKEN=$(tr -d '\n' < "$GN4AI_TOKEN_FILE")

# gn_post PATH BODY OUTFILE: one POST to GN4AI with the token; logs the call
gn_post() {
  local result=$(curl -s -m 900 -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' --data @"$2" \
                 -D "$3.h" -o "$3" -w '%{http_code}\t%{time_total}\t%{size_download}' "$API$1")
  local request_id=$(grep -i '^x-request-id' "$3.h" | tr -d '\r' | cut -d' ' -f2); rm -f "$3.h"
  echo -e "$(date -u +%FT%TZ)\t$1\t$result\t$request_id" >> $OUT/calls.txt
  echo "  $1: $result"
}

gn_post "/compute/gemma?id=apoe_chr8_gemma_raw" $MAPS/gemma_raw_body.json $MAPS/gemma_raw.json
gn_post "/compute/gemma?id=apoe_chr8_gemma_adjusted" $MAPS/gemma_adjusted_body.json $MAPS/gemma_adjusted.json
gn_post "/compute/rqtl?id=apoe_chr8_rqtl_strain_means" $MAPS/rqtl_strain_means_body.json $MAPS/rqtl_strain_means.json
