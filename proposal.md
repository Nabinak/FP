# Description of the final project and dataset
The project I am working for the final project is trying to compare different responses of a soybean genotype during infection by two different soybean cyst nematode (SCN). The soybean genotype used here is named as Gm072 and two SCN are named as HG type 0 and HG type 1.2.5.7. In this project, I will be comparing the what transcriptomic changes is caused by these two SCN on the selected soybean genotype. 
The data I will be working is RNA-seq data (paired end Illumina RNA-seq reads), which provide raw FASTQ files. In total there are 9 samples, where soybean genotype is inoculated with Type 0, Type 1.2.5.7 and control and was replicated three times. Here, 3 treatments with 3 replication (3*3 =9) make it total of 9 samples. This data for this project is provided by my advisor Dr Tracy Hawk, where originally they comapared two soybean genotypes against these two SCN. However for simplifying the task for my final project I decided to use one genotype and compare against two nematode. The approximate total size of the dataset I will be working is 36.59 Gb. The accession number (SRA identifier) for the dataset is [SRP439407] (https://trace.ncbi.nlm.nih.gov/Traces/sra?study=SRP439407)
I have access to this data but I am having confusion on downloading this raw FASTQ files, I will explain in detail on section below. 

# Vision for use of dataset and plan for the project
The plan for using the dataset is following the concept taught in the class. For this work, my plan is to follow the general workflow used for the RNA-seq data (FASTQ files) first my arranging the raw files in the project for further analysis. The steps to be followed can be listed as:
1. ### Quality assessment of raw sequenced files (FASTQ files): 
- The raw reads will be processed using FASTQC
- Then using TrimGalore, low quality reads and adapters will be removed. 
2. ### Alignment of the trimmed quality reads
- The trimmed high quality reads will be aligned/mapped to the reference genome of Williams 82 soybean using STAR. 
3. ### Create the metrics report using MultiQC
- Using MultiQC I can compare alignment quality for the entire dataset. 

I know with this data, I can do differential gene expression analysis but not very sure about how to do that. Once I learn it, I am planning to process this datset to get graphs and figures representing the differential gene expression. 

For each of the steps, I will try to make the scripts similar to what I learn in the class. For these I will try to submit the slurm batch jobs mostly beacuse it seems like it would be faster and more efficient on doing batch jobs. The plan is to have a separate dir as results for all the results, separate dir for scripts. As instructed I will have the data directory that will store my raw data (FASTQ files). The results dir probably will have further sub dir for logs and all output dirs for the software I will be using for processing datasets. Scripts dir will have separate script files for different software as well. 

# Uncertain aspects of the project
There are couple of the things I would like to discuss here:

1. First is downloading the raw FASTQ files. It took little while to get to the source of the raw files (may be I am not confident on finding the easier way to navigate this part). I found your guide to find public dataset using SAR explorer and I got to the part where I can see the FASTQ files url and access them too. There is a bash script using curl command to access that but I am unsure on how to use it or what is the functionality of it. I am also not confident on how the output will be stored in my directory once I use the script. I had one-on-one meeting with Kelsey last week and discussed on this matter. 
Here are some aspects I would need help on 

- A trial run of importing a single raw data file using SRA Explorer was completed by Kelsey during meeting.
 
Terminal output:
 
```
[kstarr791@p0220 sandbox]$ curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR247/041/SRR24727841/SRR24727841_1.fastq.gz -o SRR24727841_GSM7426410_Gm072_H._glycines_Race_2_infected_RNA_bio_rep_1_Glycine_max_RNA-Seq_1.fastq.gz
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                 Dload  Upload   Total   Spent    Left  Speed
17 2657M   17  475M    0     0   395k      0  1:54:48  0:20:31  1:34:17     0
curl: (18) transfer closed with 2288652065 bytes remaining to read.
```
 
ls -lh gives this output:
```
476M Nov 12 16:41 SRR24727841_GSM7426410_Gm072_H._glycines_Race_2_infected_RNA_bio_rep_1_Glycine_max_RNA-Seq_1.fastq.gz
```
I would be grateful for clarification on this: Given the resources and time spent on transferring one fastq.gz file, I think SBATCH job should be appropriate, but it is unclear what "curl: (18) transfer closed with 2288652065 bytes remaining to read." above means? The file was created, and it is 475M, so it appears to be successful? 

2. About the documenting of the genAI use, should the CLAUDE.MD file be included into the final project or it operates on the whole project in the course? To clarify further, do I have to make new CLAUDE.MD file again for this final project? 

3. Is using R or Quarto helpful for analysis in creating figure or graphs about the result produced with alignment? Can you guide me little about how I can be able to do differential gene expression? I did some search on it and I think I will be able to use DESEQ2 package, so is this package also useful for alignment and count of quality reads or is it more than that? Just a little guidance here help me to get clear on what final output I can get with this RNA seq data. 

# Reason to choose this project

The major reason is to experience with working on RNA seq data as part of mmy graduate work I will be working on these kind of datasets. My work is in soybean cyst nematode and the context of this work in the dataset I am using is familiar to me. However, this is first time I am getting exposed to RNA seq data beside the omics class. I will also be working on whole genome sequencing data for my own project so the skills and practice I have with this current dataset will be in direct use for my research work.So, this project will be a practice work for me when I have to analyse my own RNA seq data in future.  

