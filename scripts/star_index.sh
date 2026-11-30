#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --time=2:00:00
#SBATCH --output=slurm-star_index-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Create Star index for a reference genome FASTA file
# Usuage: sbatch scripts/star_index.sh <ref genome FASTA file> <output dir>

# STAR Container
STAR_CONTAINER=oras://community.wave.seqera.io/library/star:2.7.11b--d61915af03bd3432

# Copy the placeholder variables
ref_assembly="$1"
outdir="$2"

# Initial logging
echo "# Starting script star_index.sh"
date
echo "# Input reference genome FASTA file: $ref_assembly"
echo "# Output dir: $outdir"
echo

# Create the output dir (with a subdir for slurm logs)
mkdir -p "$outdir/logs"

# Run STAR
apptainer exec "$STAR_CONTAINER" STAR \
    --runMode genomeGenerate \
    --genomeDir "$outdir" \
    --genomeFastaFiles "$ref_assembly" \
    --runThreadN 8

# Final logging
echo 
echo "# Used STAR version:"
apptainer exec "$STAR_CONTAINER" STAR --version
echo "# Successfully finished script star_index.sh"
date
