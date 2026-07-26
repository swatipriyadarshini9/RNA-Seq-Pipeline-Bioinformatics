// Step 01: download an SRA run and convert to single-end FASTQ
process PREFETCH_DUMP {
    tag "$sample"
    label 'process_low'
    publishDir "${params.outdir}/fastq", mode: 'copy'

    conda "bioconda::sra-tools=3.1.1"
    container "quay.io/biocontainers/sra-tools:3.1.1--h4304569_1"

    input:
    tuple val(sample), val(srr)

    output:
    tuple val(sample), path("${sample}.fastq.gz"), emit: fastq

    script:
    """
    prefetch --max-size 100g "${srr}"
    fastq-dump --split-files --gzip "${srr}/${srr}.sra"

    # single-end: keep read 1 and normalise the file name to the sample id
    mv "${srr}_1.fastq.gz" "${sample}.fastq.gz"
    """

    stub:
    """
    echo "stub fastq for ${sample} (${srr})" | gzip > "${sample}.fastq.gz"
    """
}
