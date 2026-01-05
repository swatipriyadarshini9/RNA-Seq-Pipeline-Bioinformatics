#!/usr/bin/env bash
set -euo pipefail

# Treated and control lists
TREATED=(SRR554397 SRR554398)
CONTROL=(SRR554401 SRR554402)

for s in "${TREATED[@]}"; do
  echo "Converting and sorting $s.sam -> ${s}_treated_sorted.bam"
  samtools view -bS "${s}.sam" | samtools sort -o "${s}_treated_sorted.bam"
done

for s in "${CONTROL[@]}"; do
  echo "Converting and sorting $s.sam -> ${s}_control_sorted.bam"
  samtools view -bS "${s}.sam" | samtools sort -o "${s}_control_sorted.bam"
done
