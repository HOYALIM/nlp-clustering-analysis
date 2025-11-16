############################################################
# 03_clustering_kmeans.R
# EU Council Negotiation Speech Analysis
# K-means clustering with TF-IDF weighting
############################################################

library(tidyverse)
library(quanteda)

# Set working directory
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  script_path <- rstudioapi::getActiveDocumentContext()$path
  if (nzchar(script_path)) {
    setwd(dirname(dirname(script_path)))
  }
}

cat("Working directory:", getwd(), "\n\n")

# Load preprocessed data
cat("Loading preprocessed data...\n")
dfm_eu_trim <- readRDS("data/processed/dfm_eu_trim.rds")
corp_eu <- readRDS("data/processed/corp_eu.rds")

cat("Documents:", ndoc(dfm_eu_trim), "\n")
cat("Features:", nfeat(dfm_eu_trim), "\n\n")

# Apply TF-IDF weighting
cat("Applying TF-IDF weighting...\n")
dfm_eu_tfidf <- dfm_tfidf(dfm_eu_trim)

# Save TF-IDF matrix
saveRDS(dfm_eu_tfidf, "data/processed/dfm_eu_tfidf.rds")

# Convert to matrix for k-means
cat("Converting DFM to matrix...\n")
mat_tfidf <- as.matrix(dfm_eu_tfidf)

# Run k-means clustering
cat("Running k-means clustering (K=25)...\n")
set.seed(161)
K <- 25

km_res <- kmeans(
  x       = mat_tfidf,
  centers = K,
  nstart  = 50
)

cat("✓ Clustering complete\n\n")

# Function to get top terms per cluster
get_top_terms_per_cluster <- function(km_object, feature_names, top_n = 10) {
  centers <- km_object$centers
  lapply(seq_len(nrow(centers)), function(k) {
    idx <- order(centers[k, ], decreasing = TRUE)[seq_len(top_n)]
    feature_names[idx]
  })
}

# Extract top terms
feature_names <- colnames(mat_tfidf)
top_terms_list <- get_top_terms_per_cluster(
  km_object     = km_res,
  feature_names = feature_names,
  top_n         = 15
)

# Find compromise clusters
cat("=== Identifying Compromise Clusters ===\n")
compromise_clusters <- which(
  sapply(top_terms_list, function(terms) "compromise" %in% terms)
)

cat("Compromise-related clusters:", compromise_clusters, "\n\n")

# Display top terms for compromise clusters
cat("=== Top Terms in Compromise Clusters ===\n")
for (cluster_id in compromise_clusters) {
  cat("\nCluster", cluster_id, ":\n")
  cat(paste(top_terms_list[[cluster_id]], collapse = ", "), "\n")
}

# Save all cluster top terms
all_clusters_df <- map_dfr(seq_len(K), function(k) {
  data.frame(
    cluster = k,
    rank = seq_len(15),
    term = top_terms_list[[k]]
  )
})

write.csv(
  all_clusters_df,
  "results/tables/cluster_top_terms.csv",
  row.names = FALSE
)

cat("\n✓ Cluster top terms saved to: results/tables/cluster_top_terms.csv\n\n")

# Analyze Eurosceptic proportion in compromise clusters
cat("=== Political Analysis: Eurosceptic Governments ===\n")

# Get document metadata
doc_info <- docvars(corp_eu)
doc_info$cluster <- km_res$cluster

# Filter valid cases
doc_info_valid <- doc_info %>%
  filter(!is.na(gov_eu_supporter_ches))

cat("Valid documents with political data:", nrow(doc_info_valid), "\n\n")

# Calculate proportions for compromise clusters
prop_es_in_comp <- sapply(compromise_clusters, function(k) {
  docs_k <- doc_info_valid %>% filter(cluster == k)
  mean(docs_k$gov_eu_supporter_ches == "Eurosceptic Government")
})

# Overall proportion
overall_prop_es <- mean(
  doc_info_valid$gov_eu_supporter_ches == "Eurosceptic Government"
)

# Results table
results_df <- data.frame(
  cluster = compromise_clusters,
  eurosceptic_proportion = prop_es_in_comp,
  n_documents = sapply(compromise_clusters, function(k) {
    sum(doc_info_valid$cluster == k)
  })
)

cat("Compromise Clusters - Eurosceptic Proportion:\n")
print(results_df)

cat("\nOverall Eurosceptic proportion:", round(overall_prop_es, 4), "\n")
cat("Average in compromise clusters:", round(mean(prop_es_in_comp), 4), "\n\n")

# Interpretation
diff <- overall_prop_es - mean(prop_es_in_comp)
cat("Interpretation:\n")
cat("Compromise clusters have", round(abs(diff) * 100, 1), 
    "percentage points", ifelse(diff > 0, "FEWER", "MORE"),
    "Eurosceptic speeches\n")
cat("This suggests Europhile governments use more compromise-oriented language.\n\n")

# Save results
write.csv(results_df, "results/tables/cluster_eurosceptic_stats.csv", row.names = FALSE)

# Save clustering results for later use
saveRDS(km_res, "data/processed/kmeans_results.rds")
saveRDS(doc_info_valid, "data/processed/doc_info_with_clusters.rds")

cat("✓ Analysis complete!\n")
cat("  Saved: results/tables/cluster_eurosceptic_stats.csv\n")
cat("  Saved: data/processed/kmeans_results.rds\n")
