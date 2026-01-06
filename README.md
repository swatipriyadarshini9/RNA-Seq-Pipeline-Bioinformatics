# RNA-Seq-Pipeline-Bioinformatics-Mini-Project
Minimal shell-based RNA-Seq processing pipeline. The repository contains a set of small, focused scripts that perform common steps from basic preprocessing, alignment and gene-level counting to differential expression analysis (DESeq2) or downstream enrichment.

## Contents
- `scripts/01_prefetch_fastq_fastqc.sh` — download FASTQ (SRA/prefetch) and run FastQC
- `scripts/02_trimmomatic.sh` — trim adapters / low-quality bases with Trimmomatic
- `scripts/03_download_ref_build_index.sh` — download reference and build index for aligner
- `scripts/04_align.sh` — align reads to the reference (invoke chosen aligner)
- `scripts/05_samtools_sort.sh` — sort and index alignments with `samtools`
- `scripts/06_featurecounts.sh` — count reads per gene using `featureCounts` (Subread)
-  run_deseq_final.R - Nano file to be run (DESeq)

## Prerequisites
- A POSIX-compatible shell (bash).
- Tools commonly used by the scripts (available via Bioconda): `sra-tools` (prefetch/fastq-dump), `fastqc`, `trimmomatic`, an aligner (e.g. `hisat2`/`star`/`bwa`), `samtools`, `subread` (featureCounts), `openjdk` for Trimmomatic, and R and Bioconductor packages (DESeq2, EnhancedVolcano) for differential expression downstream.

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
3. Run your nano file on your terminal
```bash 
 run_deseq_final.R
```

Notes:
- Scripts are intended as examples/workflow steps; adapt file paths, parameters, and tool choices to your data and cluster/environment.
- Check each script for configurable variables (input lists, threads, paths) before running.
- Graphs generated using DESeq include PCA and volcano plots. Based on current (2026) best practices, dispersion plots are now preferred.
- For publication-quality visualization, a top-gene expression boxplot can be generated using ggpubr. The gene with the lowest adjusted p-value (padj) is taken for analysis; eg: H2AC18 in this miniproject.
- Use Enrich and David for understanding gene expression data from the samples filtered in DESeq_filtered.csv 
---
Created January 2026
