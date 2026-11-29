#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --cpus-per-task=8
#SBATCH --time=2:00:00
#SBATCH --output=slurm-star-%j.out
#SBATCH --mail-type=FAIL
set -euo pipefail

# STAR container
CONTAINER=oras://community.wave.seqera.io/library/star:2.7.11b--d61915af03bd3432

# Copy the placeholder variable
fastq_r1="$1"
fastq_r2="$2"
ref_assemby="$3"
outdir="$4"

# Initial logging 
echo "# Starting star.sh" 
date
echo "# Input R1 FASTQ file:      $fastq_r1"
echo "# Input R2 FASTQ file:      $fastq_r2"
echo "# Input reference genome file: $ref_assembly"
echo "# Output dir:               $outdir"
echo

# 
