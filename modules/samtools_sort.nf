// Step 05: convert SAM to sorted, indexed BAM
process SAMTOOLS_SORT {
    tag "$sample"
    label 'process_medium'
    publishDir "${params.outdir}/bam", mode: 'copy'

    conda "bioconda::samtools=1.20"
    container "quay.io/biocontainers/samtools:1.20--h50ea8bc_0"

    input:
    tuple val(sample), path(sam)

    output:
    tuple val(sample), path("${sample}.sorted.bam"), emit: bam
    path "${sample}.sorted.bam.bai",                 emit: bai

    script:
    """
    samtools view -bS ${sam} | samtools sort -@ ${task.cpus} -o ${sample}.sorted.bam
    samtools index ${sample}.sorted.bam
    """

    stub:
    """
    touch ${sample}.sorted.bam ${sample}.sorted.bam.bai
    """
}
