#!/usr/bin/env nextflow
/*
 * RNA-Seq -> DESeq2 pipeline (Nextflow DSL2)
 *
 * Reproduces the original shell scripts as a reproducible, parallel workflow:
 *   01 prefetch + fastq-dump  -> PREFETCH_DUMP
 *   01 fastqc                 -> FASTQC
 *   02 trimmomatic            -> TRIMMOMATIC
 *   03 build hisat2 index     -> BUILD_INDEX
 *   04 hisat2 align           -> HISAT2_ALIGN
 *   05 samtools sort          -> SAMTOOLS_SORT
 *   06 featurecounts          -> FEATURECOUNTS
 *   07 deseq2                 -> DESEQ2
 */

nextflow.enable.dsl = 2

include { PREFETCH_DUMP } from './modules/prefetch_dump.nf'
include { FASTQC        } from './modules/fastqc.nf'
include { TRIMMOMATIC   } from './modules/trimmomatic.nf'
include { BUILD_INDEX   } from './modules/build_index.nf'
include { HISAT2_ALIGN  } from './modules/align.nf'
include { SAMTOOLS_SORT } from './modules/samtools_sort.nf'
include { FEATURECOUNTS } from './modules/featurecounts.nf'
include { DESEQ2        } from './modules/deseq2.nf'

def helpMessage() {
    log.info """
    ==================================================
     RNA-Seq DESeq2 pipeline  v${workflow.manifest.version}
    ==================================================
    Usage:
      nextflow run . -profile docker --samplesheet samplesheet.csv

    Key parameters:
      --samplesheet       CSV with columns: sample,srr,condition
      --genome_fasta_url  Reference genome FASTA (.fna.gz) URL
      --genome_gtf_url    Reference annotation (.gtf.gz) URL
      --reference_level   Baseline condition for the DESeq2 contrast (default: ${params.reference_level})
      --outdir            Output directory (default: ${params.outdir})

    Profiles: docker | singularity | conda | test
    """.stripIndent()
}

workflow {
    if (params.help) {
        helpMessage()
        return
    }

    // ---- Parse samplesheet: sample,srr,condition ----
    ch_samples = Channel
        .fromPath(params.samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            if (!row.sample || !row.srr || !row.condition)
                error "Samplesheet must have columns: sample, srr, condition"
            tuple(row.sample.trim(), row.srr.trim(), row.condition.trim())
        }

    // ---- 01: download FASTQ ----
    PREFETCH_DUMP( ch_samples.map { sample, srr, cond -> tuple(sample, srr) } )

    // ---- 01b: QC ----
    FASTQC( PREFETCH_DUMP.out.fastq )

    // ---- 02: trim ----
    TRIMMOMATIC( PREFETCH_DUMP.out.fastq )

    // ---- 03: reference index (runs once, in parallel with the above) ----
    BUILD_INDEX( params.genome_fasta_url )

    // ---- 04: align (index reused across all samples) ----
    HISAT2_ALIGN( TRIMMOMATIC.out.trimmed, BUILD_INDEX.out.index.first() )

    // ---- 05: sort ----
    SAMTOOLS_SORT( HISAT2_ALIGN.out.sam )

    // ---- 06: gene counts (gather all BAMs into one featureCounts run) ----
    ch_bams = SAMTOOLS_SORT.out.bam
        .map { sample, bam -> bam }
        .collect()
    FEATURECOUNTS( ch_bams, params.genome_gtf_url )

    // ---- 07: differential expression ----
    ch_samplesheet = Channel.fromPath(params.samplesheet, checkIfExists: true)
    ch_deseq2_script = Channel.fromPath("${projectDir}/bin/deseq2.R", checkIfExists: true)
    DESEQ2( FEATURECOUNTS.out.counts, ch_samplesheet, ch_deseq2_script )
}

workflow.onComplete {
    log.info ( workflow.success
        ? "\nPipeline complete. Results in: ${params.outdir}\n"
        : "\nPipeline failed. See the log above.\n" )
}
