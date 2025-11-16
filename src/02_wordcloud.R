############################################################
# 02_wordcloud.R
# EU Council Negotiation Speech Analysis
# Word frequency visualization
############################################################

library(quanteda)
library(quanteda.textplots)

# Set working directory
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  script_path <- rstudioapi::getActiveDocumentContext()$path
  if (nzchar(script_path)) {
    setwd(dirname(dirname(script_path)))
  }
}

cat("Working directory:", getwd(), "\n\n")

# Load preprocessed data
cat("Loading preprocessed DFM...\n")
dfm_eu_trim <- readRDS("data/processed/dfm_eu_trim.rds")

cat("Documents:", ndoc(dfm_eu_trim), "\n")
cat("Features:", nfeat(dfm_eu_trim), "\n\n")

# Generate and save word cloud
cat("Generating word cloud...\n")
png("results/figures/wordcloud.png", width = 1200, height = 1200, res = 150)
textplot_wordcloud(
  dfm_eu_trim,
  max_words    = 100,
  random_order = FALSE,
  color        = c("#1f77b4", "#ff7f0e", "#2ca02c", "#d62728", "#9467bd")
)
dev.off()

cat("✓ Word cloud saved to: results/figures/wordcloud.png\n\n")

# Extract and save top features
cat("Extracting top 30 most frequent features...\n")
top_features <- topfeatures(dfm_eu_trim, n = 30)

# Save as CSV
top_features_df <- data.frame(
  term = names(top_features),
  frequency = as.numeric(top_features)
)

write.csv(
  top_features_df, 
  "results/tables/top_features.csv", 
  row.names = FALSE
)

cat("\n=== Top 30 Features ===\n")
print(top_features)

cat("\n✓ Top features saved to: results/tables/top_features.csv\n")
