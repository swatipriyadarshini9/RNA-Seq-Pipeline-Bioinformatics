// Step 04: align single-end reads to the HISAT2 index
process HISAT2_ALIGN {
    tag "$sample"
    label 'process_high'
    publishDir "${params.outdir}/aligned", mode: 'copy', pattern: "*.log"

    conda "bioconda::hisat2=2.2.1"
    container "quay.io/biocontainers/hisat2:2.2.1--h503566f_8"

    input:
    tuple val(sample), path(reads)
    path index

    output:
    tuple val(sample), path("${sample}.sam"), emit: sam
    path "${sample}.hisat2.log",              emit: log

    script:
    """
    hisat2 -p ${task.cpus} \\
        -x ${index}/human_index \\
        -U ${reads} \\
        -S ${sample}.sam \\
        2> ${sample}.hisat2.log
    """

    stub:
    """
    touch ${sample}.sam ${sample}.hisat2.log
    """
}
