// Step 03: download the reference genome and build a HISAT2 index
process BUILD_INDEX {
    tag "hisat2-build"
    label 'process_high'
    label 'process_high_memory'
    publishDir "${params.outdir}/reference", mode: 'copy'

    conda "bioconda::hisat2=2.2.1"
    container "quay.io/biocontainers/hisat2:2.2.1--h503566f_8"

    input:
    val fasta_url

    output:
    path "hisat2_index", emit: index

    script:
    """
    wget -q -O genome.fna.gz "${fasta_url}"
    gunzip -f genome.fna.gz

    mkdir -p hisat2_index
    hisat2-build -p ${task.cpus} genome.fna hisat2_index/human_index
    """

    stub:
    """
    mkdir -p hisat2_index
    touch hisat2_index/human_index.1.ht2 hisat2_index/human_index.2.ht2
    """
}
