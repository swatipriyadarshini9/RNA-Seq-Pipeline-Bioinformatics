#!/usr/bin/env bash
set -euo pipefail

SRRS=(SRR554397 SRR554398 SRR554401 SRR554402)
INDEX=reference/human_index

for s in "${SRRS[@]}"; do
  echo "Aligning ${s}_trimmed.fastq"
  hisat2 -p 8 -x "$INDEX" -U "${s}_trimmed.fastq" -S "${s}.sam"
done
