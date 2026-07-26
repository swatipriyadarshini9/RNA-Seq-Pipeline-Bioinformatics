# RNA-Seq → DESeq2 Pipeline (Nextflow)

A single-end RNA-Seq differential-expression pipeline. It downloads reads from
SRA, performs QC and trimming, aligns to a reference genome, quantifies genes,
and runs DESeq2 — all orchestrated by **Nextflow (DSL2)** and continuously
tested with **GitHub Actions**.

The original step-by-step shell scripts (`01_*.sh` … `06_featurecounts.sh`,
`run_deseq_final.R`) are kept in the repo for reference; the Nextflow workflow
reproduces exactly those steps in a reproducible, parallel, container-based way.

## Workflow

```
samplesheet.csv
      │
      ▼
PREFETCH_DUMP ─► FASTQC
      │
      ▼
 TRIMMOMATIC        BUILD_INDEX (genome FASTA → HISAT2 index)
      │                   │
      └──────► HISAT2_ALIGN ◄─┘
                   │
                   ▼
             SAMTOOLS_SORT
                   │
                   ▼
             FEATURECOUNTS  (+ genome GTF)
                   │
                   ▼
                DESEQ2  → results CSV + PCA / volcano / dispersion / top-gene plots
```

| Step | Module | Tool |
|------|--------|------|
| Download FASTQ | `modules/prefetch_dump.nf` | sra-tools |
| Quality control | `modules/fastqc.nf` | FastQC |
| Trimming | `modules/trimmomatic.nf` | Trimmomatic |
| Build index | `modules/build_index.nf` | HISAT2 |
| Align | `modules/align.nf` | HISAT2 |
| Sort/index | `modules/samtools_sort.nf` | samtools |
| Gene counts | `modules/featurecounts.nf` | Subread featureCounts |
| Diff. expression | `modules/deseq2.nf` + `bin/deseq2.R` | DESeq2 |

## Requirements

- [Nextflow](https://www.nextflow.io/) `>=23.04`
- One container/environment backend: **Docker**, **Singularity**, or **Conda**

Nextflow pulls every tool automatically as a Biocontainer (or Conda package),
so nothing else needs to be installed by hand.

## Quick start

```bash
# Docker (recommended)
nextflow run . -profile docker --samplesheet assets/samplesheet.csv

# Singularity (HPC)
nextflow run . -profile singularity

# Conda
nextflow run . -profile conda
```

Show all options:

```bash
nextflow run . --help
```

## Input samplesheet

A CSV with three columns (see `assets/samplesheet.csv`):

```csv
sample,srr,condition
SRR554397,SRR554397,treated
SRR554398,SRR554398,treated
SRR554401,SRR554401,untreated
SRR554402,SRR554402,untreated
```

- `sample` — unique sample id used to name all outputs
- `srr` — SRA run accession to prefetch
- `condition` — group label used by DESeq2 (e.g. `treated` / `untreated`)

## Key parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--samplesheet` | `assets/samplesheet.csv` | Input CSV |
| `--genome_fasta_url` | GRCh38.p14 RefSeq FASTA | Reference genome (`.fna.gz`) |
| `--genome_gtf_url` | GRCh38.p14 RefSeq GTF | Annotation (`.gtf.gz`) |
| `--reference_level` | `untreated` | Baseline level for the DESeq2 contrast |
| `--adapters` | `TruSeq3-SE` | Built-in Trimmomatic adapter set |
| `--outdir` | `results` | Output directory |
| `--max_cpus` / `--max_memory` / `--max_time` | `8` / `16.GB` / `48.h` | Resource ceilings |

## Outputs (`results/`)

```
results/
├── fastq/         raw FASTQ
├── fastqc/        FastQC reports
├── trimmed/       trimmed FASTQ
├── reference/     HISAT2 index
├── aligned/       alignment logs
├── bam/           sorted, indexed BAMs
├── counts/        featureCounts matrix + summary
├── deseq2/        deseq2_results.csv + PCA / volcano / dispersion / top-gene PDFs
└── pipeline_info/ execution report, timeline, trace, DAG
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request:

- **Stub run** — executes the *entire* workflow with `-profile test -stub-run`
  on multiple Nextflow versions. This validates the DAG and all channel wiring
  in seconds without downloading any genomes or reads.
- **Lint** — resolves the configuration and compiles all Nextflow scripts.

Because the human genome index build and alignment are far too heavy for a
CI runner, CI verifies correctness of the pipeline *structure* via stub runs.
Real data runs are meant to be executed on a workstation/HPC with a container
or Conda backend.

## Local dry run

You can validate the workflow the same way CI does, without any data:

```bash
nextflow run . -profile test -stub-run
```

---
*Originally a set of shell scripts (Jan 2026); automated with Nextflow + GitHub Actions.*
