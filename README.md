# QIIME2 Workflow for [QIIME2-based re-analysis of 16s rRNA sequences reveals gut microbiota dysbiosis in diabetic nephropathy mouse models]

This repository contains the QIIME2 scripts used for denoising (DADA2), taxonomy assignment, diversity analysis, and visualization for the analysis of 16S rRNA sequences from mouse species.

## QIIME2 Version
- QIIME2-2024.10

## Files Included
- scripts/dada2_denoising.sh
- scripts/taxonomy_assignment.sh
- metadata/sample_metadata.tsv

## How to Run
```bash
qiime dada2 denoise-paired \
  --i-demultiplexed-seqs demux.qza \
  --p-trim-left-f 0 \
  --p-trunc-len-f 240 \
  ...
