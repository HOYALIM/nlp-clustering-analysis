# Methodology Notes

## Dataset & Preprocessing

### Dataset Description

**Source**:  
Speeches delivered by national ministers during meetings of the **Council of the European Union** (EU Council).

Dataset originates from:
> *"Government Rhetoric and the Representation of Public Opinion in International Negotiations"*  
> Wratil et al., 2023

**Content**:
- **3,631** negotiation speeches (documents)
- Spoken during legislative and policy deliberations
- English transcripts generated using automatic speech recognition

**Metadata Included**:
Each speech includes:
- **country** (origin government)
- **minister identity**
- **date**
- **meeting type**
- **political orientation** (Europhile / Euroskeptic)
- **topic category**
- **speech text**

These metadata fields enable linking linguistic content to political behavior.

---

## Preprocessing Steps (NLP Pipeline)

Preprocessing is performed using **R + quanteda**.

The pipeline is designed for "comparing language patterns" rather than "predicting outcomes," which influences design decisions (e.g., no stemming).

---

### Step 1. Load Data

```r
load("corpus_final.RData")
corp_eu <- council_all_nopres
```

- Already cleaned to remove long presidential statements
- Ready-to-use quanteda corpus object

---

### Step 2. Tokenization

- Removed punctuation
- Removed numbers
- Converted text to tokens

```r
toks_eu <- tokens(corp_eu,
                  remove_punct = TRUE,
                  remove_numbers = TRUE)
```

---

### Step 3. Stopword Removal

- Removed English stopwords (e.g., *the, and, of, with*)
- **Stemming intentionally skipped**

**Rationale**:
- EU negotiation vocabulary is policy-specific
- Words like *directive* vs *direction* or *compromise* vs *compromising* have meaningful differences
- Stemming would collapse important semantic distinctions

```r
toks_eu <- tokens_select(toks_eu,
                         pattern = stopwords("en"),
                         selection = "remove")
```

---

### Step 4. Create DFM (Document-Feature Matrix)

A sparse matrix:
- **Rows = documents (3,631)**
- **Columns = words**

```r
dfm_eu <- dfm(toks_eu)
```

---

### Step 5. Feature Trimming

To reduce noise, include only words appearing in **≥5% of documents**:

**Benefits**:
- Avoids extremely rare words
- Keeps policy-relevant vocabulary
- Makes clustering more stable

**Result**:
- Final feature count: **389 words**

```r
dfm_eu_trim <- dfm_trim(dfm_eu,
                        min_docfreq = 0.05,
                        docfreq_type = "prop")
```

---

### Step 6. TF-IDF Weighting (for Clustering)

- TF-IDF highlights distinctive words per document
- Prevents common words from overwhelming clustering

```r
dfm_eu_tfidf <- dfm_tfidf(dfm_eu_trim)
```

---

## Why This Preprocessing Matters

### ✔ Removes Noise
- Filler words → gone
- Numeric IDs → gone
- Boilerplate language removed by trimming

### ✔ Preserves Meaningful Political Vocabulary
- No stemming ensures:
  - *directive* ≠ *direction*
  - *compromise* retains exact form used in legislative jargon

### ✔ Enhances Unsupervised Learning
- TF-IDF emphasizes features that differentiate negotiation styles
- Trimming reduces sparsity → more coherent clusters

---

## Final Preprocessed Dataset Structure

| Component | Description |
|-----------|-------------|
| 3,631 documents | Negotiation speeches |
| 389 features | Words appearing in ≥5% of speeches |
| TF-IDF matrix | Input for K-means clustering |
| Metadata | Country, minister, Euroskeptic/Europhile flags, etc. |

---

## K-means Clustering Design

### Parameters
- **K = 25** clusters
- **nstart = 50** — multiple random initializations for stability
- **Distance metric**: Euclidean (on TF-IDF vectors)

### Cluster Interpretation
Clusters are interpreted by examining:
1. **Top 15 terms** per cluster (by cluster center weights)
2. **Presence of policy keywords** (e.g., "compromise", "directive", "presidency")
3. **Document metadata** (political orientation, country)

### Political Analysis
For each cluster:
- Calculate proportion of documents from **Euroskeptic governments**
- Compare to overall dataset proportion
- Identify clusters with **compromise-oriented language**

**Key Finding**:
Compromise clusters have **lower** Euroskeptic representation than the overall dataset, suggesting Europhile governments use more consensus-building rhetoric.

---

## LDA Topic Modeling

### Why LDA?
- Demonstrates **generalizability** of the text-as-data pipeline
- Applied to US State of the Union speeches as a comparative corpus

### Parameters
- **K = 10** topics
- **Seed = 161** (reproducibility)

### Topic Extraction
- 10 most probable words per topic
- Manual interpretation based on term co-occurrence

### Interpretability
Topics align with known political themes:
- Foreign policy & war
- Governance & institutions
- Economy & labor
- National identity

This validates that the preprocessing and modeling approach works across different political contexts.

---

## Software & Packages

### R Version
R 4.0 or higher

### Required Packages
```r
install.packages(c(
  "tidyverse",        # data manipulation
  "quanteda",         # text analysis
  "quanteda.textplots", # visualization
  "topicmodels"       # LDA
))
```

---

## Reproducibility Notes

### Random Seeds
All stochastic processes use `set.seed(161)`:
- K-means initialization
- LDA topic extraction

### Data Availability
- `corpus_final.RData`: Available upon request (contact authors of Wratil et al., 2023)
- `SOTU_WithText.csv`: Publicly available

### Computational Requirements
- **RAM**: 4GB minimum (8GB recommended)
- **Runtime**: ~5 minutes on a modern laptop (for full pipeline)

---

## Future Extensions

Possible improvements:
1. **Optimal K selection**: Elbow method, silhouette analysis
2. **Hierarchical clustering**: Compare to K-means results
3. **Sentiment analysis**: Beyond compromise detection
4. **Temporal analysis**: How rhetoric changes over time
5. **Network analysis**: Co-occurrence of terms across speeches

---

## References

Wratil, C., Bailer, S., Gessler, T., Glavaš, G., & Groll, T. (2023). *Government Rhetoric and the Representation of Public Opinion in International Negotiations*. Working Paper.

Benoit, K., Watanabe, K., Wang, H., Nulty, P., Obeng, A., Müller, S., & Matsuo, A. (2018). quanteda: An R package for the quantitative analysis of textual data. *Journal of Open Source Software*, 3(30), 774.

Blei, D. M., Ng, A. Y., & Jordan, M. I. (2003). Latent Dirichlet allocation. *Journal of Machine Learning Research*, 3, 993-1022.
