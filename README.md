# RNA-Seq-Pipeline-Bioinformatics-Mini-Project
Minimal shell-based RNA-Seq processing pipeline. The repository contains a set of small, focused scripts that perform common steps from fetching FASTQ data through read counting.

## Contents
- `scripts/01_prefetch_fastq_fastqc.sh` — download FASTQ (SRA/prefetch) and run FastQC
- `scripts/02_trimmomatic.sh` — trim adapters / low-quality bases with Trimmomatic
- `scripts/03_download_ref_build_index.sh` — download reference and build index for aligner
- `scripts/04_align.sh` — align reads to the reference (invoke chosen aligner)
- `scripts/05_samtools_sort.sh` — sort and index alignments with `samtools`
- `scripts/06_featurecounts.sh` — count reads per gene using `featureCounts` (Subread)

## Prerequisites
- A POSIX-compatible shell (bash).
- Tools commonly used by the scripts (available via Bioconda): `sra-tools` (prefetch/fastq-dump), `fastqc`, `trimmomatic`, an aligner (e.g. `hisat2`/`star`/`bwa`), `samtools`, `subread` (featureCounts), and `openjdk` for Trimmomatic.

Example Conda install (optional):

```bash
conda create -n rnaseq -c conda-forge -c bioconda \
  sra-tools fastqc trimmomatic hisat2 samtools subread openjdk
conda activate rnaseq
```

## Usage
1. Make scripts executable:

```bash
chmod +x scripts/*.sh
```

2. Inspect each script's header/comments for required inputs (sample lists, reference paths, output dirs). Run the scripts in the numbered order:

```bash
./scripts/01_prefetch_fastq_fastqc.sh
./scripts/02_trimmomatic.sh
./scripts/03_download_ref_build_index.sh
./scripts/04_align.sh
./scripts/05_samtools_sort.sh
./scripts/06_featurecounts.sh
```

Notes:
- Scripts are intended as examples/workflow steps; adapt file paths, parameters, and tool choices to your data and cluster/environment.
- Check each script for configurable variables (input lists, threads, paths) before running.

---
Created January 2026
