# Online Retail Market Basket Analysis

**Steven Caballero — Junior Data Analyst, Dublin, Ireland**

Which products are bought together in online retail transactions, and how do the three classic frequent-itemset algorithms — Apriori, FP-Growth and ECLAT — compare on the same data? This project mines association rules from 541,909 retail transaction lines, including a from-scratch ECLAT implementation, and translates the strongest rules into bundling and cross-sell actions.

A companion Streamlit app built on this dataset lives in a separate repository: [ML-Arquitecture-online-retail](https://github.com/2025708-ai/ML-Arquitecture-online-retail). This repo contains the analysis notebooks behind it; no app code is duplicated here.

## Business problem

Retailers cannot promote every product pairing. Market basket analysis finds combinations that occur together more often than chance, so a manager can:

1. Bundle or co-locate products customers already buy together.
2. Cross-sell the consequent when the antecedent is in the basket.
3. Protect margin by *not* discounting high-support products that sell well anyway, and instead attach weaker items to them.

## Data

`Online Retail.xlsx` — transaction lines from a UK-based online retailer, December 2010 to December 2011 (see [`data/README.md`](data/README.md) for the data dictionary). The file is 23.8 MB, so it is **not included in this repo**; place it in `data/` to re-run the notebooks. The saved output artefact `data/frequent_itemsets.csv` (242 frequent itemsets) is included.

| Fact (from notebook outputs) | Value |
|---|---|
| Raw rows × columns | 541,909 × 9 |
| After removing cancelled invoices (`InvoiceNo` containing `C`) and missing invoice numbers | 532,621 rows |
| Spain subset basket | 90 invoices × 1,103 products |
| Frequent itemsets saved (all countries, `min_support = 0.01`) | 242 |

## Method

Two notebooks, plus reusable code in [`src/`](src/):

- **[`notebooks/eclat-market-basket-analysis.ipynb`](notebooks/eclat-market-basket-analysis.ipynb)** — cleans the data (strips descriptions, drops cancelled/missing invoices), builds one-hot baskets per country (quantity > 0 → 1, `POSTAGE` removed), then:
  - Spain: custom vertical ECLAT (`src/eclat.py`, TID-set intersections, depth-first search) at `min_support = 0.07`, followed by mlxtend `association_rules` (lift ≥ 1).
  - Germany: mlxtend Apriori at `min_support = 0.05`, rules filtered to lift ≥ 4 and confidence ≥ 0.5.
- **[`notebooks/algorithm-comparison-apriori-fpgrowth-eclat.ipynb`](notebooks/algorithm-comparison-apriori-fpgrowth-eclat.ipynb)** — builds transactions for all countries with `TransactionEncoder`, and times Apriori vs FP-Growth (mlxtend) vs a second from-scratch ECLAT (`src/algorithms.py`) at `min_support = 0.01`, then interprets the frequent itemsets and defines rule-quality thresholds (support, confidence, lift, leverage, conviction).

Example analytical SQL versions of the core aggregations (support, co-occurrence pairs, country baskets) are in [`sql/analysis_queries.sql`](sql/analysis_queries.sql).

## Key findings

Results below are taken directly from the executed notebook outputs and the saved `frequent_itemsets.csv`.

**Spain (ECLAT, 90 invoices, 38 rules with lift ≥ 1):**

- Strongest rule: `POPPY'S PLAYHOUSE KITCHEN → POPPY'S PLAYHOUSE BEDROOM`, confidence **1.00**, lift **11.25**, support 7.8% — every Spanish invoice with the kitchen set also contained the bedroom set.
- `SET/10 PINK POLKADOT PARTY CANDLES ↔ SET OF 6 GIRLS CELEBRATION CANDLES`: confidence 0.86 both ways, lift **11.02**.
- `GREEN REGENCY TEACUP AND SAUCER → ROSES REGENCY TEACUP AND SAUCER`: confidence 1.00, lift 8.18. Colour variants of the same product line are repeatedly bought together (also lunch bags, plasters in tins, ribbons/ornaments).

**Germany (Apriori, filtered to lift ≥ 4, confidence ≥ 0.5 — only 3 rules pass):**

- `RED RETROSPOT CHARLOTTE BAG → WOODLAND CHARLOTTE BAG`: confidence **0.84**, lift **6.65**, support 5.9%.
- `PLASTERS IN TIN CIRCUS PARADE → PLASTERS IN TIN WOODLAND ANIMALS`: confidence 0.58, lift 4.24; the Spaceboy variant gives confidence 0.57, lift 4.15.

**All countries (saved frequent itemsets, `min_support = 0.01`):**

- Most frequent single products: `WHITE HANGING HEART T-LIGHT HOLDER` (support 9.4% of invoices), `REGENCY CAKESTAND 3 TIER` (8.9%), `JUMBO BAG RED RETROSPOT` (8.7%).
- Most frequent pair: `JUMBO BAG PINK POLKADOT + JUMBO BAG RED RETROSPOT` (3.4%), then `GREEN + ROSES REGENCY TEACUP AND SAUCER` (3.2%) — again, design variants of one line.

## So what?

The actionable pattern is themed/variant buying, not random cross-category pairing. A retailer can bundle colour variants as sets (teacups, bags, plasters), recommend the matching variant at checkout, and avoid discounting the 9%-support hero products — instead attach a weaker themed item to them. The Germany filter shows how lift/confidence thresholds turn hundreds of candidate rules into a short list a manager can actually act on.

## Limitations

- **Small country subsets.** The Spain basket is only 90 invoices, so a confidence of 1.00 rests on 7 invoices; treat those rules as hypotheses to validate, not proven demand. Germany's filtered list is similarly small-sample.
- **Algorithm timing is not verifiable from the saved outputs.** In the comparison notebook the timing table was not retained (only runtime warnings were saved), the saved FP-Growth cell output is empty, and the final rule-generation cells were not executed. The included `frequent_itemsets.csv` is the saved artefact of that work, but the Apriori/FP-Growth/ECLAT runtime comparison should be re-run before quoting any speed ranking — so none is claimed here.
- The comparison notebook does not remove cancelled invoices or duplicate items within an invoice, unlike the ECLAT notebook; results between the two are therefore not strictly like-for-like.
- Quantities are binarised (bought / not bought), so basket value and units per order are ignored; rules say nothing about margin or causality.
- `min_support` in the custom ECLAT is converted with `int(min_support × n)`, so at 90 invoices a 0.07 threshold effectively admits itemsets with support 6/90 = 0.067.
- Data is from 2010–2011 and one retailer; assortment and behaviour will have changed.

## How to run

```bash
pip install -r requirements.txt
# place "Online Retail.xlsx" in data/ (see data/README.md)
jupyter notebook notebooks/eclat-market-basket-analysis.ipynb
jupyter notebook notebooks/algorithm-comparison-apriori-fpgrowth-eclat.ipynb
```

Notebooks read data via relative paths (`../data/…`) and import the local implementations from `../src/`.

## Tools and skills demonstrated

Python · pandas · mlxtend (Apriori, FP-Growth, association rules) · from-scratch ECLAT implementation · market basket analysis · support/confidence/lift interpretation · data cleaning · SQL · translating rules into commercial actions

## About this project

Developed during my Higher Diploma in Data Analytics for Business at CCT College Dublin, and cleaned up as a portfolio project (personal paths and course-environment cells removed; one illustrative markdown example was corrected to match the saved `frequent_itemsets.csv`). Notebook outputs are unchanged from the original runs.
