-- nlq_smoke_tests.sql: foodservice_sales_margin (BigQuery Standard SQL)
-- One banner per NLQ (NLQ 1 to NLQ 6) plus one golden check. The NLQs are RECONSTRUCTED: the SML repo's
-- context/ folder (use_case.md, original nlq_smoke_tests.sql) is not in the repo, so the questions were rebuilt
-- from the model's metrics, hierarchies and the README's "NLQ coverage" table (README items 1, 2, 3, 4, 5 and 9;
-- README items 6, 7 and 8 are not covered). The repo owner should confirm or replace the wording.
-- Each query is the SQL a semantic layer should generate for the question, written against the RAW tables and
-- following the SML metric definitions exactly:
--   Net Sales    = SUM(gross_sales_amount - discount_amount - return_amount)
--   Gross Profit = SUM(gross_sales_amount - discount_amount - return_amount - cogs_amount)
--   Cases Sold   = SUM(cases_shipped - cases_returned)
--   Gross Profit % = Gross Profit / Net Sales, a ratio of sums at the query grain (never an average of lines).
-- The model reaches Organization from fact_sales.site_id -> dim_site.opco_id -> dim_operating_company (not from
-- fact_sales.opco_id), and the plan fact joins at operating company x category x plan_month_key. The queries
-- follow the same paths. Region is keyed (business_segment, region): the same region name exists in more than
-- one business segment.
--
-- Names: LITERAL fully-qualified names, `atscale-sales-demo.foodservice_sales_margin_demo.<table>`, as provided by
-- the SE. Paste into the BigQuery console or run: bq query --use_legacy_sql=false < nlq_smoke_tests.sql
--
-- EXECUTED 2026-11-28 against BigQuery (read-only, one statement at a time): 8 of 8 statements returned rows,
-- and every checkable result matches its Expect: line. Every
-- Expect: line comes from the deployed AtScale model on demo2 (catalog sales_margin_analytics_catalog_main, model
-- sales_margin_analytics), queried through the AtScale MCP on 2026-11-26. Compare each result with its Expect:
-- line and report any difference.
--
-- Time: fiscal year July-June, named by its ending year (FY2026 = 2025-07-01 .. 2026-06-30). The data covers
-- FY2024-FY2026 (2023-07-01 .. 2026-06-30), so "this year" / "current" = FY2026 and "last year" = FY2025.
-- "Second half" (H2) = fiscal quarters 3 and 4 = 2026-01-01 .. 2026-06-30.

-- ============================================================
-- GOLDEN CHECK: FY2026 totals (the model README's golden numbers).
-- Expect: AtScale demo2 model, 2026-11-26: Net Sales 308,801,518.87; Gross Profit 54,914,349.40;
--         Gross Profit % 17.78% (0.177830568); Cases Sold 4,216,413. Matches the README golden check exactly.
--         FY2025: 294,208,155.01 / 55,549,958.90 / 18.88% / 4,102,841. FY2024: 278,942,490.49 / 52,332,322.44 /
--         18.76% / 3,955,550.
-- ============================================================
SELECT
  d.fiscal_year_label,
  SUM(f.gross_sales_amount - f.discount_amount - f.return_amount)                    AS net_sales,
  SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount)    AS gross_profit,
  SAFE_DIVIDE(SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount),
              SUM(f.gross_sales_amount - f.discount_amount - f.return_amount))       AS gross_profit_pct,
  SUM(f.cases_shipped - f.cases_returned)                                            AS cases_sold
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
GROUP BY d.fiscal_year_label
ORDER BY d.fiscal_year_label;

-- ============================================================
-- NLQ 1: "What were Net Sales, Gross Profit and Gross Profit % by operating company in FY2026?"
-- (reconstructed; README NLQ coverage item 1)
-- Metrics: Net Sales, Gross Profit, Gross Profit % (ratio of sums). Organization via dim_site.
-- Time: FY2026 = 2025-07-01 .. 2026-06-30.
-- Expect: AtScale demo2 model, 2026-11-26: 23 operating companies summing to the golden FY2026 totals. Largest
--         by Net Sales: OpCo code 002 (Northeast) 19,738,180.94 at 18.93% GP. The three chain-distribution
--         segment OpCos (codes 201, 202, 203) run at 7.67%-7.79% GP, against 17.47%-19.63% for every other OpCo;
--         lowest outside that segment: OpCo 010 (Southwest) 17.47%.
-- ============================================================
SELECT
  o.business_segment,
  o.opco_code,
  o.opco_name,
  SUM(f.gross_sales_amount - f.discount_amount - f.return_amount)                    AS net_sales,
  SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount)    AS gross_profit,
  SAFE_DIVIDE(SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount),
              SUM(f.gross_sales_amount - f.discount_amount - f.return_amount))       AS gross_profit_pct
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` s ON s.site_id = f.site_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = s.opco_id
WHERE d.fiscal_year = 2026
GROUP BY o.business_segment, o.opco_code, o.opco_name
ORDER BY net_sales DESC;

-- ============================================================
-- NLQ 2: "How did Gross Profit % for protein categories in FY2026 compare with FY2025?"
-- (reconstructed; README NLQ coverage item 2)
-- Metrics: Gross Profit %, Gross Profit % Prior Year, Gross Profit % Change vs PY (percentage points).
-- Protein = dim_category.is_protein (Meat, Seafood, Poultry). Time: FY2026 vs FY2025.
-- Expect: AtScale demo2 model, 2026-11-26: Protein 15.33% in FY2026 vs 17.62% in FY2025 (-2.29 pts);
--         Non-Protein 19.90% vs 19.96% (-0.06 pts). By category: Poultry 14.14% vs 16.45% (-2.31 pts),
--         Meat 15.23% vs 17.52% (-2.29 pts), Seafood 17.28% vs 19.56% (-2.28 pts); every non-protein
--         category moved by less than 0.14 pts.
-- ============================================================
SELECT
  CASE WHEN c.is_protein THEN 'Protein' ELSE 'Non-Protein' END                       AS protein_flag,
  c.category_name,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_fy2026,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_fy2025
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_product` p ON p.product_id = f.product_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_category` c ON c.category_id = p.category_id
WHERE d.fiscal_year IN (2025, 2026)
GROUP BY protein_flag, c.category_name
ORDER BY protein_flag DESC, c.category_name;
-- For the Protein / Non-Protein totals, drop c.category_name from the SELECT and GROUP BY.

-- ============================================================
-- NLQ 3: "What share of cases sold is private label, and how does its Gross Profit % compare with national
--         brands, by fiscal year?"
-- (reconstructed; README NLQ coverage item 3)
-- Metrics: Cases Sold, share of total Cases Sold (client-side percent of total; the model has no share calc),
--          Gross Profit %. Private label = dim_product.brand_type <> 'National Brand' (the house-brand value).
-- Expect: AtScale demo2 model, 2026-11-26: private-label cases 1,209,638 of 3,955,550 in FY2024 (30.6%),
--         1,344,073 of 4,102,841 in FY2025 (32.8%), 1,467,440 of 4,216,413 in FY2026 (34.8%).
--         FY2026 Gross Profit %: private label 23.08%, national brand 15.02%.
-- ============================================================
SELECT
  d.fiscal_year_label,
  p.brand_type,
  SUM(f.cases_shipped - f.cases_returned)                                            AS cases_sold,
  SAFE_DIVIDE(SUM(f.cases_shipped - f.cases_returned),
              SUM(SUM(f.cases_shipped - f.cases_returned)) OVER (PARTITION BY d.fiscal_year_label)) AS case_share,
  SAFE_DIVIDE(SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount),
              SUM(f.gross_sales_amount - f.discount_amount - f.return_amount))       AS gross_profit_pct
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_product` p ON p.product_id = f.product_id
GROUP BY d.fiscal_year_label, p.brand_type
ORDER BY d.fiscal_year_label, p.brand_type;

-- ============================================================
-- NLQ 4: "How do Local and National customers compare on Gross Profit % and Net Sales per case in each
--         business segment in FY2026?"
-- (reconstructed; README NLQ coverage item 4)
-- Metrics: Gross Profit %, Net Sales per Case = Net Sales / Cases Sold (ratio of sums).
-- Expect: AtScale demo2 model, 2026-11-26 (FY2026):
--         U.S. Foodservice      Local 23.74% GP, $78.60/case; National 12.23% GP, $67.70/case
--         International        Local 24.02% GP, $78.77/case; National 12.05% GP, $68.07/case
--         chain-distribution segment: National only, 7.73% GP, $70.37/case.
-- ============================================================
SELECT
  o.business_segment,
  cu.customer_type,
  SAFE_DIVIDE(SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount),
              SUM(f.gross_sales_amount - f.discount_amount - f.return_amount))       AS gross_profit_pct,
  SAFE_DIVIDE(SUM(f.gross_sales_amount - f.discount_amount - f.return_amount),
              SUM(f.cases_shipped - f.cases_returned))                               AS net_sales_per_case
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` s ON s.site_id = f.site_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = s.opco_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_customer` cu ON cu.customer_id = f.customer_id
WHERE d.fiscal_year = 2026
GROUP BY o.business_segment, cu.customer_type
ORDER BY o.business_segment, cu.customer_type;

-- ============================================================
-- NLQ 5: "Which region had the largest Gross Profit % decline in the second half of FY2026 versus the same
--         period of FY2025, and which operating company and customer type drove it?"
-- (reconstructed; README NLQ coverage item 5)
-- Metrics: Gross Profit % for fiscal quarters 3-4 of FY2026 and FY2025 (2026-01-01..2026-06-30 vs
--          2025-01-01..2025-06-30); change in percentage points.
-- MODEL NOTE: on demo2 the prior-year calcs (Gross Profit % Prior Year, GP % Change vs PY, Net Sales Prior
-- Year) fail at Fiscal Quarter and Fiscal Period ("No matching signature for operator = for argument types:
-- INT64, STRING"), so the Expect values were taken from plain Gross Profit % per fiscal year, filtered to
-- Fiscal Quarter Number 3 and 4.
-- Expect: AtScale demo2 model, 2026-11-26: U.S. Foodservice / Southwest 20.31% -> 16.95% (-3.36 pts), the
--         largest decline (every other region -0.85 to -1.37 pts). Inside Southwest, OpCo 010 Local customers
--         fell from 24.98% to 17.27% (-7.71 pts); OpCo 010 National 13.42% -> 12.33%; OpCo 011 Local
--         25.19% -> 21.46%; OpCo 012 Local 25.11% -> 23.83%.
-- ============================================================
SELECT
  o.business_segment,
  o.region,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_h2_fy2026,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_h2_fy2025
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` s ON s.site_id = f.site_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = s.opco_id
WHERE d.fiscal_year IN (2025, 2026) AND d.fiscal_quarter IN (3, 4)
GROUP BY o.business_segment, o.region
ORDER BY gp_pct_h2_fy2026 - gp_pct_h2_fy2025;

-- NLQ 5 drill: operating company x customer type inside the Southwest region.
SELECT
  o.opco_code,
  cu.customer_type,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2026, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_h2_fy2026,
  SAFE_DIVIDE(SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount, 0)),
              SUM(IF(d.fiscal_year = 2025, f.gross_sales_amount - f.discount_amount - f.return_amount, 0))) AS gp_pct_h2_fy2025
FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` s ON s.site_id = f.site_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = s.opco_id
JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_customer` cu ON cu.customer_id = f.customer_id
WHERE d.fiscal_year IN (2025, 2026) AND d.fiscal_quarter IN (3, 4) AND o.region = 'Southwest'
GROUP BY o.opco_code, cu.customer_type
ORDER BY o.opco_code, cu.customer_type;

-- ============================================================
-- NLQ 6: "How did Net Sales and Gross Profit compare with plan by region in the second half of FY2026?"
-- (reconstructed; README NLQ coverage item 9)
-- Metrics: Net Sales vs Plan % = (Net Sales - Net Sales Plan) / Net Sales Plan; Gross Profit vs Plan % likewise.
-- Plan is at operating company x category x fiscal period, so compare at region grain or above. Actuals are
-- aggregated to region separately from plan, then joined, so neither side is fanned out.
-- Time: FY2026 fiscal quarters 3-4 = 2026-01-01 .. 2026-06-30.
-- Expect: AtScale demo2 model, 2026-11-26: Gross Profit is below plan in 9 of 10 regions. Worst: U.S. Foodservice
--         / Southwest Net Sales +3.12% vs plan (23,474,881.64 vs 22,763,569.72) but Gross Profit -14.76%
--         (3,979,438.07 vs 4,668,740.28); then International / Canada NS -4.10%, GP -9.38%. Only the
--         chain-distribution segment's West region beats GP plan (+0.71%, NS +14.52%).
-- ============================================================
WITH actual AS (
  SELECT o.business_segment, o.region,
         SUM(f.gross_sales_amount - f.discount_amount - f.return_amount)                 AS net_sales,
         SUM(f.gross_sales_amount - f.discount_amount - f.return_amount - f.cogs_amount) AS gross_profit
  FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` f
  JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = f.invoice_date_key
  JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` s ON s.site_id = f.site_id
  JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = s.opco_id
  WHERE d.fiscal_year = 2026 AND d.fiscal_quarter IN (3, 4)
  GROUP BY o.business_segment, o.region
), plan AS (
  SELECT o.business_segment, o.region,
         SUM(p.net_sales_plan)    AS net_sales_plan,
         SUM(p.gross_profit_plan) AS gross_profit_plan
  FROM `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales_plan` p
  JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` d ON d.date_key = p.plan_month_key
  JOIN `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` o ON o.opco_id = p.opco_id
  WHERE d.fiscal_year = 2026 AND d.fiscal_quarter IN (3, 4)
  GROUP BY o.business_segment, o.region
)
SELECT a.business_segment, a.region,
       a.net_sales, p.net_sales_plan,
       SAFE_DIVIDE(a.net_sales - p.net_sales_plan, p.net_sales_plan)          AS net_sales_vs_plan_pct,
       a.gross_profit, p.gross_profit_plan,
       SAFE_DIVIDE(a.gross_profit - p.gross_profit_plan, p.gross_profit_plan) AS gross_profit_vs_plan_pct
FROM actual a
JOIN plan p USING (business_segment, region)
ORDER BY gross_profit_vs_plan_pct;
