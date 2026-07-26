// Step 07: differential expression with DESeq2 + plots
process DESEQ2 {
    tag "deseq2"
    label 'process_medium'
    publishDir "${params.outdir}/deseq2", mode: 'copy'

    conda "bioconda::bioconductor-deseq2=1.42.0 bioconda::bioconductor-enhancedvolcano=1.20.0 conda-forge::r-ggpubr=0.6.0 conda-forge::r-ggplot2=3.5.1"
    container "quay.io/biocontainers/bioconductor-deseq2:1.42.0--r43hf17093f_0"

    input:
    path counts
    path samplesheet
    path script

    output:
    path "deseq2_results.csv", emit: results
    path "*.pdf",              emit: plots,  optional: true
    path "*.png",              emit: images, optional: true

    script:
    """
    Rscript ${script} ${counts} ${samplesheet} ${params.reference_level}
    """

    stub:
    """
    echo "gene,baseMean,log2FoldChange,padj" > deseq2_results.csv
    touch pca_plot.pdf volcano_plot.pdf dispersion_plot.pdf
    """
}
