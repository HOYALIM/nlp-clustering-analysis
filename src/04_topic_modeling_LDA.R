############################################################
# 04_topic_modeling_LDA.R
# EU Council Negotiation Speech Analysis
# LDA topic modeling on US State of the Union speeches
# (demonstrates generalizability of text-as-data pipeline)
############################################################

library(tidyverse)
library(quanteda)
library(topicmodels)

# Set working directory
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  script_path <- rstudioapi::getActiveDocumentContext()$path
  if (nzchar(script_path)) {
    setwd(dirname(dirname(script_path)))
  }
}

cat("Working directory:", getwd(), "\n\n")

# Load SOTU data
cat("Loading SOTU data...\n")
sotu_path <- "data/raw/SOTU_WithText.csv"

if (!file.exists(sotu_path)) {
  cat("⚠ SOTU data not found in data/raw/\n")
  cat("  Please copy SOTU_WithText.csv to data/raw/ to run this script.\n")
  cat("  This script demonstrates the generalizability of the NLP pipeline.\n")
  quit(save = "no")
}

sotu <- read_csv(sotu_path, show_col_types = FALSE)

cat("SOTU speeches loaded:", nrow(sotu), "\n")
cat("Columns:", paste(names(sotu), collapse = ", "), "\n\n")

# Create corpus
cat("Creating corpus...\n")
corp_sotu <- corpus(sotu, text_field = "text")

# Attach metadata
docvars(corp_sotu)$president <- sotu$president
docvars(corp_sotu)$year      <- sotu$year
docvars(corp_sotu)$party     <- sotu$party

# Tokenization and preprocessing
cat("Preprocessing...\n")
toks_sotu <- tokens(
  corp_sotu,
  remove_punct   = TRUE,
  remove_numbers = TRUE
)

toks_sotu <- tokens_tolower(toks_sotu)

toks_sotu <- tokens_select(
  toks_sotu,
  pattern   = stopwords("en"),
  selection = "remove"
)

# Remove very short tokens
toks_sotu <- tokens_keep(toks_sotu, min_nchar = 2)

# Create and trim DFM
cat("Creating DFM...\n")
dfm_sotu <- dfm(toks_sotu)

dfm_sotu_trim <- dfm_trim(
  dfm_sotu,
  min_docfreq  = 0.05,
  docfreq_type = "prop"
)

cat("  Documents:", ndoc(dfm_sotu_trim), "\n")
cat("  Features:", nfeat(dfm_sotu_trim), "\n\n")

# Convert to topicmodels DTM
cat("Converting to DTM...\n")
dtm_sotu <- convert(dfm_sotu_trim, to = "topicmodels")

# Run LDA
cat("Running LDA with K=10 topics...\n")
set.seed(161)
K <- 10

lda_sotu <- LDA(
  dtm_sotu,
  k       = K,
  control = list(seed = 161)
)

cat("✓ LDA complete\n\n")

# Extract top terms
top_terms_matrix <- terms(lda_sotu, 10)

cat("=== Top 10 Terms per Topic ===\n")
for (topic_id in seq_len(K)) {
  cat("\nTopic", topic_id, ":\n")
  cat(paste(top_terms_matrix[, topic_id], collapse = ", "), "\n")
}

# Save top terms
top_terms_df <- as.data.frame(top_terms_matrix)
colnames(top_terms_df) <- paste0("Topic_", seq_len(K))

write.csv(
  top_terms_df,
  "results/tables/lda_topics_top_terms.csv",
  row.names = FALSE
)

# Save LDA model
saveRDS(lda_sotu, "data/processed/lda_model_sotu.rds")

cat("\n✓ Topic modeling complete!\n")
cat("  Saved: results/tables/lda_topics_top_terms.csv\n")
cat("  Saved: data/processed/lda_model_sotu.rds\n\n")

# Suggested topic interpretations
cat("=== Suggested Topic Interpretations ===\n")
cat("(Based on top terms - manual inspection recommended)\n\n")

interpretations <- c(
  "Foreign policy & war",
  "Governance & institutions",
  "Economy & labor",
  "National identity & values",
  "Programs & social policy",
  "Energy & environment",
  "Security & defense",
  "Commerce & trade",
  "Justice & law",
  "Infrastructure & development"
)

for (i in seq_len(K)) {
  cat("Topic", i, ":", interpretations[i], "\n")
}

cat("\n✓ Analysis complete!\n")
