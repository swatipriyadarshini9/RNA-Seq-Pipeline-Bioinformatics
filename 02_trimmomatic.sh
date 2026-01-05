#!/usr/bin/env bash
set -euo pipefail

SRRS=(SRR554397 SRR554398 SRR554401 SRR554402)
CONDA_ENV=trimmomatic

if command -v conda >/dev/null 2>&1; then
  source "$(conda info --base)/etc/profile.d/conda.sh"
  conda activate "$CONDA_ENV" || true
fi

for s in "${SRRS[@]}"; do
  echo "Trimming $s"
  trimmomatic SE -threads 8 -phred33 \
    "${s}_1.fastq" \
    "${s}_trimmed.fastq" \
    ILLUMINACLIP:/home/swati/miniconda3/envs/trimmomatic/share/trimmomatic-0.40-0/adapters/TruSeq3-SE.fa:2:30:10 \
    LEADING:3 TRAILING:3 SLIDINGWINDOW:4:20 MINLEN:36
done
