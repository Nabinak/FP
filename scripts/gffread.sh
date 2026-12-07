#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=1
#SBATCH --time=0:30:00
#SBATCH --output=slurm-gffread-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Create transcript FASTA file for Salmon using gffread from reference genome FASTA and GTF
# Usage: scripts/gffread.sh <ref genome FASTA file> <ref annotation gtf file> <output dir>

# gffread Container
GFFREAD_CONTAINER=oras://community.wave.seqera.io/library/gffread:0.12.9--6218c789425eee86

# Copy the placeholder variables
ref_assembly="$1"
ref_annotation="$2"
outdir="$3"

# Save clean GTF file in the same folder as original gtf 
cleaned_gtf="$(dirname "$ref_annotation")/$(basename "$ref_annotation" .gtf).cleaned.gtf"

# Initial logging
echo "# Starting script gffread.sh"
date
echo "# Input reference genome FASTA file: $ref_assembly"
echo "# Input GTF annotation file: $ref_annotation"
echo "# Cleaned GTF output file: $cleaned_gtf"
echo "# Output dir: $outdir"
echo

# Create the output dir (with a subdir for slurm logs)
mkdir -p "$outdir/logs"

# Replace semicolons inside double quote in the GTF file with underscores (e.g., got that error in gene_id "GMAPHO1;H12")
awk -F'"' -v OFS='"' '{for (i=2; i<=NF; i+=2) gsub(/;/, "_", $i)} 1' "$ref_annotation" > "$cleaned_gtf"

# Run gffread
apptainer exec "$GFFREAD_CONTAINER" gffread \
    -w "$outdir/transcripts.fa" \
    -g "$ref_assembly" \
    "$cleaned_gtf" 
   
# Final logging
echo 
echo "# Used gffread version:"
apptainer exec "$GFFREAD_CONTAINER" gffread --version
echo "# Successfully finished script gffread.sh"
date
