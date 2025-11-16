############################################################
# 01_preprocessing.R
# EU Council Negotiation Speech Analysis
# Data preprocessing and feature extraction
############################################################

# Load required packages
library(tidyverse)
library(quanteda)
library(quanteda.textplots)

# Set working directory to project root
# Adjust this path based on where you cloned the repository
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  script_path <- rstudioapi::getActiveDocumentContext()$path
  if (nzchar(script_path)) {
    setwd(dirname(dirname(script_path)))  # go up to project root
  }
}

cat("Working directory:", getwd(), "\n")

# Load the corpus data
cat("Loading corpus_final.RData...\n")
load("data/raw/corpus_final.RData")

# Check what object was loaded
cat("Objects loaded:", ls(), "\n")
cat("Corpus class:", class(council_all_nopres), "\n")

# Use the loaded corpus
corp_eu <- council_all_nopres

# Quick sanity checks
cat("\n=== Corpus Summary ===\n")
print(summary(corp_eu)[1:5, ])

cat("\n=== Sample Metadata (first 2 documents) ===\n")
print(docvars(corp_eu)[1:2, 1:10])

cat("\n=== Preprocessing Pipeline ===\n")

# Step 1: Tokenization
cat("1. Tokenization (removing punctuation and numbers)...\n")
toks_eu <- tokens(
  corp_eu,
  remove_punct   = TRUE,
  remove_numbers = TRUE
)

# Step 2: Remove stopwords (no stemming to preserve policy vocabulary)
cat("2. Removing English stopwords...\n")
toks_eu <- tokens_select(
  toks_eu,
  pattern   = stopwords("en"),
  selection = "remove"
)

# Step 3: Create document-feature matrix (dfm)
cat("3. Creating document-feature matrix...\n")
dfm_eu <- dfm(toks_eu)

cat("   - Documents:", ndoc(dfm_eu), "\n")
cat("   - Features (before trimming):", nfeat(dfm_eu), "\n")

# Step 4: Trim to words appearing in at least 5% of documents
cat("4. Trimming rare features (min 5% document frequency)...\n")
dfm_eu_trim <- dfm_trim(
  dfm_eu,
  min_docfreq  = 0.05,
  docfreq_type = "prop"
)

cat("   - Features (after trimming):", nfeat(dfm_eu_trim), "\n")

# Save preprocessed objects
cat("\n=== Saving Preprocessed Data ===\n")
saveRDS(dfm_eu_trim, "data/processed/dfm_eu_trim.rds")
saveRDS(corp_eu, "data/processed/corp_eu.rds")

cat("Saved:\n")
cat("  - data/processed/dfm_eu_trim.rds\n")
cat("  - data/processed/corp_eu.rds\n")

cat("\n✓ Preprocessing complete!\n")
cat("  Final dataset: ", ndoc(dfm_eu_trim), " documents × ", 
    nfeat(dfm_eu_trim), " features\n", sep = "")
