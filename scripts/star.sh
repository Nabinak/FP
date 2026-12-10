#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=4:00:00
#SBATCH --output=slurm-star-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# Create Star to align paired-end trimmed FASTQ files of a sample to a reference genome 
# Usuage: sbatch scripts/star.sh <R1 FASTQ file> <R2 FASTQ file> <STAR index dir> <output dir>

# STAR container
STAR_CONTAINER=oras://community.wave.seqera.io/library/star:2.7.11b--d61915af03bd3432

# Copy the placeholder variable
fastq_r1="$1"
fastq_r2="$2"
index_dir="$3"
outdir="$4"

# Infer sample ID
sample_id=$(basename "$fastq_r1" _R1.fastq.gz)

# Initial logging 
echo "# Starting star.sh" 
date
echo "# Input R1 FASTQ file:      $fastq_r1"
echo "# Input R2 FASTQ file:      $fastq_r2"
echo "# Input star index:         $index_dir"
echo "# Output dir:               $outdir"
echo "# Sample ID:                $sample_id"
echo

# Create the output dir (with a subdir for Slurm logs)
mkdir -p "$outdir"/logs

# # Decompress reads on the host (container has no zcat/gzip)
tmpdir="${TMPDIR:-/tmp}/star_${sample_id}_$$"
mkdir -p "$tmpdir"
trap 'rm -rf "$tmpdir"' EXIT

echo "# Decompressing reads to $tmpdir"
gzip -cd "$fastq_r1" > "$tmpdir/R1.fastq"
gzip -cd "$fastq_r2" > "$tmpdir/R2.fastq" 

# Run Star
apptainer exec --bind "$tmpdir" "$STAR_CONTAINER" STAR \
    --runMode alignReads \
    --genomeDir "$index_dir" \
    --readFilesIn "$tmpdir/R1.fastq" "$tmpdir/R2.fastq" \
    --outFileNamePrefix "$outdir/${sample_id}_" \
    --outSAMtype BAM SortedByCoordinate \
    --quantMode TranscriptomeSAM \
    --runThreadN 8

# Final logging 
echo 
echo "# Used STAR version:"
apptainer exec "$STAR_CONTAINER" STAR --version
echo "# Successfully finished script star.sh"
date

