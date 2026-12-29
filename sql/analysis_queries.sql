-- Online Retail Market Basket Analysis
-- Example analytical SQL for the aggregations behind the notebooks.
-- Assumes Online Retail.xlsx is loaded as a table named online_retail with
-- columns: invoice_no, stock_code, description, quantity, invoice_date,
-- unit_price, customer_id, country.

-- 1. Clean transaction lines: drop cancellations and missing invoices
--    (541,909 raw rows -> 532,621 in the notebook)
SELECT *
FROM online_retail
WHERE invoice_no IS NOT NULL
  AND invoice_no NOT LIKE '%C%';

-- 2. Invoices and lines per country (basket sizes before mining)
SELECT
    country,
    COUNT(DISTINCT invoice_no) AS invoices,
    COUNT(*)                   AS transaction_lines,
    COUNT(DISTINCT description) AS distinct_products
FROM online_retail
WHERE invoice_no NOT LIKE '%C%'
GROUP BY country
ORDER BY invoices DESC;

-- 3. Single-item support: share of invoices containing each product
--    (top result in the saved itemsets: WHITE HANGING HEART T-LIGHT HOLDER, 0.094)
WITH clean AS (
    SELECT DISTINCT invoice_no, TRIM(description) AS product
    FROM online_retail
    WHERE invoice_no NOT LIKE '%C%'
      AND description IS NOT NULL
      AND TRIM(description) <> 'POSTAGE'
)
SELECT
    product,
    COUNT(*) AS invoices_with_product,
    ROUND(COUNT(*) * 1.0 / (SELECT COUNT(DISTINCT invoice_no) FROM clean), 4) AS support
FROM clean
GROUP BY product
HAVING COUNT(*) * 1.0 / (SELECT COUNT(DISTINCT invoice_no) FROM clean) >= 0.01
ORDER BY support DESC;

-- 4. Pair co-occurrence with support, confidence and lift
--    (self-join of the invoice x product basket)
WITH clean AS (
    SELECT DISTINCT invoice_no, TRIM(description) AS product
    FROM online_retail
    WHERE invoice_no NOT LIKE '%C%'
      AND description IS NOT NULL
      AND TRIM(description) <> 'POSTAGE'
),
totals AS (
    SELECT COUNT(DISTINCT invoice_no) AS n_invoices FROM clean
),
item_counts AS (
    SELECT product, COUNT(*) AS n FROM clean GROUP BY product
),
pairs AS (
    SELECT a.product AS antecedent, b.product AS consequent, COUNT(*) AS n_together
    FROM clean a
    JOIN clean b
      ON a.invoice_no = b.invoice_no
     AND a.product < b.product
    GROUP BY a.product, b.product
)
SELECT
    p.antecedent,
    p.consequent,
    p.n_together,
    ROUND(p.n_together * 1.0 / t.n_invoices, 4)              AS support,
    ROUND(p.n_together * 1.0 / ia.n, 4)                      AS confidence_a_to_b,
    ROUND((p.n_together * 1.0 / ia.n) / (ib.n * 1.0 / t.n_invoices), 2) AS lift
FROM pairs p
JOIN item_counts ia ON ia.product = p.antecedent
JOIN item_counts ib ON ib.product = p.consequent
CROSS JOIN totals t
WHERE p.n_together * 1.0 / t.n_invoices >= 0.01
ORDER BY lift DESC, support DESC
LIMIT 25;

-- 5. One country's basket, Spain example (90 invoices x 1,103 products)
SELECT
    invoice_no,
    description AS product,
    SUM(quantity) AS units,
    CASE WHEN SUM(quantity) > 0 THEN 1 ELSE 0 END AS bought
FROM online_retail
WHERE country = 'Spain'
  AND invoice_no NOT LIKE '%C%'
  AND TRIM(description) <> 'POSTAGE'
GROUP BY invoice_no, description
ORDER BY invoice_no, product;

-- 6. Revenue context the basket rules ignore: top products by revenue
SELECT
    TRIM(description) AS product,
    SUM(quantity) AS units_sold,
    ROUND(SUM(quantity * unit_price), 2) AS revenue
FROM online_retail
WHERE invoice_no NOT LIKE '%C%'
  AND quantity > 0
GROUP BY TRIM(description)
ORDER BY revenue DESC
LIMIT 20;
