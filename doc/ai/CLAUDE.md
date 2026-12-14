# Final project: RNA-Seq project
 
Investing transcriptomic responses of two different soybean genotype during infection by two different soybean cyst nematode (HG Types). 

## Data

- FASTQ files are in `data/fastq`: paired-end, ~75-bp Illumina reads for
  36 samples
- Sample metadata is in `data/meta/metadata.tsv`
- Never modify, move, or delete anything in `data/`

## Project structure

- `scripts/`: scripts
- `results/`: all output, in a separate subdir for each step (e.g. `results/fastqc`)

## Computing infrastructure

- ## Computing infrastructure

- We work at the Ohio Supercomputer Center (OSC)
- We submit shell scripts as Slurm batch jobs with `sbatch`
- Put `#SBATCH` lines directly below the shebang line, with at least:
  `--account=PAS3493`, `--output=slurm-<program>-%j.out`, and `--mail-type=FAIL`
- If a program can use multiple cores, request them with `--cpus-per-task`,
  and set the program's cores/threads option to the same number
- In the usage line of a script, use `sbatch` instead of `bash`
- Don't submit jobs yourself: show me the `sbatch` command instead

## Shell script conventions

- Start scripts with `#!/bin/bash` and `set -euo pipefail`
- Below that, add a comment block with the script's purpose and a usage line
  (e.g. `# Usage: bash scripts/fastqc.sh <FASTQ file> <output dir>`)
- Copy arguments to descriptively named, lowercase variables (e.g. `fastq="$1"`);
  use uppercase only for constants (e.g. `CONTAINER=...`)
- At the start, report the script name, the date, and the inputs;
  at the end, report the program version, a success message, and the date
- Create output dirs with `mkdir -p` before writing to them
- Strike a balance between script functionality and robustness vs. simplicity and
  readability: I am a shell beginner
- In script comments, briefly explain any non-obvious commands, options, and constructs
- Programs that aren't available in the system path should be run with Apptainer
  containers from Seqera Containers (`oras://` URLs),
  not with `module load` or by installing them