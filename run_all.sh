#!/bin/bash
############################################################
# run_all.sh
# Execute the complete EU Council NLP analysis pipeline
############################################################

echo "=================================="
echo "EU Council Negotiation Speech Analysis"
echo "Complete Pipeline Execution"
echo "=================================="
echo ""

# Check if Rscript is available
if ! command -v Rscript &> /dev/null; then
    echo "❌ Error: Rscript not found. Please install R."
    exit 1
fi

echo "✓ R found: $(Rscript --version 2>&1 | head -n 1)"
echo ""

# Check if data file exists
if [ ! -f "data/raw/corpus_final.RData" ]; then
    echo "❌ Error: data/raw/corpus_final.RData not found"
    echo "Please add the corpus data file to data/raw/"
    exit 1
fi

echo "✓ Data file found"
echo ""

# Run preprocessing
echo "=========================================="
echo "Step 1/4: Preprocessing"
echo "=========================================="
Rscript src/01_preprocessing.R
if [ $? -ne 0 ]; then
    echo "❌ Preprocessing failed"
    exit 1
fi
echo ""

# Generate word cloud
echo "=========================================="
echo "Step 2/4: Word Cloud Generation"
echo "=========================================="
Rscript src/02_wordcloud.R
if [ $? -ne 0 ]; then
    echo "❌ Word cloud generation failed"
    exit 1
fi
echo ""

# K-means clustering
echo "=========================================="
echo "Step 3/4: K-means Clustering & Analysis"
echo "=========================================="
Rscript src/03_clustering_kmeans.R
if [ $? -ne 0 ]; then
    echo "❌ Clustering failed"
    exit 1
fi
echo ""

# LDA topic modeling (optional)
echo "=========================================="
echo "Step 4/4: LDA Topic Modeling (Optional)"
echo "=========================================="
if [ -f "data/raw/SOTU_WithText.csv" ]; then
    Rscript src/04_topic_modeling_LDA.R
    if [ $? -ne 0 ]; then
        echo "⚠ LDA failed (non-critical)"
    fi
else
    echo "⚠ SOTU data not found, skipping LDA demo"
fi
echo ""

# Summary
echo "=========================================="
echo "✓ Pipeline Complete!"
echo "=========================================="
echo ""
echo "Results available in:"
echo "  - results/figures/wordcloud.png"
echo "  - results/tables/cluster_top_terms.csv"
echo "  - results/tables/cluster_eurosceptic_stats.csv"
echo ""
echo "To view results:"
echo "  open results/figures/wordcloud.png"
echo "  open results/tables/"
echo ""
