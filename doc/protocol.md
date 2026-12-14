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
## For downloading all files at a time using the loop
```bash
bash 
for accession in SRR247278{27..44}; do
    echo "Submitting $accession"
    sbatch scripts/sra_download.sh "$accession" data/fastq
done
```

## Rename FASTQ files from SRR accession names to sample IDs to understand each file easily
## The metadata.tsv file has column 1 = sample_id, column 2 = srr_accession

```bash 
while IFS=$'\t' read -r sample_id srr_accession _; do
    mv -v "data/fastq/${srr_accession}_1.fastq.gz" "data/fastq/${sample_id}_R1.fastq.gz"
    mv -v "data/fastq/${srr_accession}_2.fastq.gz" "data/fastq/${sample_id}_R2.fastq.gz"
done < <(cut -f1,2 data/meta/metadata.tsv | tail -n +2)
```

# Download reference files  

# download reference assembly
wget -P data/ref/assembly.fna https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_genomic.fna.gz

# download reference annotation gtf 
wget -P data/ref/annotation.gtf https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_genomic.gtf.gz

# decompress gtf file
gunzip data/ref/annotation.gtf/GCF_000004515.5_Glycine_max_v2.1_genomic.gtf.gz 

# download reference transcripts
wget -P data/ref/transcripts.fna https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/004/515/GCF_000004515.5_Glycine_max_v2.1/GCF_000004515.5_Glycine_max_v2.1_rna_from_genomic.fna.gz

## Set up: file paths
```bash
# Input:
- Paired-end RNA-seq reads are in `data/fastq`

fastq_dir=../data/fastq
ref_assembly=data/ref/assembly.fna/GCF_000004515.5_Glycine_max_v2.1_genomic.fna
ref_annotation=data/ref/annotation.gtf/data/ref/annotation.gtf/GCF_000004515.5_Glycine_max_v2.1_genomic.gtf
ref_transcripts=results/gffread/transcripts.fa

# Base output dir:
outdir=results
```

**Software**:
- The scripts run programs using Apptainer containers, with links contained inside the scripts.

- All the codes are run inside the working dir. 

- Each script writes a Slurm log file (`slurm-<script>-<jobID>.out`) to the working dir.
After the jobs of a step have finished, check these logs for errors, then move them into a `logs/` dir within that step's output dir.

## Step 1: Read QC with FastQC

The `fastqc.sh` script runs FastQC on 1 FASTQ file at a time, and takes 2 arguments: the input FASTQ file and the output dir.

```bash
for fastq in "$fastq_dir"/*.fastq.gz; do
    sbatch scripts/fastqc.sh "$fastq" "$outdir"/fastqc
done
```
### After the jobs are finished, make sure to check the results and move the slurm logs

```bash
ls "$outdir"/fastqc/*.html | wc -l     # there should be 36 files 
ls "$outdir"/fastqc/*.zip  | wc -l     # there should be 36 files

mv slurm-fastqc-*.out "$outdir"/fastqc/logs
```

## Step 2: Read trimming with TrimGalore

The `trimgalore.sh` script runs TrimGalore on the paired-end FASTQ files of 1 sample at a time, and gives output FASTQ files the same names as the input files. It takes 3 arguments: the R1 FASTQ file, the R2 FASTQ file, and the output dir.

```bash
for fastq_r1 in "$fastq_dir"/*_R1.fastq.gz; do
    fastq_r2="${fastq_r1/_R1/_R2}"
    sbatch scripts/trimgalore.sh "$fastq_r1" "$fastq_r2" "$outdir"/trimgalore
done
```
### After the jobs are finished, check the slurm logs and move them
```bash
mv slurm-trimgalore-*.out "$outdir"/trimgalore/logs/
```

## Step 3: Creating a reference genome index with STAR

The `star_index.sh` script creates a STAR index for the reference genome. It takes 3 arguments: the genome FASTA file, the GTF annotation file and the output dir.

```bash
sbatch scripts/star_index.sh "$ref_assembly" "$ref_annotation" "$outdir"/star_index
```
### After the job is finished, check the slurm log and move 
```bash 
mv slurm-star_index-*.out "$outdir"/star_index/logs/
```

## Step 4: Alignment of reads to the reference genome with STAR

The `star.sh` script aligns the trimmed reads of a sample to the reference genome. It takes 4 arguments: the trimmed R1 and R2 FASTQ files, the STAR index dir, and the output dir. 

```bash
for fastq_r1 in "$outdir"/trimgalore/*_R1.fastq.gz; do
    fastq_r2="${fastq_r1/_R1/_R2}"
    sbatch scripts/star.sh "$fastq_r1" "$fastq_r2" "$outdir"/star_index "$outdir"/star
done
```
### After the job is finished, check the slurm log and move 

```bash 
mv slurm-star-*.out "$outdir"/star/logs/
```

## Step 5: Create a transcript FASTA file with gffread
The `gffread.sh` script extracts transcript sequence from the reference genome using the GTF annotation. The transcript FASTA is needed to run Salmon. Semicolons inside quoted GTF attribute values (e.g., `gene_id "GMAPHO1;H12"`) are first replaced with underscores because they break gffread. It takes 3 arguments: the genome FASTA file, the GTF annotation file, and the output dir. A cleaned copy of the GTF (`*.cleaned.gtf`) is saved next to the original and should be used to build the transcript-to-gene table.

```bash
sbatch scripts/gffread.sh "$ref_assembly" "$ref_annotation" "$outdir"/gffread
```
### After the job is finished, check the slurm log and move 

```bash 
mv slurm-gffread-*.out "$outdir"/gffread/logs/
```

## Step 6: Quantification of transcript expression with Salmon

The `salmon_quant.sh` script quantifies transcript abundance for a sample with Salmon using transcriptome BAM file produced by STAR. It takes 3 arguments: STAR transcriptome BAM file, the transcript FASTA file (from Step 5), and the output dir.

```bash
for bam in "$outdir"/star/*_Aligned.toTranscriptome.out.bam; do
    sbatch scripts/salmon_quant.sh "$bam" "$ref_transcripts" "$outdir"/salmon
done
```

### Move the slurm logs

```bash
mv slurm-salmon_quant-*.out "$outdir"/salmon/logs/
```

## Step 7: Summarize the QC with Multiqc

The `multiqc.sh` script runs MULTIQC on an input dir and combines results fron FastQC, TrimGalore, STAR and Salmon into a single HTML report. It takes two arguments: the input dir and the output dir.

```bash
sbatch scripts/multiqc.sh "$outdir" "$outdir"/multiqc
```
### Move the slurm logs

```bash
mv slurm-multiqc-*.out "$outdir"/multiqc/logs/
```
### Download multiqc_report.html and open the report in a brower to check read quality read from FastQC, adapter content and trimming statistics from TrimGalore, Star uniquely mapped percentage and Salmon results for all samples.

## Step 8: Build a transcript-to-gene table

The `t2genetable.sh` script builds the transcript-to-gene table that tximport need to summarize transcript-level Salmon estimates at the gene level. It takes 3 arguments: the GTF annotation file, a Salmon 'quant.sf' file from any one sample and output dir.

```bash
bash scripts/t2genetable.sh "$ref_annotation" "$outdir"/salmon/Gm137_control_rep3/quant.sf data/ref
```
## Step 9: Import Salmon estimates into R with tximport

This step is run interactively in Positron in the final project folder 'FP/'. The `fp_tximport.qmd` quarto script reads the quant.sf file of each sample and summarizes transcript-level estimates to gene level with tximport using transcript-to-gene table from step 8. Each chunks are run one by one. 

Outputs in `results/`: `tximport_object.rds`, `gene_counts.tsv` (estimated counts, non-integer) and `gene_tpm.tsv`.

## Step 10: Differential expression analysis with DESeq2

This step is run interactively in Positron in the final project folder 'FP/'. The `rnaseq_analysis.qmd' quarto script creates a DESeq2 object from the tximport object from step 9 and the sample metadata and runs DESeq2 with the group (genotype_treatment). It makes a PCA plot of the variance-stabilized counts and then tests four comparisons (race2 vs. control and race3 vs. control for each genotype). Genes are classified as upregulated or downregulated at an adjusted p-value < 0.05, and form volcano plot for each comparison.

