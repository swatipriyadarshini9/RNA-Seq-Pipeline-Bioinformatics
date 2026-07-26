#!/usr/bin/env Rscript
# DESeq2 differential expression for the Nextflow RNA-Seq pipeline.
#
# Usage:
#   deseq2.R <counts.txt> <samplesheet.csv> [reference_level]
#
# Inputs:
#   counts.txt        featureCounts output. Sample columns are BAM file names
#                     of the form "<sample>.sorted.bam".
#   samplesheet.csv   columns: sample,srr,condition
#   reference_level   baseline level for the condition factor (default: first seen)

suppressPackageStartupMessages({
  library(DESeq2)
  library(ggplot2)
})

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage: deseq2.R <counts.txt> <samplesheet.csv> [reference_level]")
}
counts_file  <- args[1]
samples_file <- args[2]
ref_level    <- if (length(args) >= 3) args[3] else NA

# ---- Read featureCounts matrix ----
fc <- read.table(counts_file, header = TRUE, sep = "\t",
                 comment.char = "#", check.names = FALSE)
if (ncol(fc) < 7) stop("Unexpected featureCounts format (need >= 7 columns).")

count_mat <- as.matrix(fc[, 7:ncol(fc)])
rownames(count_mat) <- fc$Geneid
mode(count_mat) <- "integer"

# BAM column names -> sample ids (strip path and ".sorted.bam")
col_samples <- basename(colnames(count_mat))
col_samples <- sub("\\.sorted\\.bam$", "", col_samples)
col_samples <- sub("\\.bam$", "", col_samples)
colnames(count_mat) <- col_samples

# ---- Read samplesheet and align to count columns ----
samples <- read.csv(samples_file, stringsAsFactors = FALSE, check.names = FALSE)
if (!all(c("sample", "condition") %in% colnames(samples))) {
  stop("Samplesheet must contain 'sample' and 'condition' columns.")
}
rownames(samples) <- samples$sample

missing <- setdiff(colnames(count_mat), rownames(samples))
if (length(missing) > 0) {
  stop("Samples in counts not found in samplesheet: ", paste(missing, collapse = ", "))
}
samples <- samples[colnames(count_mat), , drop = FALSE]

condition <- factor(samples$condition)
if (!is.na(ref_level) && ref_level %in% levels(condition)) {
  condition <- relevel(condition, ref = ref_level)
}
col_data <- data.frame(row.names = colnames(count_mat), condition = condition)

# ---- DESeq2 ----
dds <- DESeqDataSetFromMatrix(countData = count_mat,
                              colData   = col_data,
                              design    = ~ condition)
dds <- dds[rowSums(counts(dds)) >= 10, ]
dds <- DESeq(dds)

res <- results(dds)
res <- res[order(res$padj), ]
write.csv(as.data.frame(res), file = "deseq2_results.csv")

# ---- Plots ----
vsd <- tryCatch(varianceStabilizingTransformation(dds, blind = FALSE),
                error = function(e) vst(dds, blind = FALSE))

pdf("pca_plot.pdf")
print(plotPCA(vsd, intgroup = "condition") +
        theme_minimal() +
        ggtitle("PCA: samples by condition"))
dev.off()

pdf("dispersion_plot.pdf")
plotDispEsts(dds)
dev.off()

if (requireNamespace("EnhancedVolcano", quietly = TRUE)) {
  pdf("volcano_plot.pdf")
  print(EnhancedVolcano::EnhancedVolcano(res,
        lab = rownames(res), x = "log2FoldChange", y = "padj",
        pCutoff = 0.05, FCcutoff = 1.0))
  dev.off()
}

# Boxplot of the most significant gene (needs ggpubr; skip if absent)
if (requireNamespace("ggpubr", quietly = TRUE) && any(!is.na(res$padj))) {
  top_gene <- rownames(res)[which.min(res$padj)]
  gene_counts <- plotCounts(dds, gene = top_gene, intgroup = "condition",
                            returnData = TRUE)
  pdf("top_gene_boxplot.pdf")
  print(ggpubr::ggboxplot(gene_counts, x = "condition", y = "count",
        color = "condition", palette = "jco", add = "jitter",
        title = paste("Top gene:", top_gene),
        ylab = "Normalized counts", xlab = "Group") +
        ggpubr::stat_compare_means(method = "t.test"))
  dev.off()
}

summary(res)
message("DESeq2 analysis complete.")
