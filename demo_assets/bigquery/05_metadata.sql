-- 05_metadata.sql: foodservice_sales_margin (bigquery)
-- Table and column descriptions, rendered from metadata/catalog.yaml by
-- scripts/emit_metadata.py. Do not edit by hand: change catalog.yaml and re-render.
-- Full detail (metrics, glossary, NLQs) lives in metadata/catalog.yaml.
-- Names are literal (as in 02_ddl.sql): run as-is with the warehouse CLI or a worksheet.

-- dim_date
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_date` SET OPTIONS (description = "Calendar day dimension with both a July-June fiscal calendar and a January-December calendar. The fiscal year is named by the calendar year in which it ends (FY2026 = 2025-07-01 to 2026-06-30). Both facts join here at the day level: sales on invoice_date_key, plan on plan_month_key (the first day of each fiscal period). Grain: one row per calendar day. Gives every sales and plan number a shared time axis so fiscal-year, quarter, period and calendar rollups and year-over-year comparisons line up across actuals and plan. Also called: calendar, date dimension, fiscal calendar. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_date`
  ALTER COLUMN `date_key` SET OPTIONS (description = "Surrogate key of the calendar day (an integer, by its use as plan_month_key most likely YYYYMMDD). fact_sales.invoice_date_key and fact_sales_plan.plan_month_key join to it, it is the key of the Day level in both the Fiscal Calendar and Calendar hierarchies."),
  ALTER COLUMN `full_date` SET OPTIONS (description = "The calendar date this row describes. It is the display name of the Day level in the semantic model. Also called: date, day."),
  ALTER COLUMN `day_of_week_num` SET OPTIONS (description = "Number of the weekday within the week. The convention (which day is 1) is not documented in the SML, sort by it rather than relying on specific values."),
  ALTER COLUMN `day_of_week_name` SET OPTIONS (description = "Weekday name (Monday to Sunday), the model's Day of Week attribute. Also called: weekday."),
  ALTER COLUMN `is_weekend` SET OPTIONS (description = "True when the date falls on a Saturday or Sunday. The model shows it as the Weekday or Weekend attribute (weekend_flag)."),
  ALTER COLUMN `week_start_date` SET OPTIONS (description = "First day of the week that contains the date. Not used by the semantic model."),
  ALTER COLUMN `calendar_month_num` SET OPTIONS (description = "Calendar month number, 1 = January to 12 = December."),
  ALTER COLUMN `calendar_month_name` SET OPTIONS (description = "Calendar month name (January to December), the model's Month Name attribute. Also called: month name."),
  ALTER COLUMN `calendar_quarter` SET OPTIONS (description = "Calendar quarter number 1-4 (Q1 = January-March)."),
  ALTER COLUMN `calendar_year` SET OPTIONS (description = "Calendar year (January-December), top level of the Calendar hierarchy."),
  ALTER COLUMN `year_month` SET OPTIONS (description = "Calendar month as a sortable text key (the key of the model's Calendar Month level, its exact format, likely 'YYYY-MM', is not documented in the SML)."),
  ALTER COLUMN `month_start_date` SET OPTIONS (description = "First day of the calendar month that contains the date. Not used by the semantic model."),
  ALTER COLUMN `fiscal_year` SET OPTIONS (description = "Fiscal year July-June, named by its ending year (2026 = 2025-07-01 to 2026-06-30). Key of the Fiscal Year level, the data covers 2024-2026. Values: 2024 = 2023-07-01 to 2024-06-30, 2025 = 2024-07-01 to 2025-06-30, 2026 = 2025-07-01 to 2026-06-30 (latest, current year). Also called: FY."),
  ALTER COLUMN `fiscal_year_label` SET OPTIONS (description = "Display label of the fiscal year, for example 'FY2026'. Filter on this text in the AtScale model (the Fiscal Year attribute returns it). Example values (not a complete list): FY2024, FY2025, FY2026."),
  ALTER COLUMN `fiscal_quarter` SET OPTIONS (description = "Quarter number within the fiscal year, 1-4 (Q1 = July-September, Q3 = January-March). Q3+Q4 = the second half (H2) of the fiscal year."),
  ALTER COLUMN `fiscal_quarter_label` SET OPTIONS (description = "Fiscal quarter label, for example 'FY2026 Q3' (= January-March 2026). Key and name of the Fiscal Quarter level. Example values (not a complete list): FY2024 Q1, FY2026 Q3."),
  ALTER COLUMN `fiscal_month_num` SET OPTIONS (description = "Period (month) number within the fiscal year, 1 = July to 12 = June."),
  ALTER COLUMN `fiscal_period_label` SET OPTIONS (description = "Fiscal period label, for example 'FY2026 P07' (= January 2026). Key and name of the Fiscal Period level. Example values (not a complete list): FY2024 P01, FY2026 P07.");

-- dim_operating_company
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company` SET OPTIONS (description = "Operating companies (OpCos), the distribution business units that sell to customers, with their business segment, region, country and headquarters city. 23 OpCos have sales in FY2026 across three business segments: U.S. Foodservice, International Foodservice and a chain-distribution segment that serves national restaurant chains. The plan fact joins here directly, the sales fact reaches it through dim_site. Grain: one row per operating company (OpCo). Supports the Business Segment > Region > Operating Company > Site rollup for sales, margin and plan-versus-actual comparisons. Also called: OpCo, operating company, business unit. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_operating_company`
  ALTER COLUMN `opco_id` SET OPTIONS (description = "Surrogate key of the operating company. dim_site.opco_id and fact_sales_plan.opco_id join to it, it is the key of the Operating Company level."),
  ALTER COLUMN `opco_code` SET OPTIONS (description = "Three-digit operating company code stored as text, for example '001'. U.S. Foodservice OpCos are 001-016, International 101-104 and the chain-distribution segment 201-203. Use it to name an OpCo in shared material. Example values (not a complete list): 001, 010, 101, 201."),
  ALTER COLUMN `opco_name` SET OPTIONS (description = "Operating company display name, name column of the Operating Company level. The stored names carry the distributor's brand plus a city or region."),
  ALTER COLUMN `business_segment` SET OPTIONS (description = "Reporting segment of the OpCo and top level of the Organization hierarchy: 'U.S. Foodservice', 'International Foodservice', and a third value for the chain-distribution segment (national restaurant chains, structurally lower margin, about 7.7% Gross Profit % in FY2026). The third value's stored label is a company brand, so it is not repeated here: select it as business_segment NOT IN ('U.S. Foodservice', 'International Foodservice'). Example values (not a complete list): U.S. Foodservice, International Foodservice."),
  ALTER COLUMN `region` SET OPTIONS (description = "Sales region within the business segment. The model keys the Region level on (business_segment, region) because the same region name (Midwest, Southeast, West) exists in more than one segment, group by both columns. The Region Name attribute slices across segments. Values: Northeast = U.S. Northeast, Southeast = U.S. Southeast (also a chain-distribution region), Midwest = U.S. Midwest (also a chain-distribution region), Southwest = U.S. Southwest, West = U.S. West (also a chain-distribution region), Canada = International: Canada, UK & Ireland = International: United Kingdom and Ireland."),
  ALTER COLUMN `country` SET OPTIONS (description = "Country of the operating company. Values: USA = USA, Canada = Canada, United Kingdom = United Kingdom, Ireland = Ireland."),
  ALTER COLUMN `city` SET OPTIONS (description = "Headquarters city of the operating company. Not exposed in the semantic model."),
  ALTER COLUMN `state_province` SET OPTIONS (description = "State or province of the operating company headquarters. Not exposed in the model (the model's state_province attribute comes from dim_site).");

-- dim_site
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_site` SET OPTIONS (description = "Distribution sites (DCs). Each site belongs to exactly one operating company through opco_id. The sales fact joins here on site_id, which is how the model reaches Operating Company, Region and Business Segment for actuals. Grain: one row per distribution site (distribution center). Lowest level of the Organization hierarchy, supports site-type comparisons (broadline, satellite, specialty meat and seafood, chain distribution). Also called: DC, distribution center, site, warehouse. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_site`
  ALTER COLUMN `site_id` SET OPTIONS (description = "Surrogate key of the site, fact_sales.site_id joins to it. Key of the Site level."),
  ALTER COLUMN `site_code` SET OPTIONS (description = "Short code of the distribution site. Not exposed in the model."),
  ALTER COLUMN `site_name` SET OPTIONS (description = "Display name of the site (operating company name plus a location or site type), name column of the Site level."),
  ALTER COLUMN `site_type` SET OPTIONS (description = "Type of distribution site. Values: Broadline DC = Full-line distribution center, Satellite DC = Smaller satellite facility, Specialty Meat & Seafood = Specialty protein facility, Chain Distribution DC = Facility serving national chain accounts."),
  ALTER COLUMN `opco_id` SET OPTIONS (description = "Operating company that owns the site, joins to dim_operating_company.opco_id (the model's snowflake link from Site to Operating Company). Joins to dim_operating_company.opco_id."),
  ALTER COLUMN `city` SET OPTIONS (description = "City of the site. Not exposed in the model."),
  ALTER COLUMN `state_province` SET OPTIONS (description = "State or province code of the site, for example 'MA'. Exposed in the model as the state_province attribute (added without a label or description). Example values (not a complete list): MA, NJ, PA, GA, FL."),
  ALTER COLUMN `region` SET OPTIONS (description = "Region of the site. Not used by the model, which takes Region from dim_operating_company."),
  ALTER COLUMN `country` SET OPTIONS (description = "Country of the site. Not used by the model.");

-- dim_category
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_category` SET OPTIONS (description = "Merchandise categories (e.g. Meat, Seafood, Produce) with their category group and a protein flag. Products roll up to a category through dim_product.category_id, the plan fact joins here directly, so plan is only meaningful at category level or above. Grain: one row per merchandise category. Category and protein views of sales, margin and plan. Also called: category, merchandise category. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_category`
  ALTER COLUMN `category_id` SET OPTIONS (description = "Surrogate key of the category, dim_product and fact_sales_plan join to it. Key of the Category level."),
  ALTER COLUMN `category_name` SET OPTIONS (description = "Merchandise category name, name column of the Category level. Eleven categories have FY2026 sales. Values: Meat = Protein, Seafood = Protein, Poultry = Protein, Dairy & Eggs = Non-protein, Produce = Non-protein, Frozen Foods = Non-protein, Canned & Dry Grocery = Non-protein, Beverages = Non-protein, Paper & Disposables = Non-food, Chemicals & Janitorial = Non-food, Equipment & Smallwares = Non-food. Also called: category."),
  ALTER COLUMN `category_group` SET OPTIONS (description = "Group of categories, top level of the Product Category hierarchy. Values: Center of Plate = Center of Plate, Fresh = Fresh, Frozen = Frozen, Grocery = Grocery, Non-Food = Non-Food."),
  ALTER COLUMN `is_protein` SET OPTIONS (description = "True for center-of-plate protein categories (Meat, Seafood, Poultry).");

-- dim_product
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_product` SET OPTIONS (description = "Products sold, each with an item number, description, brand, brand type (private label or national brand), category, subcategory and pack size. The sales fact joins on product_id, the product rolls up to dim_category through category_id. Grain: one row per product (item number). Category, subcategory and brand analysis, including the private-label (house brand) mix. Also called: item, SKU, product. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_product`
  ALTER COLUMN `product_id` SET OPTIONS (description = "Surrogate key of the product, fact_sales.product_id joins to it. Key of the Product level of both product hierarchies."),
  ALTER COLUMN `supc` SET OPTIONS (description = "Distributor item number (seven digits stored as text, e.g. '4617682'), the model's Item Number (SUPC) attribute. Also called: item number, SUPC."),
  ALTER COLUMN `product_description` SET OPTIONS (description = "Product description including pack, for example 'Beef Brisket Flat 2/10 lb', name column of the Product level."),
  ALTER COLUMN `brand_name` SET OPTIONS (description = "Brand of the product, including private-label tiers and national brands. The model keys Brand Name on (brand_type, brand_name). Example values (not a complete list): Bayou Select, Cascade Select."),
  ALTER COLUMN `brand_type` SET OPTIONS (description = "Private label (the distributor's house brand) vs 'National Brand'. The private-label value's stored label is a company brand, so it is not repeated here: select private label as brand_type <> 'National Brand'. Top level of the Brand hierarchy. Example values (not a complete list): National Brand."),
  ALTER COLUMN `category_id` SET OPTIONS (description = "Category of the product, joins to dim_category.category_id (snowflake link to the Category level). Joins to dim_category.category_id."),
  ALTER COLUMN `subcategory` SET OPTIONS (description = "Subcategory within the category, for example Beef or Shellfish. Names repeat across categories, so the model keys Subcategory on (category_id, subcategory). Example values (not a complete list): Beef, Pork, Takeout."),
  ALTER COLUMN `pack_size` SET OPTIONS (description = "Pack / case configuration, for example '2/10 lb'. Example values (not a complete list): 1/10 lb, 2/10 lb, 4/5 lb."),
  ALTER COLUMN `supplier_id` SET OPTIONS (description = "Supplier of the product, joins to dim_supplier.supplier_id. Not used by the model, which takes the supplier from fact_sales.supplier_id. Joins to dim_supplier.supplier_id.");

-- dim_customer
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_customer` SET OPTIONS (description = "Customer ship-to accounts with customer type (Local vs National), segment, parent account, home operating company, primary site, account dates and size tier. Customers are businesses (restaurants, hotels, healthcare, education), not individuals. The sales fact joins on customer_id. Grain: one row per customer ship-to account. Customer Type > Customer Segment > Parent Account > Customer analysis, top-account rankings and Local vs National margin comparisons. Also called: account, ship-to, customer. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_customer`
  ALTER COLUMN `customer_id` SET OPTIONS (description = "Surrogate key of the ship-to account, fact_sales.customer_id joins to it. Key of the Customer level. COUNT(DISTINCT) of it on fact_sales is the Active Customers metric."),
  ALTER COLUMN `customer_number` SET OPTIONS (description = "Account number, for example '001-108318' (prefix = operating company code)."),
  ALTER COLUMN `customer_name` SET OPTIONS (description = "Business name of the ship-to account, for example 'Bayside Inn & Suites', name column of the Customer level. Synthetic business names."),
  ALTER COLUMN `customer_type` SET OPTIONS (description = "Local (street, independent operators) vs National (contract / chain accounts), top level of the Customer hierarchy. Values: Local = Street / independent customers, higher margin, National = Contract and chain customers, lower margin."),
  ALTER COLUMN `customer_segment` SET OPTIONS (description = "Customer segment within the customer type, for example Restaurant - Independent, Restaurant - Chain, Healthcare, Education. The model keys it on (customer_type, customer_segment). Example values (not a complete list): Restaurant - Chain, Restaurant - Independent, Hospitality & Lodging, Retail & Convenience, Business & Industry."),
  ALTER COLUMN `parent_account_name` SET OPTIONS (description = "Chain, group or GPO parent account, equals the customer for independents. The model keys it on (customer_segment, parent_account_name). Example values (not a complete list): Business & Industry GPO Account 1."),
  ALTER COLUMN `home_opco_id` SET OPTIONS (description = "Operating company that owns the account, joins to dim_operating_company.opco_id. Not used by the model (organization comes from the fact's site). Joins to dim_operating_company.opco_id."),
  ALTER COLUMN `primary_site_id` SET OPTIONS (description = "Distribution site that normally serves the account, joins to dim_site.site_id. Not used by the model. Joins to dim_site.site_id."),
  ALTER COLUMN `account_open_date` SET OPTIONS (description = "Date the account was opened. Not modeled."),
  ALTER COLUMN `account_close_date` SET OPTIONS (description = "Date the account was closed, NULL for open accounts. Not modeled."),
  ALTER COLUMN `size_tier` SET OPTIONS (description = "Account size tier by purchasing volume: A - Key, B - Core or C - Develop. Values: A - Key = Key (largest) accounts, B - Core = Core accounts, C - Develop = Development accounts.");

-- dim_supplier
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_supplier` SET OPTIONS (description = "Suppliers / vendors with their type, primary category, headquarters country and whether they pack private-label product. The sales fact joins on supplier_id. Grain: one row per supplier (vendor). Supplier rankings by Gross Profit and margin, and private-label packer analysis. Also called: vendor, supplier, manufacturer. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.dim_supplier`
  ALTER COLUMN `supplier_id` SET OPTIONS (description = "Surrogate key of the supplier, fact_sales.supplier_id joins to it. Key of the Supplier level."),
  ALTER COLUMN `supplier_code` SET OPTIONS (description = "Vendor code, for example 'V101517'."),
  ALTER COLUMN `supplier_name` SET OPTIONS (description = "Supplier name (fictional), for example 'Summit Packing Co.', name column of the Supplier level."),
  ALTER COLUMN `supplier_type` SET OPTIONS (description = "Kind of supplier, top level of the Supplier hierarchy. Values: Manufacturer = Manufacturer, Packer / Processor = Packer / Processor, Grower / Producer = Grower / Producer."),
  ALTER COLUMN `primary_category_id` SET OPTIONS (description = "Main category the supplier sells, joins to dim_category.category_id. Not used by the model. Joins to dim_category.category_id."),
  ALTER COLUMN `hq_country` SET OPTIONS (description = "Supplier headquarters country. Example values (not a complete list): USA, Canada, Mexico, Vietnam."),
  ALTER COLUMN `is_sysco_brand_packer` SET OPTIONS (description = "True when the supplier packs the distributor's private-label (house brand) product. The model shows it as the Private Label Packer attribute.");

-- fact_sales
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales` SET OPTIONS (description = "Invoice-line sales fact: one row per line of a customer invoice, with the invoice date, customer, product, supplier, operating company and site, the order channel, cases shipped and returned, and the raw dollar components (gross sales, discounts, returns, cost of goods sold). The governed measures Net Sales, Gross Profit and Cases Sold are defined once in the semantic model as calculated columns over these components, covers FY2024-FY2026 (2023-07-01 to 2026-06-30). Grain: one row per invoice line. Source of every actual sales, margin, volume and activity number in the model. Also called: sales, invoices, invoice lines, transactions. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales`
  ALTER COLUMN `invoice_line_id` SET OPTIONS (description = "Surrogate key of the invoice line. The Invoice Lines metric counts it."),
  ALTER COLUMN `invoice_number` SET OPTIONS (description = "Invoice the line belongs to, many lines share one invoice. COUNT(DISTINCT invoice_number) is the Invoice Count metric."),
  ALTER COLUMN `invoice_line_number` SET OPTIONS (description = "Position of the line within its invoice."),
  ALTER COLUMN `invoice_date_key` SET OPTIONS (description = "Invoice date, joins to dim_date.date_key (Day level). All fiscal and calendar rollups of actuals use this date. Joins to dim_date.date_key."),
  ALTER COLUMN `customer_id` SET OPTIONS (description = "Ship-to customer, joins to dim_customer.customer_id. Joins to dim_customer.customer_id."),
  ALTER COLUMN `product_id` SET OPTIONS (description = "Product sold, joins to dim_product.product_id. Joins to dim_product.product_id."),
  ALTER COLUMN `supplier_id` SET OPTIONS (description = "Supplier of the product on this line, joins to dim_supplier.supplier_id. Joins to dim_supplier.supplier_id."),
  ALTER COLUMN `opco_id` SET OPTIONS (description = "Operating company on the invoice, joins to dim_operating_company.opco_id. The model does NOT use it: it reaches the operating company through site_id -> dim_site.opco_id. Use the site path so results match the model. Joins to dim_operating_company.opco_id."),
  ALTER COLUMN `site_id` SET OPTIONS (description = "Shipping distribution site, joins to dim_site.site_id (the model's Organization join at the Site level). Joins to dim_site.site_id."),
  ALTER COLUMN `order_channel` SET OPTIONS (description = "How the order was placed: 'Sales Consultant', 'EDI', or the distributor's online ordering platform (third value, its stored label is a company brand, so it is not repeated here). Degenerate Order Channel dimension in the model. Example values (not a complete list): Sales Consultant, EDI."),
  ALTER COLUMN `cases_shipped` SET OPTIONS (description = "Cases delivered on the line before returns. Unit: cases. Aggregate with sum (additive)."),
  ALTER COLUMN `cases_returned` SET OPTIONS (description = "Cases credited back on the line. Unit: cases. Aggregate with sum (additive)."),
  ALTER COLUMN `gross_sales_amount` SET OPTIONS (description = "Extended price of the line before discounts and returns, in USD. Unit: USD. Aggregate with sum (additive)."),
  ALTER COLUMN `discount_amount` SET OPTIONS (description = "Off-invoice discounts and allowances on the line, in USD, subtracted from gross sales to get Net Sales. Unit: USD. Aggregate with sum (additive)."),
  ALTER COLUMN `return_amount` SET OPTIONS (description = "Credit for returned cases at net price, in USD, subtracted from gross sales to get Net Sales. Unit: USD. Aggregate with sum (additive)."),
  ALTER COLUMN `cogs_amount` SET OPTIONS (description = "Cost of goods sold for the cases the customer kept, in USD. Unit: USD. Aggregate with sum (additive). Also called: COGS, cost of goods sold.");

-- fact_sales_plan
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales_plan` SET OPTIONS (description = "Monthly plan (budget) of Net Sales, Gross Profit and cases, by operating company and category. plan_month_key is the first day of the fiscal period and joins to dim_date, so plan rolls up to fiscal period, quarter and year. Plan has no site, product, customer, supplier or order-channel detail: in the model, plan values repeat below Operating Company and Category (unrelated dimensions: repeat). Grain: one row per fiscal period x operating company x category. Plan-versus-actual comparisons of Net Sales and Gross Profit at region, operating company, category and fiscal-period grain. Also called: plan, budget, target. Synthetic demo data.");
ALTER TABLE `atscale-sales-demo.foodservice_sales_margin_demo.fact_sales_plan`
  ALTER COLUMN `plan_id` SET OPTIONS (description = "Surrogate key of the plan row."),
  ALTER COLUMN `plan_month_key` SET OPTIONS (description = "First day of the fiscal period the plan covers, joins to dim_date.date_key. Joins to dim_date.date_key."),
  ALTER COLUMN `opco_id` SET OPTIONS (description = "Operating company of the plan, joins to dim_operating_company.opco_id (the model's Operating Company level). Joins to dim_operating_company.opco_id."),
  ALTER COLUMN `category_id` SET OPTIONS (description = "Category of the plan, joins to dim_category.category_id (the model's Category level). Joins to dim_category.category_id."),
  ALTER COLUMN `net_sales_plan` SET OPTIONS (description = "Planned Net Sales for the period, OpCo and category, in USD. Unit: USD. Aggregate with sum (additive)."),
  ALTER COLUMN `gross_profit_plan` SET OPTIONS (description = "Planned Gross Profit for the period, OpCo and category, in USD. Unit: USD. Aggregate with sum (additive)."),
  ALTER COLUMN `cases_plan` SET OPTIONS (description = "Planned cases sold for the period, OpCo and category. Unit: cases. Aggregate with sum (additive).");
