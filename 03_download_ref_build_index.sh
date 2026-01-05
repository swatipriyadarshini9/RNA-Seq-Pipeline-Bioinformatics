#!/usr/bin/env bash
set -euo pipefail

REF_DIR=reference
mkdir -p "$REF_DIR"
cd "$REF_DIR"

FNA_GZ=GCF_000001405.40_GRCh38.p14_genomic.fna.gz
FNA_URL=https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.40_GRCh38.p14/${FNA_GZ}

echo "Downloading reference fasta"
wget -nc "$FNA_URL"

if [ -f "$FNA_GZ" ]; then
  echo "Decompressing $FNA_GZ"
  gunzip -f "$FNA_GZ"
fi

FNA=${FNA_GZ%.gz}
echo "Building HISAT2 index (human_index) from $FNA"
hisat2-build "$FNA" human_index
