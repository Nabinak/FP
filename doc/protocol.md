# RNA-seq analysis comparing transcriptional changes caused by two strains soybean cyst nematode (HG Type o and HG Type 1.2.5.7) on two different soybean genotypes (Gm072 and Gm137)

- Author: Nabina Karki
- Date created: 2026-11-15
- Date last modified: 2026-11-29
- This was run at the Pitzer cluster of the Ohio Supercomputer Center (<https://www.osc.edu>)
- OSC working dir:`/fs/ess/PAS3493/people/nabink77/FP`
- GitHub repository: <https://github.com/Nabinak/FP>

## Prerequisities

- **Working dir**: 
- FP/

# Step 1: Getting the FASTQ files using SRA Toolkit. 
The `sra_download.sh` script downloads both forward and reverse FASTQ reads of sample from https://trace.ncbi.nlm.nih.gov/Traces/sra?study=SRP439407 dataset and store in data/fastq. 

```bash
sbatch scripts/sra_download.sh "$accession" data/fastq
```

The files download with SRR accession names so rename the files with treatment to understand each sample files easily. 
```bash 
while read -r sample_id srr_accession; do
    mv -v "data/fastq/${sample_id}_R1.fastq.gz" "data/fastq/${sample_id}_R1.fastq.gz"
    mv -v "data/fastq/${sample_id}_R2.fastq.gz" "data//fastq/${sample_id}_R2.fastq.gz"
done < <(cut -f1,2 data/meta/metadata.tsv | tail -n +2)
```
# Download reference files  

# download reference assembly
wget -P data/ref/assembly.fna https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_genomic.fna.gz

# download reference annotation gtf 
wget -P data/ref/annotation.gtf https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_genomic.gtf.gz

# download reference transcripts
wget -P data/ref/transcripts.fna https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_rna_from_genomic.fna.gz

## Set up: file paths
```bash
# Input:
- Paired-end RNA-seq reads are in `data/fastq`

fastq_dir=../data/fastq
ref_assembly=data/ref/assembly.fna/GCF_000004515.5_Glycine_max_v2.1_genomic.fna
ref_transcripts=data/ref/transcripts.fna/GCF_000004515.5_Glycine_max_v2.1_rna_from_genomic.fna
ref_annotation=data/ref/annotation.gtf/data/ref/annotation.gtf/GCF_000004515.5_Glycine_max_v2.1_genomic.gtf.gz


# Base output dir:
outdir=results
```

- **Software**:
- The scripts run programs using Apptainer containers, with links contained inside the scripts.

- All the codes are run inside the working dir. 

- Each script writes a Slurm log file (`slurm-<script>-<jobID>.out`) to the working dir.
After the jobs of a step have finished, check these logs for errors, then move them into a `logs/` dir within that step's output dir.

## Step 1: ## Step 1: Read QC with FastQC

The `fastqc.sh` script runs FastQC on 1 FASTQ file at a time,
and takes 2 arguments: the input FASTQ file and the output dir.

```bash
for fastq in "$fastq_dir"/*fastq.gz; do
    sbatch scripts/fastqc.sh "$fastq" results/fastqc
done
```

## Step 2: Read trimming with TrimGalore

The `trimgalore.sh` script runs TrimGalore on the paired-end FASTQ files of 1 sample at a time, and gives output FASTQ files the same names as the input files. This takes 3 arguments: the R1 FASTQ file, the R2 FASTQ file, and the output dir.

```bash
for fastq_r1 in "$fastq_dir"/*_R1.fastq.gz; do
    fastq_r2="${fastq_r1/_R1/_R2}"
    sbatch scripts/trimgalore.sh "$fastq_r1" "$fastq_r2" "$outdir"/trimgalore
done
```

## Step 3: Creating a reference genome index with STAR


The `star_index.sh` script creates a STAR index for the reference genome,
and takes 2 arguments: the genome FASTA file and the output dir.

```bash
sbatch scripts/star_index.sh "$ref_assembly" "$ref_annotation" "$outdir"/star_index
```

## Step 4: Alignment to a reference genome with STAR

The `star.sh` aligns the trimmed reads of a sample to the reference genome, and takes 4 arguments: the trimmed R1 and R2 FASTQ files, the STAR index dir, and the output dir.

```bash
for fastq_r1 in results/trimgalore/*_R1.fastq.gz; do
    fastq_r2="${fastq_r1/_R1/_R2}"
    sbatch scripts/star.sh "$fastq_r1" "$fastq_r2" "$outdir"/star_index "$outdir"/star
done
```

## Step 4: ## Step 2: Creating a transcriptome index with Salmon

The `salmon_index.sh` script creates a Salmon index for the reference transcriptome,
and takes 2 arguments: the transcriptome FASTA file and the output dir.

```bash
sbatch scripts/salmon_index.sh "$ref_transcripts" "$outdir"/salmon_index
```

## Step 5: ## Step 3: Pseudo-alignment and quantification with Salmon

The `salmon_quant.sh` script runs Salmon on the trimmed, paired-end FASTQ files
of 1 sample at a time. It takes 4 arguments: the R1 FASTQ file, the R2 FASTQ file, the Salmon index dir, and the output dir (which will get a subdir for each sample).

```bash
for fastq_r1 in "$outdir"/trimgalore/*_R1.fastq.gz; do
    fastq_r2="${fastq_r1/_R1/_R2}"
    sbatch scripts/salmon_quant.sh "$fastq_r1" "$fastq_r2" "$outdir"/salmon_index "$outdir"/salmon
done
```