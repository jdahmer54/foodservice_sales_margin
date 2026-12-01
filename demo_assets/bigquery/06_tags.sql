-- 06_tags.sql: foodservice_sales_margin (bigquery)
-- Classification tags rendered from metadata/catalog.yaml. OPT-IN: needs tag
-- privileges. Run by hand after 05_metadata.sql.
-- Names are literal (as in 02_ddl.sql): run as-is with the warehouse CLI or a worksheet.

-- BigQuery column classification needs a policy-tag taxonomy, which is
-- project-specific. Column pii/sensitivity live in metadata/catalog.yaml and the
-- Atlan/dbt targets. Table labels below.

ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_category` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_product` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_customer` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_supplier` SET OPTIONS (labels = [("data_role", "dimension"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` SET OPTIONS (labels = [("data_role", "fact"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales_plan` SET OPTIONS (labels = [("data_role", "fact"), ("synthetic", "true"), ("domain", "foodservice_distribution"), ("max_pii", "none")]);
