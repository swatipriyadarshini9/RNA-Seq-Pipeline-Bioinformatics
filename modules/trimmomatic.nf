// Step 02: adapter / quality trimming with Trimmomatic (single-end)
process TRIMMOMATIC {
    tag "$sample"
    label 'process_medium'
    publishDir "${params.outdir}/trimmed", mode: 'copy'

    conda "bioconda::trimmomatic=0.39"
    container "quay.io/biocontainers/trimmomatic:0.39--hdfd78af_2"

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("${sample}_trimmed.fastq.gz"), emit: trimmed

    script:
    // Adapter FASTA files ship inside the container's share directory.
    """
    adapter_dir=\$(dirname \$(readlink -f \$(which trimmomatic)))/../share/trimmomatic*/adapters
    adapter=\$(ls \${adapter_dir}/${params.adapters}.fa 2>/dev/null | head -n1)

    trimmomatic SE -threads ${task.cpus} -phred33 \\
        ${reads} \\
        ${sample}_trimmed.fastq.gz \\
        ILLUMINACLIP:\${adapter}:2:30:10 \\
        ${params.trimmomatic_args}
    """

    stub:
    """
    echo "stub trimmed ${sample}" | gzip > ${sample}_trimmed.fastq.gz
    """
}
