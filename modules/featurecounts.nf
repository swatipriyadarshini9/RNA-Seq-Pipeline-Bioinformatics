// Step 06: gene-level quantification with featureCounts (Subread)
process FEATURECOUNTS {
    tag "featurecounts"
    label 'process_medium'
    publishDir "${params.outdir}/counts", mode: 'copy'

    conda "bioconda::subread=2.0.6"
    container "quay.io/biocontainers/subread:2.0.6--he4a0461_2"

    input:
    path bams
    val gtf_url

    output:
    path "counts.txt",         emit: counts
    path "counts.txt.summary", emit: summary

    script:
    """
    wget -q -O annotation.gtf.gz "${gtf_url}"
    gunzip -f annotation.gtf.gz

    featureCounts \\
        -T ${task.cpus} \\
        -a annotation.gtf \\
        -t ${params.feature_type} \\
        -g ${params.attribute} \\
        -o counts.txt \\
        ${bams}
    """

    stub:
    """
    printf '# Program:featureCounts\\n' > counts.txt
    printf 'Geneid\\tChr\\tStart\\tEnd\\tStrand\\tLength\\t%s\\n' "\$(echo '${bams}' | tr ' ' '\\t')" >> counts.txt
    touch counts.txt.summary
    """
}
