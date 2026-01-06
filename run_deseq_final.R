library(DESeq2)
library(EnhancedVolcano)
library(ggpubr)
library(ggplot2)

countData = read.table("counts_refseq.txt", header=TRUE, row.names=1, skip=1)
countData = countData[, 6:ncol(countData)]
condition = factor(c("treated", "treated", "untreated", "untreated"))
colData = data.frame(row.names=colnames(countData), condition=condition)

dds = DESeqDataSetFromMatrix(countData = countData, colData = colData, design = ~ condition)
dds = DESeq(dds)

res = results(dds)
write.csv(as.data.frame(res), file="deseq_results.csv")

vsd = varianceStabilizingTransformation(dds, blind=FALSE)
pdf("pca_plot.pdf")
plotPCA(vsd, intgroup = "condition") +
  theme_minimal() +
  ggtitle("PCA: Treated vs Control")

dev.off()

if (require("EnhancedVolcano", quietly = TRUE)) {
  pdf("volcano_plot.pdf")
  print(EnhancedVolcano(res,
                        lab = rownames(res),
                        x = 'log2FoldChange',
                        y = 'padj',
                        pCutoff = 0.05,
                        FCcutoff = 1.0))
  dev.off()
} else {
  print("EnhancedVolcano not found. Results saved to CSV, but PDF not created.")
}

pdf("dispersion_plot.pdf")
plotDispEsts(dds)
dev.off()

#png("dispersion_plot.png", width = 1200, height = 1000, res = 150)
#plotDispEsts(dds)
#dev.off()

top_gene = rownames(res)[which.min(res$padj)]
gene_counts = plotCounts(dds, gene=top_gene, intgroup="condition", returnData=TRUE)

pdf("top_gene_boxplot.pdf")
print(ggboxplot(gene_counts, x = "condition", y = "count",
                color = "condition", palette = "jco",
                add = "jitter", 
                title = paste("Top Significant Gene:", top_gene),
                ylab = "Normalized Counts", xlab = "Group") +
        stat_compare_means(method = "t.test"))
dev.off()

summary(res)

