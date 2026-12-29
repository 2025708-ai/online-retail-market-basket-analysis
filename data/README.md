# Data dictionary

## Online Retail.xlsx — NOT included in this repo

Transaction lines from a UK-based online retailer, 1 December 2010 – 9 December 2011.
The file is 23.8 MB, so it is omitted to keep the repo light. To re-run the notebooks,
obtain the Online Retail dataset (the schema below matches the well-known UCI Online
Retail dataset) and save it as `data/Online Retail.xlsx`.

541,909 rows × 9 columns as loaded in the notebook:

- `InvoiceNo` — invoice number; values containing `C` are cancellations (removed in the ECLAT notebook, leaving 532,621 rows)
- `StockCode` — product code
- `Description` — product name, e.g. `WHITE HANGING HEART T-LIGHT HOLDER` (used as the basket item)
- `Quantity` — units on the line; binarised to bought/not-bought for basket mining
- `InvoiceDate` — invoice timestamp
- `UnitPrice` — price per unit
- `CustomerID` — customer identifier (not used in the analysis)
- `Country` — customer country; baskets are built per country (Spain: 90 invoices; Germany also analysed)
- `lower` — lower-cased description helper column present in the course copy of the file

## frequent_itemsets.csv — included

Saved output of the algorithm-comparison work at `min_support = 0.01` over all
countries: 242 frequent itemsets.

- `support` — share of invoices containing the itemset (top item: 0.094)
- `itemsets` — the itemset, stored as a Python `frozenset({...})` string

## Notes

- No personal data beyond the dataset's own `CustomerID` codes is contained in these files, and customer IDs are not used or republished in the analysis outputs beyond the raw data preview in the notebook.
- `POSTAGE` lines are removed from baskets before mining, as postage is not a product.
