#!/bin/bash
set -euo pipefail

# Build a transcript-to-gene table (for tximport) from a GTF, and check transcript IDs match those in a Salmon quant.sf file
# Usage: bash scripts/t2genetable.sh <GTF annotation file> <example salmon quant.sf> <output dir>

# Copy the placeholder variable
ref_annotation="$1"
quant="$2"
outdir="$3"

# Define the output file
t2gene_tsv="$outdir"/t2gene.tsv

# Initial logging
echo "# Starting script t2genetable.sh"
date
echo "# Input GTF annotation file:      $ref_annotation"
echo "# Input Salmon quant.sf file:     $quant"
echo "# Output dir:                     $outdir"
echo "# Output file:                    $t2gene_tsv"
echo

# Create the output dir
mkdir -p "$outdir"

# Build the transcript-to-gene table
{
  printf "TXNAME\tGENEID\n"
  awk -F'\t' -v OFS='\t' '
    !/^#/ && ($3 == "transcript" || $3 == "exon") {
      tx = ""; g = ""
      if (match($9, /transcript_id "[^"]+"/)) {
        tx = substr($9, RSTART + 15, RLENGTH - 16)
      }
      if (match($9, /gene_id "[^"]+"/)) {
        g = substr($9, RSTART + 9, RLENGTH - 10)
      }
      if (tx != "" && g != "") {
        print tx, g
      }
    }' "$ref_annotation" | sort -u
} > "$t2gene_tsv"

# Count transcripts and genes
n_tx=$(tail -n +2 "$t2gene_tsv" | wc -l)
n_genes=$(tail -n +2 "$t2gene_tsv" | cut -f2 | sort -u | wc -l)
echo "# Number of transcripts: $n_tx"
echo "# Number of genes: $n_genes"
[[ "$n_tx" -gt 0 ]] || { echo "ERROR: empty table" >&2; exit 1; }

# Check every transcript in quant.sf is in the table
missing=$(comm -23 \
    <(tail -n +2 "$quant" | cut -f1 | sort -u) \
    <(tail -n +2 "$t2gene_tsv"   | cut -f1 | sort -u) | wc -l)
echo "# Transcripts in quant.sf missing from table: $missing"
[[ "$missing" -eq 0 ]] || { echo "ERROR: ID mismatch between GTF and quant.sf" >&2; exit 1; }

# Final logging
echo 
echo "# First lines of the output table:"
head -n 4 "$t2gene_tsv"
echo "# Successfully finished script t2genetable.sh"
date