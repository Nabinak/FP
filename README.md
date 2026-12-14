# Investigating transcriptomic responses of two different soybean genotypes during infection by two different soybean cyst nematode (HG Types). 

## Background 
Soybean cyst nematode (SCN, *Heterodera glycines*) is the major pathogen of soybean, causing around $1.5 billion economical loss annually. The nematode are classified as HG types based on their ability to infect the soybean lines. HG type 1.2.5.7 (race 2) is a virulent SCN population and HG type 0 (race 3) is a avirulent SCN population. 

This project analyzed a publicly available RNA-seq dataset (SRA: SRP439407, BioProject: PRJNA975967, GEO: GSE233370) that has 18 paired-end samples: 2 soybean genotypes (Gm072 and Gm137), 3 SCN treatments (race2, race3 and control) with 3 replications. Raw reads are SRA runs SRR24727827-SRR24727844 ('data/meta/metadata.tsv')

## Goals
The main goal of the proposed project is to develop a reproducible, automated RNA-seq analysis to quantify the gene expression in the paired end samples of two soybean genotypes treated with two strain of soybean cyst nematode. The suggested workflow will aim to:
- Assess and improve the read quality using multiple programs like FastQC, TrimGalore.
- Map the reads to *Glycine max* reference genome using STAR. I used reference genome from <https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/>. This was used in the original study so I follwed the same.
- Quantify the transcripts using Salmon and summarized them to gene level with tximport.
- Identify genes differentially expressed between infected and control plants within each genotype with DESeq2.

## Workflow and script 

| Step | Script | Run as | Purpose |
|---|---|---|---|
| 1 | `scripts/sra_download.sh` | Slurm batch | Download FASTQ files from SRA |
| 2 | `scripts/fastqc.sh` | Slurm batch | Read QC |
| 3 | `scripts/trimgalore.sh` | Slurm batch | Adapter and quality trimming |
| 4 | `scripts/star_index.sh` | Slurm batch  | Build the STAR genome index |
| 5 | `scripts/star.sh` | Slurm batch | Align reads to the genome |
| 6 | `scripts/gffread.sh` | Slurm batch | Extract transcript sequences |
| 7 | `scripts/salmon_quant.sh` | Slurm batch | Quantify transcripts |
| 8 | `scripts/multiqc.sh` | Slurm batch | Combined QC report |
| 9 | `scripts/t2genetable.sh` | bash | Transcript-to-gene table |
| 10 | `scripts/tximport.qmd` | Positron / Quarto | Gene-level counts |
| 11 | `scripts/de_analysis.qmd` | Positron / Quarto | Differential expression |

The commands for each script are described in protocl.md

## Directory structure

```
data/meta/  sample metadata
data/fastq/ raw reads
data/ref/   reference genome and annotation
scripts/    scripts and quarto documnets
results/     output of each step
``` 
## Rerunning the analysis 

- OSC project: `PAS3493`
- Project directory; `(/fs/ess/PAS3493/people/nabinak77/FP/)
- The`protocol.md` has the commands for the project

## Status and future direction
- THis project only completes differential gene expression (DEGs), so in future this can be abapted to do functional enrichment (GO) analysis of DEGs.

## Use of generative AI 

I used Claude while working on this project. I wrote the first version of scripts and asked help with Claude in refining the scripts, help me figure out the error messages and help understand slum logs output and the warnings. 
