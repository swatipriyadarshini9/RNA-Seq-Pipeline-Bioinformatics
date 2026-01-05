#!/usr/bin/env bash
set -euo pipefail

REF_DIR=reference
GTF_GZ=GCF_000001405.40_GRCh38.p14_genomic.gtf.gz
GTF_URL=https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.40_GRCh38.p14/${GTF_GZ}

mkdir -p "$REF_DIR"
cd "$REF_DIR"

echo "Downloading GTF"
wget -nc "$GTF_URL"

if [ -f "$GTF_GZ" ]; then
  echo "Decompressing $GTF_GZ"
  gunzip -f "$GTF_GZ"
fi

GTF=${GTF_GZ%.gz}

echo "Running featureCounts"
featureCounts -a "$REF_DIR/$GTF" \
  -t exon -g gene_id \
  -o counts_refseq.txt \
  SRR554397_treated_sorted.bam SRR554398_treated_sorted.bam \
  SRR554401_control_sorted.bam SRR554402_control_sorted.bam
