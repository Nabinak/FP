# Final project progress

The primary update about the final project is change in the size of the dataset. My final project is about comparing the transcriptional changes caused by two strains of soybean cyst nematodes on two different soybean genotypes. When I proposed this work for my final project I wanted to do on only one genotype but with the discussion I had with both Dr Jelmer and Kelsey, I decided to work on both genotypes since its manageable. 

## Overview of scripts

1. So far, I have envisioned to follow the general workflow used for the RNA-seq data as we have been discussing in the class beginning with getting the raw FASTQ files from SRA. I used the SRA Toolkit to download the paired FASTQ files (from RNA seq) for the project. For this I have made a script sra_download.sh which has the command to download read from single sample. I submitted this as batch job individually for each accession number. The reads are in sub dir fastq with data dir. Since I used the SRR accession to get the reads, these downlaoded forward and reverse reads were named with SRR number which was difficult to understand. I decided to rename the FASTQ files which include information about genotype, nematode tretament and replication. I created the meta dir to include metadata.tsv file including all the information about dataset of the project. 

2. As a first step to RNA-seq analysis for this project, I started with using FastQC. Script fastqc.sh was created to run FASTQC on each fastq file individually and store the result under fastqc sub dir within results dir. Other script trimgalore.sh was created to run Trimgalore used for adapter and quality trimming of the FASTQ files. Since the dataset is paired end the script runs Trimgalore on the paired end FASTQ files for each sample. The produced result is stored under trimgalore sub dir within results dir. 
Then I wanted to aligned the trimmed reads to the reference genome of susceptible soybean, Willaims 82, I plan to use STAR. I created star_index.sh script for the creating a database for the reference genome which STAR will use it to align the trimmed reads. The result is stored in star_index dir. Then the star.sh script was create to do the alignment. Its result is stored in star dir. 
Another script was to run Salmon. I created salmon_index.sh script to creat a database to store the reference transcriptome for Salmon to work further for quantification. Its result is stored in salmon_index dir. Then script salmon_quant.sh was created which to quantify transcript. This will be useful in qunatifying gene expression further. So far these are the scripts created. Its result is stored in salmon dir. Both of the genome reference and transcriptome reference are store in sub dir ref within data dir. 
Further, I will also wannt to create multiqc script to run MULTIQC to compare outputs observed with running all the above programs. 

## To do list

I will work on multiqc script. I will also work on differential gene expression analysis using DESEQ2 package most probably in R. 

## Feedbacks addressed from my proposal

Based on discussion and feedbacks on my proposal, by mistake I have my proposal.md file in root dir but I moved it to doc dir. Also I had incomplete workflow in my proposal as my workflow ended after aligning the reads with STAR so I added another step of using Salmon to get to the differential gene expression analysis. Also, I got help in understanding better idea of downloading the FASTQ files from SRA and with some fail attempts and trials I used SRA toolkit to get the reads for the project. 

## Request for feedback:

I would appreciate if you could go through my STAR and Salmon scripts. In my STAR script, I did not include annotation gtf and only included reference genome. Is this good idea to go this way or should I reform my script including annotation too? 

My approach to use Salmon was independently of STAR as we learned in data management lecture but I realized it late that I could use Salmon with STAR. So is my approach right? Should I make some improvements?

I have a sandbox dir made to add the slurm logs and sra downloads so if you could ignore that I will appreciate. However, could you suggest if having sandbox dir is a good move? 

I would also appreciate your thoughts on directory structure and if I am making any errors which I could improve on. I am fine with you looking any aspects of the project and giving me feedbacks, however I would like to mention I am still not finished all the way. I am still working on refining my protocol and README too, so I will be grateful if you do not deduct big marks from them. 




