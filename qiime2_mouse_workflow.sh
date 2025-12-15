  STEP 1: DOWNLOAD SRR FILES

for srr in SRRXXXXXXX SRRYYYYYYY
do
    prefetch $srr
done


  STEP 2: CONVERT .sra → .fastq

for srr in SRRXXXXXXX SRRYYYYYYY
do
    fasterq-dump $srr --split-files
done


 STEP 3: RUN FASTQC (RAW FILES)

mkdir -p fastqc_raw
fastqc *.fastq -o fastqc_raw


  STEP 4: MULTIQC (RAW)

multiqc fastqc_raw -o multiqc_raw


 STEP 5: TRIMMOMATIC

mkdir -p trimmed

for sample in *_1.fastq
do
    base=$(basename $sample _1.fastq)

    trimmomatic PE \
    ${base}_1.fastq ${base}_2.fastq \
    trimmed/${base}_1_paired.fq.gz trimmed/${base}_1_unpaired.fq.gz \
    trimmed/${base}_2_paired.fq.gz trimmed/${base}_2_unpaired.fq.gz \
    LEADING:3 TRAILING:3 SLIDINGWINDOW:4:20 MINLEN:36
done


  STEP 6: FASTQC (TRIMMED)

mkdir -p fastqc_trimmed
fastqc trimmed/*paired.fq.gz -o fastqc_trimmed


  STEP 7: MULTIQC (TRIMMED)

multiqc fastqc_trimmed -o multiqc_trimmed


  STEP 8: IMPORT INTO QIIME2

qiime tools import \
  --type 'SampleData[PairedEndSequencesWithQuality]' \
  --input-path manifest_v2.tsv \
  --output-path demux-paired-end.qza \
  --input-format PairedEndFastqManifestPhred33V2


  STEP 9: VIEW IMPORT SUMMARY

qiime demux summarize \
  --i-data demux-paired-end.qza \
  --o-visualization demux-summary.qzv


  STEP 10: DADA2

qiime dada2 denoise-paired \
  --i-demultiplexed-seqs demux-paired-end.qza \
  --p-trunc-len-f 250 \
  --p-trunc-len-r 200 \
  --p-trim-left-f 10 \
  --p-trim-left-r 10 \
  --o-table table.qza \
  --o-representative-sequences rep-seqs.qza \
  --o-denoising-stats denoise-stats.qza

qiime feature-table summarize \
  --i-table table.qza \
  --o-visualization table-summary.qzv

qiime feature-table tabulate-seqs \
  --i-data rep-seqs.qza \
  --o-visualization rep-seqs-summary.qzv

qiime metadata tabulate \
  --m-input-file denoise-stats.qza \
  --o-visualization denoise-stats.qza

  STEP 11: TAXONOMY (SILVA)

qiime feature-classifier classify-sklearn \
  --i-classifier silva-138-99-nb-classifier.qza \
  --i-reads rep-seqs.qza \
  --o-classification taxonomy.qza

qiime metadata tabulate \
  --m-input-file taxonomy.qza \
  --o-visualization taxonomy.qzv


  STEP 12: TAXONOMY BARPLOT

qiime taxa barplot \
  --i-table table.qza \
  --i-taxonomy taxonomy.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization taxa-barplot.qzv


  STEP 13: ALPHA DIVERSITY

qiime diversity alpha \
  --i-table table.qza \
  --p-metric shannon \
  --o-alpha-diversity alpha_shannon.qza

qiime diversity alpha \
  --i-table table.qza \
  --p-metric observed_features \
  --o-alpha-diversity alpha_observed.qza

STEP 14: BETA DIVERSITY

qiime diversity beta \
  --i-table table.qza \
  --p-metric braycurtis \
  --o-distance-matrix bray_curtis_dm.qza

qiime diversity pcoa \
  --i-distance-matrix bray_curtis_dm.qza \
  --o-pcoa bray_pcoa.qza

qiime emperor plot \
  --i-pcoa bray_pcoa.qza \
  --m-metadata-file metadata.tsv \
  --o-visualization bray_emperor.qzv


STEP 15: PERMANOVA (Bray–Curtis)

qiime diversity beta-group-significance \
  --i-distance-matrix bray_curtis_dm.qza \
  --m-metadata-file metadata.tsv \
  --m-metadata-column Group \
  --p-method permanova \
  --p-pairwise \
  --o-visualization bray_permanova.qzv


