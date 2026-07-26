// Step 01b: quality control with FastQC
process FASTQC {
    tag "$sample"
    label 'process_low'
    publishDir "${params.outdir}/fastqc", mode: 'copy'

    conda "bioconda::fastqc=0.12.1"
    container "quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0"

    input:
    tuple val(sample), path(reads)

    output:
    path "*_fastqc.{zip,html}", emit: reports

    script:
    """
    fastqc --threads ${task.cpus} ${reads}
    """

    stub:
    """
    touch ${sample}_fastqc.zip ${sample}_fastqc.html
    """
}
