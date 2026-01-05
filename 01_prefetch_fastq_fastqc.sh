#!/usr/bin/env bash
set -euo pipefail

SRRS=(SRR554397 SRR554398 SRR554401 SRR554402)

mkdir -p ~/RNAseq_DEseq/sra ~/RNAseq_deq/fastq || true
mkdir -p ~/RNAseq_DEseq/fastq
cd ~/RNAseq_DEseq/sra

for s in "${SRRS[@]}"; do
  echo "Prefetching $s"
  prefetch "$s"
done

cd ../fastq

for s in "${SRRS[@]}"; do
  echo "Dumping FASTQ for $s"
  fastq-dump --split-files "../sra/$s"
done

echo "Running FastQC on generated FASTQ files"
fastqc *.fastq || true
