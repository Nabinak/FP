#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --time=30
#SBATCH --mail-type=FAIL
#SBATCH --output=slurm-salmon_quant-%j.out
set -euo pipefail

# Quantify transcript expression with Salmon for the paired-end FASTQ files of one sample
# Usage: sbatch scripts/salmon_quant.sh <STAR transcriptome BAM> <Transcripts FASTA file> <output dir>

# Constants
SALMON_CONTAINER=oras://community.wave.seqera.io/library/salmon:2.8.0--3c08cbdc1b311e75

# Copy the placeholder variables
bam="$1"
transcripts_fa="$2"
outdir="$3"


# Infer the "sample ID" - we need this for the output dir specification
sample_id=$(basename "$bam" _Aligned.toTranscriptome.out.bam)

# Initial logging
echo "# Starting script salmon_quant.sh"
date
echo "# Input STAR transcriptome BAM file: $bam"
echo "# Input Transcripts FASTA file:   $transcripts_fa"
echo "# Output dir:                     $outdir"
echo "# Sample ID (inferred):           $sample_id"
echo

# Create the output dir (with a subdir for Slurm logs)
mkdir -p "$outdir"/logs

# Run Salmon
apptainer exec "$SALMON_CONTAINER" salmon quant \
    --targets "$transcripts_fa" \
    --libType A \
    --alignments "$bam" \
    --threads 8 \
    --output "$outdir"/"$sample_id"

# Final logging
echo
echo "# Used Salmon version:"
apptainer exec "$SALMON_CONTAINER" salmon --version
echo "# Successfully finished script salmon_quant.sh"
date
