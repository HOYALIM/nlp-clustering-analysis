# EU Council Negotiation Speech Analysis

**Text-as-Data NLP Project**

## Quick Start

```r
# Install dependencies
install.packages(c("tidyverse", "quanteda", "quanteda.textplots", "topicmodels"))

# Run complete pipeline
source("src/01_preprocessing.R")
source("src/02_wordcloud.R")
source("src/03_clustering_kmeans.R")
source("src/04_topic_modeling_LDA.R")  # optional
```

Or use the shell script:
```bash
chmod +x run_all.sh
./run_all.sh
```

## Project Structure

```
├── data/
│   ├── raw/              # Original datasets
│   └── processed/        # Intermediate outputs
├── src/                  # Analysis scripts
│   ├── 01_preprocessing.R
│   ├── 02_wordcloud.R
│   ├── 03_clustering_kmeans.R
│   └── 04_topic_modeling_LDA.R
├── results/
│   ├── figures/          # Visualizations
│   └── tables/           # Summary tables
└── docs/                 # Documentation
```

## Key Findings

- **3,631 speeches** → **389 features** after preprocessing
- **4 compromise clusters** identified via K-means (K=25)
- **Europhile governments** use more compromise language (10.3% vs 11.7% Euroskeptic)
- **10 LDA topics** extracted from SOTU speeches

## Reproduction

All analyses are fully reproducible with `set.seed(161)`.

See [README.md](README.md) for full documentation.
