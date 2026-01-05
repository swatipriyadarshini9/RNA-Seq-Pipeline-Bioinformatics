library(DESeq2)
library(EnhancedVolcano)

countData = read.table("counts_refseq.txt", header=TRUE, row.names=1, skip=1)
countData = countData[, 6:ncol(countData)]
condition = factor(c("treated", "treated", "untreated", "untreated"))
colData = data.frame(row.names=colnames(countData), condition=condition)

dds = DESeqDataSetFromMatrix(countData = countData, colData = colData, design = ~ condition)
dds = DESeq(dds)

vsd = varianceStabilizingTransformation(dds, blind=FALSE)
pdf("pca_plot.pdf")
plotPCA(vsd, intgroup="condition")
dev.off()

res = results(dds)
write.csv(as.data.frame(res), file="deseq_results.csv")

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
summary(res)

