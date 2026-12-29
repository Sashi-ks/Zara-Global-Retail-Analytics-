-- ZARA ADVANCED SQL ANALYSIS - Sashi Kumar Singh (MySQL 8)
-- Objective: find which stores, products, discounts and customers make money, and where margin and customers are lost.
-- Metrics: net sales = sales minus returns (USD). Gross margin % = (gross sales - cost of goods) / gross sales, sale lines (Q1, Q3, Q4, Q5).
-- Cost = quantity x production_cost (assumed USD). Basket value = gross sales / sale invoices.
-- Exchange rates (assumed): USD 1, EUR 1.08, GBP 1.27, CNY 0.14.
-- Cleaning: (1) loaded six original CSVs, (2) removed 22,312 duplicate return rows keeping the latest date,
-- (3) added Line Total (USD) in view sales_clean, (4) indexed the key columns, (5) skipped impossible return dates.

-- HOW TO RUN (Workbench): set read timeout to 600, open this file, press Ctrl+Shift+Enter.
-- ===== STEP 0: LOAD THE DATA (already done; commented out so it cannot replace your tables) =====
-- To reload: run load_zara_db.sql from the MySQL command line, inside the CSV folder.
/*
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS zara_db CHARACTER SET utf8mb4;

USE zara_db;


DROP TABLE IF EXISTS `stores`;

CREATE TABLE `stores` (
  `store_id` INT,
  `country` VARCHAR(50),
  `city` VARCHAR(50),
  `store_name` VARCHAR(60),
  `number_of_employees` INT,
  `zip_code` VARCHAR(12),
  `latitude` DECIMAL(9,4),
  `longitude` DECIMAL(9,4),
  PRIMARY KEY (`store_id`)
);

LOAD DATA LOCAL INFILE 'stores.csv' INTO TABLE `stores`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3, @v4, @v5, @v6, @v7)
SET `store_id` = NULLIF(@v0, ''),
    `country` = NULLIF(@v1, ''),
    `city` = NULLIF(@v2, ''),
    `store_name` = NULLIF(@v3, ''),
    `number_of_employees` = NULLIF(@v4, ''),
    `zip_code` = NULLIF(@v5, ''),
    `latitude` = NULLIF(@v6, ''),
    `longitude` = NULLIF(@v7, '');

SHOW WARNINGS LIMIT 5;


DROP TABLE IF EXISTS `products`;

CREATE TABLE `products` (
  `product_id` INT,
  `category` VARCHAR(20),
  `sub_category` VARCHAR(50),
  `description_pt` VARCHAR(200),
  `description_de` VARCHAR(200),
  `description_fr` VARCHAR(200),
  `description_es` VARCHAR(200),
  `description_en` VARCHAR(200),
  `description_zh` VARCHAR(200),
  `color` VARCHAR(20),
  `sizes` VARCHAR(40),
  `production_cost` DECIMAL(12,2),
  PRIMARY KEY (`product_id`)
);

LOAD DATA LOCAL INFILE 'products.csv' INTO TABLE `products`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3, @v4, @v5, @v6, @v7, @v8, @v9, @v10, @v11)
SET `product_id` = NULLIF(@v0, ''),
    `category` = NULLIF(@v1, ''),
    `sub_category` = NULLIF(@v2, ''),
    `description_pt` = NULLIF(@v3, ''),
    `description_de` = NULLIF(@v4, ''),
    `description_fr` = NULLIF(@v5, ''),
    `description_es` = NULLIF(@v6, ''),
    `description_en` = NULLIF(@v7, ''),
    `description_zh` = NULLIF(@v8, ''),
    `color` = NULLIF(@v9, ''),
    `sizes` = NULLIF(@v10, ''),
    `production_cost` = NULLIF(@v11, '');

SHOW WARNINGS LIMIT 5;


DROP TABLE IF EXISTS `employees`;

CREATE TABLE `employees` (
  `employee_id` INT,
  `store_id` INT,
  `name` VARCHAR(60),
  `position` VARCHAR(40),
  PRIMARY KEY (`employee_id`)
);

LOAD DATA LOCAL INFILE 'employees.csv' INTO TABLE `employees`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3)
SET `employee_id` = NULLIF(@v0, ''),
    `store_id` = NULLIF(@v1, ''),
    `name` = NULLIF(@v2, ''),
    `position` = NULLIF(@v3, '');

SHOW WARNINGS LIMIT 5;


DROP TABLE IF EXISTS `discounts`;

CREATE TABLE `discounts` (
  `start_date` DATE,
  `end_date` DATE,
  `discount` DECIMAL(4,2),
  `description` VARCHAR(120),
  `category` VARCHAR(20),
  `sub_category` VARCHAR(50)
);

LOAD DATA LOCAL INFILE 'discounts.csv' INTO TABLE `discounts`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3, @v4, @v5)
SET `start_date` = NULLIF(@v0, ''),
    `end_date` = NULLIF(@v1, ''),
    `discount` = NULLIF(@v2, ''),
    `description` = NULLIF(@v3, ''),
    `category` = NULLIF(@v4, ''),
    `sub_category` = NULLIF(@v5, '');

SHOW WARNINGS LIMIT 5;


DROP TABLE IF EXISTS `customers`;

CREATE TABLE `customers` (
  `customer_id` INT,
  `name` VARCHAR(100),
  `email` VARCHAR(120),
  `telephone` VARCHAR(40),
  `city` VARCHAR(60),
  `country` VARCHAR(50),
  `gender` CHAR(1),
  `date_of_birth` DATE,
  `job_title` VARCHAR(120),
  PRIMARY KEY (`customer_id`)
);

LOAD DATA LOCAL INFILE 'customers.csv' INTO TABLE `customers`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3, @v4, @v5, @v6, @v7, @v8)
SET `customer_id` = NULLIF(@v0, ''),
    `name` = NULLIF(@v1, ''),
    `email` = NULLIF(@v2, ''),
    `telephone` = NULLIF(@v3, ''),
    `city` = NULLIF(@v4, ''),
    `country` = NULLIF(@v5, ''),
    `gender` = NULLIF(@v6, ''),
    `date_of_birth` = NULLIF(@v7, ''),
    `job_title` = NULLIF(@v8, '');

SHOW WARNINGS LIMIT 5;


DROP TABLE IF EXISTS `transactions`;

CREATE TABLE `transactions` (
  `invoice_id` VARCHAR(30),
  `line_no` INT,
  `customer_id` INT,
  `product_id` INT,
  `size` VARCHAR(10),
  `color` VARCHAR(20),
  `unit_price` DECIMAL(12,2),
  `quantity` INT,
  `transaction_date` DATETIME,
  `discount` DECIMAL(4,2),
  `line_total` DECIMAL(12,2),
  `store_id` INT,
  `employee_id` INT,
  `currency` CHAR(3),
  `currency_symbol` VARCHAR(5),
  `sku` VARCHAR(40),
  `transaction_type` VARCHAR(10),
  `payment_method` VARCHAR(20),
  `invoice_total` DECIMAL(12,2)
);

LOAD DATA LOCAL INFILE 'transactions.csv' INTO TABLE `transactions`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@v0, @v1, @v2, @v3, @v4, @v5, @v6, @v7, @v8, @v9, @v10, @v11, @v12, @v13, @v14, @v15, @v16, @v17, @v18)
SET `invoice_id` = NULLIF(@v0, ''),
    `line_no` = NULLIF(@v1, ''),
    `customer_id` = NULLIF(@v2, ''),
    `product_id` = NULLIF(@v3, ''),
    `size` = NULLIF(@v4, ''),
    `color` = NULLIF(@v5, ''),
    `unit_price` = NULLIF(@v6, ''),
    `quantity` = NULLIF(@v7, ''),
    `transaction_date` = NULLIF(@v8, ''),
    `discount` = NULLIF(@v9, ''),
    `line_total` = NULLIF(@v10, ''),
    `store_id` = NULLIF(@v11, ''),
    `employee_id` = NULLIF(@v12, ''),
    `currency` = NULLIF(@v13, ''),
    `currency_symbol` = NULLIF(@v14, ''),
    `sku` = NULLIF(@v15, ''),
    `transaction_type` = NULLIF(@v16, ''),
    `payment_method` = NULLIF(@v17, ''),
    `invoice_total` = NULLIF(@v18, '');

SHOW WARNINGS LIMIT 5;


CREATE INDEX idx_t_date ON transactions(transaction_date);

CREATE INDEX idx_t_cust ON transactions(customer_id);

CREATE INDEX idx_t_prod ON transactions(product_id);

CREATE INDEX idx_t_store ON transactions(store_id);


SELECT 'stores' AS table_name, COUNT(*) AS row_count FROM stores
UNION ALL SELECT 'products' AS table_name, COUNT(*) AS row_count FROM products
UNION ALL SELECT 'employees' AS table_name, COUNT(*) AS row_count FROM employees
UNION ALL SELECT 'discounts' AS table_name, COUNT(*) AS row_count FROM discounts
UNION ALL SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'transactions' AS table_name, COUNT(*) AS row_count FROM transactions;

*/

USE zara_db;



-- ======================================================================
--  STEP 1 : SETUP (exchange rates and indexes)
-- ======================================================================


-- Exchange rates: assumed approximate values, change if your brief gives others
DROP TABLE IF EXISTS exchange_rates;

CREATE TABLE exchange_rates (currency CHAR(3) PRIMARY KEY, usd_rate DECIMAL(10,4) NOT NULL);

-- >>> IMPORTANT: assumed rates, change here if yours differ
INSERT INTO exchange_rates VALUES ('USD',1),('EUR',1.08),('GBP',1.27),('CNY',0.14);


-- Indexes on Customer ID, Product ID, Store ID, Date, plus row_id and invoice index.
-- The procedure skips anything that already exists, so the script can be run again.
DROP PROCEDURE IF EXISTS prep_zara;

DELIMITER $$
CREATE PROCEDURE prep_zara()
BEGIN
  DECLARE CONTINUE HANDLER FOR 1060, 1061 BEGIN END;  -- column / index already exists
  CREATE INDEX idx_t_cust  ON transactions(customer_id);

  CREATE INDEX idx_t_prod  ON transactions(product_id);

  CREATE INDEX idx_t_store ON transactions(store_id);

  CREATE INDEX idx_t_date  ON transactions(transaction_date);

  ALTER TABLE transactions ADD COLUMN row_id INT UNSIGNED NOT NULL AUTO_INCREMENT UNIQUE;

  CREATE INDEX idx_t_invoice ON transactions(invoice_id, product_id);

END$$
DELIMITER ;

CALL prep_zara();

DROP PROCEDURE prep_zara;



-- ======================================================================
--  STEP 2 : DATA CLEANING
-- ======================================================================

-- >>> IMPORTANT: removes 22,312 duplicate return rows (keeps the latest date)
DROP TABLE IF EXISTS duplicate_returns;

CREATE TABLE duplicate_returns (row_id INT UNSIGNED PRIMARY KEY);

INSERT INTO duplicate_returns
SELECT row_id FROM (
  SELECT row_id, ROW_NUMBER() OVER (PARTITION BY invoice_id, line_no ORDER BY transaction_date DESC, row_id) AS rn
  FROM transactions WHERE transaction_type = 'Return') x
WHERE rn > 1;




-- ======================================================================
--  STEP 3 : CLEAN VIEW  sales_clean
-- ======================================================================
-- >>> IMPORTANT: every question below reads from this view
CREATE OR REPLACE VIEW sales_clean AS
SELECT t.*,
       t.line_total * e.usd_rate AS line_total_usd,
       IF(t.transaction_type = 'Return', -t.quantity, t.quantity) AS net_units,
       IF(t.transaction_type = 'Return', -t.quantity, t.quantity) * p.production_cost AS cost_usd,p.category, p.sub_category
FROM transactions t
JOIN exchange_rates e ON e.currency = t.currency
JOIN products p ON p.product_id = t.product_id
LEFT JOIN duplicate_returns d ON d.row_id = t.row_id
WHERE d.row_id IS NULL;



-- ======================================================================
--  QUESTION 1
-- ======================================================================
-- Store and country performance: net sales, units, sale invoices, basket value, gross margin %.
-- Rank stores within country and name the strongest and weakest.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Total net sales $283.6M. Strongest / weakest store by country:
-- Germany: Berlin / Frankfurt. Spain: Madrid / Valencia. France: Paris / Nice. Portugal: Lisboa / Braga.
-- UK: London / Glasgow. US: New York / Phoenix. China: 上海 / 重庆.
-- The UK has the lowest margin (51-52%) and the smallest basket ($54-56).

-- >>> Q1: Store and country performance >>>
WITH s AS (
  SELECT st.country, st.store_name,
         SUM(c.line_total_usd) AS net_sales,
         SUM(IF(c.transaction_type='Sale', c.quantity, 0)) AS units_sold,
         COUNT(DISTINCT IF(c.transaction_type='Sale', c.invoice_id, NULL)) AS invoices,
         SUM(IF(c.transaction_type='Sale', c.line_total_usd, 0)) AS gross_sales,
         SUM(IF(c.transaction_type='Sale', c.cost_usd, 0)) AS cogs
  FROM sales_clean c JOIN stores st ON st.store_id = c.store_id
  GROUP BY st.country, st.store_name
  HAVING invoices > 0),
r AS (
  SELECT s.*, RANK() OVER (PARTITION BY country ORDER BY net_sales DESC) AS store_rank,
         COUNT(*) OVER (PARTITION BY country) AS n FROM s)
SELECT country, store_name, ROUND(net_sales) AS net_sales_usd, units_sold, invoices,
       ROUND(gross_sales/invoices, 2) AS basket_value,
       ROUND(100*(gross_sales-cogs)/gross_sales, 1) AS gross_margin_pct, store_rank,
       CASE WHEN store_rank = 1 THEN 'Strongest' WHEN store_rank = n THEN 'Weakest' ELSE '' END AS position_in_country
FROM r ORDER BY country, store_rank;



-- ======================================================================
--  QUESTION 2
-- ======================================================================
-- Sales trend and seasonality: monthly net sales 2023-2024 with year-over-year growth.
-- Name the three peak months, the weakest month, and the share of December sales at a discount.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Peak months: December, September, October. Weakest: February.
-- Every month of 2024 grew over 2023 (3% to 23%).
-- December sales value sold at a discount: 51.1% (2023), 51.6% (2024).

-- >>> Q2: Monthly trend with year-over-year growth >>>
WITH m AS (
  SELECT YEAR(transaction_date) AS yr, MONTH(transaction_date) AS mth, SUM(line_total_usd) AS net_sales
  FROM sales_clean WHERE transaction_date >= '2023-01-01' AND transaction_date < '2025-01-01'
  GROUP BY yr, mth)
SELECT yr, mth, ROUND(net_sales) AS net_sales_usd,
       ROUND(100*(net_sales/LAG(net_sales) OVER (PARTITION BY mth ORDER BY yr) - 1),1) AS yoy_growth_pct,
       RANK() OVER (PARTITION BY yr ORDER BY net_sales DESC) AS month_rank
FROM m ORDER BY yr, mth;



-- Q2b: share of December sales made at a discount
SELECT YEAR(transaction_date) AS yr,
       ROUND(100*SUM(IF(discount>0, line_total_usd, 0))/SUM(line_total_usd),1) AS discounted_share_pct
FROM sales_clean
WHERE transaction_type='Sale' AND MONTH(transaction_date)=12 AND transaction_date < '2025-01-01'
GROUP BY yr;



-- ======================================================================
--  QUESTION 3
-- ======================================================================
-- Discount depth and margin: sale lines, units, gross sales, margin %, margin given up per step.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Margin %: 0%=65.8, 20%=60.2, 25%=57.0, 35%=50.9, 40%=23.8, 45%=42.1, 50%=35.6, 60%=19.5.
-- Deep discounts cost a lot of margin. 40% breaks the pattern (check product and country mix).

-- >>> Q3: Discount depth and margin >>>
WITH d AS (
  SELECT discount, COUNT(*) AS sale_lines, SUM(quantity) AS units,
         SUM(line_total_usd) AS gross_sales, SUM(cost_usd) AS cost
  FROM sales_clean WHERE transaction_type='Sale' GROUP BY discount),
m AS (SELECT *, 100*(gross_sales-cost)/gross_sales AS margin_pct FROM d)
SELECT discount, sale_lines, units, ROUND(gross_sales) AS gross_sales_usd,
       ROUND(margin_pct,1) AS gross_margin_pct,
       ROUND(margin_pct - LAG(margin_pct) OVER (ORDER BY discount),1) AS margin_points_vs_previous
FROM m ORDER BY discount;



-- ======================================================================
--  QUESTION 4
-- ======================================================================
-- Campaign performance vs the same number of days before each campaign started.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Largest: Holiday Season 50% ($12.7M in 2023, $14.3M in 2024), margin about 35-36%.
-- Biggest unit lift: Fall Launch 45% (+532% and +493%). Lowest margin: Black Friday 60% (18-20%).
-- New Year 2024 (-54%) is compared with the Holiday sale, so it misleads. New Year 2023 has no earlier data.

-- >>> Q4: Campaign performance vs the same number of days before >>>
DROP TABLE IF EXISTS daily_sales;

CREATE TABLE daily_sales AS
SELECT DATE(transaction_date) AS sale_date, category, sub_category,
       SUM(quantity) AS units, SUM(line_total_usd) AS sales, SUM(cost_usd) AS cost
FROM sales_clean WHERE transaction_type='Sale'
GROUP BY sale_date, category, sub_category;

CREATE INDEX idx_daily ON daily_sales(sale_date);


WITH periods AS (
  SELECT description, start_date, end_date, category, sub_category,
         'Campaign' AS period_name, start_date AS from_date, end_date AS to_date
  FROM discounts WHERE start_date BETWEEN '2023-01-01' AND '2024-12-31'
  UNION ALL
  SELECT description, start_date, end_date, category, sub_category, 'Before',
         DATE_SUB(start_date, INTERVAL DATEDIFF(end_date,start_date)+1 DAY), DATE_SUB(start_date, INTERVAL 1 DAY)
  FROM discounts WHERE start_date BETWEEN '2023-01-01' AND '2024-12-31'),
r AS (
  SELECT p.description, p.start_date, p.end_date, p.period_name,
         SUM(s.units) AS units, SUM(s.sales) AS sales, SUM(s.cost) AS cost
  FROM periods p
  JOIN daily_sales s ON s.sale_date BETWEEN p.from_date AND p.to_date
   AND (p.category IS NULL OR s.category = p.category)
   AND (p.sub_category IS NULL OR s.sub_category = p.sub_category)
  GROUP BY p.description, p.start_date, p.end_date, p.period_name)
SELECT c.start_date, c.end_date, c.description, c.units, ROUND(c.sales) AS gross_sales_usd,
       ROUND(100*(c.sales-c.cost)/c.sales,1) AS margin_pct,
       b.units AS units_before, ROUND(b.sales) AS sales_before,
       ROUND(100*(b.sales-b.cost)/b.sales,1) AS margin_pct_before,
       ROUND(100*(c.units/b.units-1),1) AS unit_change_pct
FROM r c
LEFT JOIN r b ON b.description=c.description AND b.start_date=c.start_date AND b.end_date=c.end_date AND b.period_name='Before'
WHERE c.period_name='Campaign'
ORDER BY c.start_date;



-- ======================================================================
--  QUESTION 5
-- ======================================================================
-- Category performance: net sales, units, margin %, share. Top 5 products per category.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Top sub categories: Men's Suits and Blazers (9.6%), Women's Suits and Sets (9.5%).
-- Each Accessories line is under 1%. Top product: Men 12913, Women 13398, Children 11904.

-- >>> Q5: Category performance >>>
SELECT category, sub_category, ROUND(SUM(line_total_usd)) AS net_sales_usd,
       SUM(IF(transaction_type='Sale', quantity, 0)) AS units_sold,
       ROUND(100*SUM(IF(transaction_type='Sale', line_total_usd-cost_usd, 0))
             / SUM(IF(transaction_type='Sale', line_total_usd, 0)), 1) AS gross_margin_pct,
       ROUND(100*SUM(line_total_usd)/SUM(SUM(line_total_usd)) OVER (), 2) AS share_pct
FROM sales_clean GROUP BY category, sub_category ORDER BY net_sales_usd DESC;



-- Q5b: top 5 products in each category
WITH ps AS (
  SELECT category, product_id, SUM(line_total_usd) AS net_sales FROM sales_clean GROUP BY category, product_id),
r AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY net_sales DESC) AS rn FROM ps)
SELECT r.category, r.rn AS position_no, r.product_id, p.description_en, ROUND(r.net_sales) AS net_sales_usd
FROM r JOIN products p ON p.product_id=r.product_id
WHERE r.rn<=5 ORDER BY r.category, r.rn;



-- ======================================================================
--  QUESTION 6
-- ======================================================================
-- Returns: rate (units and value) by category, sub category, country and original discount depth,
-- with average days to return. Are discounted items returned more often?
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Return rate 5.23%, average 5.3 days. Sub categories 5.08-5.35%, countries 5.21-5.30%.
-- Discounted items are NOT returned more often overall (5.15% vs 5.26% full price), except 60% off (6.0%).
-- 1,914 returns dated before their sale are left out of the average days.

-- >>> Q6: Returns, linked to the original sale by invoice number and product (plus size and colour) >>>
DROP TABLE IF EXISTS return_lines;

CREATE TABLE return_lines AS
SELECT CONCAT('INV', SUBSTRING(invoice_id,4)) AS sale_invoice, product_id,
       IFNULL(size,'') AS size_key, IFNULL(color,'') AS color_key,
       SUM(quantity) AS units, SUM(-line_total_usd) AS value_usd, MIN(transaction_date) AS return_date
FROM sales_clean WHERE transaction_type='Return'
GROUP BY sale_invoice, product_id, size_key, color_key;

CREATE INDEX idx_ret ON return_lines(sale_invoice, product_id);


-- Find the original sale for each return (uses the invoice index)
DROP TABLE IF EXISTS return_linked;

CREATE TABLE return_linked AS
SELECT s.store_id, s.product_id, r.units, r.value_usd, MAX(s.discount) AS discount,
       DATEDIFF(r.return_date, MIN(s.transaction_date)) AS days_to_return
FROM return_lines r
STRAIGHT_JOIN transactions s ON s.invoice_id=r.sale_invoice AND s.product_id=r.product_id
     AND s.transaction_type='Sale'
     AND IFNULL(s.size,'')=r.size_key AND IFNULL(s.color,'')=r.color_key
GROUP BY r.sale_invoice, s.store_id, s.product_id, r.size_key, r.color_key, r.units, r.value_usd, r.return_date;


-- Sold and returned totals side by side
DROP TABLE IF EXISTS return_base;

CREATE TABLE return_base AS
SELECT c.category, c.sub_category, st.country, c.discount,
       SUM(c.quantity) AS sold_units, SUM(c.line_total_usd) AS sold_value,
       0 AS returned_units, 0 AS returned_value, 0 AS total_days, 0 AS returned_lines
FROM sales_clean c JOIN stores st ON st.store_id=c.store_id
WHERE c.transaction_type='Sale'
GROUP BY c.category, c.sub_category, st.country, c.discount
UNION ALL
SELECT p.category, p.sub_category, st.country, r.discount, 0, 0,
       SUM(r.units), SUM(r.value_usd),
       SUM(IF(r.days_to_return>=0, r.days_to_return, 0)), SUM(IF(r.days_to_return>=0, 1, 0))  -- skip returns dated before the sale
FROM return_linked r
JOIN products p ON p.product_id=r.product_id
JOIN stores st ON st.store_id=r.store_id
GROUP BY p.category, p.sub_category, st.country, r.discount;



-- Q6a: by category and sub category
SELECT category, sub_category,
       ROUND(100*SUM(returned_units)/SUM(sold_units),2) AS unit_return_pct,
       ROUND(100*SUM(returned_value)/SUM(sold_value),2) AS value_return_pct,
       ROUND(SUM(total_days)/SUM(returned_lines),1) AS avg_days_to_return
FROM return_base GROUP BY category, sub_category HAVING SUM(sold_units)>100 ORDER BY unit_return_pct DESC;


-- Q6b: by country
SELECT country, ROUND(100*SUM(returned_units)/SUM(sold_units),2) AS unit_return_pct,
       ROUND(100*SUM(returned_value)/SUM(sold_value),2) AS value_return_pct,
       ROUND(SUM(total_days)/SUM(returned_lines),1) AS avg_days_to_return
FROM return_base GROUP BY country ORDER BY unit_return_pct DESC;


-- Q6c: by original discount depth
SELECT discount, ROUND(100*SUM(returned_units)/SUM(sold_units),2) AS unit_return_pct,
       ROUND(100*SUM(returned_value)/SUM(sold_value),2) AS value_return_pct,
       ROUND(SUM(total_days)/SUM(returned_lines),1) AS avg_days_to_return
FROM return_base GROUP BY discount ORDER BY discount;



-- ======================================================================
--  QUESTION 7
-- ======================================================================
-- Customer behaviour: active, repeat, repeat rate, invoices, spend, never bought; by country and gender.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- 1,643,306 registered; 1,283,707 active; 948,133 repeat (73.9%).
-- Average 3.38 invoices and $221 spend. 359,599 never bought (21.9%).
-- Women repeat more than men in every country.

-- >>> Q7: Customer purchase behaviour >>>
DROP TABLE IF EXISTS customer_summary;

CREATE TABLE customer_summary AS
SELECT customer_id,
       COUNT(DISTINCT IF(transaction_type='Sale', invoice_id, NULL)) AS frequency,
       SUM(line_total_usd) AS monetary,
       MIN(IF(transaction_type='Sale', transaction_date, NULL)) AS first_purchase,
       MAX(IF(transaction_type='Sale', transaction_date, NULL)) AS last_purchase
FROM sales_clean GROUP BY customer_id;

ALTER TABLE customer_summary ADD PRIMARY KEY (customer_id);


SELECT c.country, c.gender, COUNT(*) AS registered,
       COUNT(s.first_purchase) AS active,
       SUM(IF(s.frequency>=2,1,0)) AS repeat_customers,
       ROUND(100*SUM(IF(s.frequency>=2,1,0))/COUNT(s.first_purchase),1) AS repeat_rate_pct,
       ROUND(AVG(IF(s.frequency>0, s.frequency, NULL)),2) AS avg_invoices,
       ROUND(AVG(IF(s.frequency>0, s.monetary, NULL)),2) AS avg_spend_usd,
       COUNT(*)-COUNT(s.first_purchase) AS never_bought,
       ROUND(100*(COUNT(*)-COUNT(s.first_purchase))/COUNT(*),1) AS never_bought_pct
FROM customers c LEFT JOIN customer_summary s ON s.customer_id=c.customer_id
GROUP BY c.country, c.gender ORDER BY c.country, c.gender;



-- ======================================================================
--  QUESTION 8
-- ======================================================================
-- RFM segmentation with NTILE(5): customers and share of net sales per segment.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Champions 249,998 (41.4%), Loyal 328,124 (27.3%), At Risk 216,312 (17.9%),
-- Lost 297,172 (7.0%), Recent 108,523 (3.3%), Needs Attention 83,578 (3.1%).

-- >>> Q8: RFM segmentation (Monetary = gross sales; score 5 = best) >>>
WITH cust AS (
  SELECT customer_id, COUNT(DISTINCT invoice_id) AS frequency,
         SUM(line_total_usd) AS monetary, MAX(transaction_date) AS last_purchase
  FROM sales_clean WHERE transaction_type = 'Sale' GROUP BY customer_id),
scored AS (
  SELECT monetary,
         NTILE(5) OVER (ORDER BY last_purchase, customer_id) AS r,
         NTILE(5) OVER (ORDER BY frequency, customer_id) AS f,
         NTILE(5) OVER (ORDER BY monetary, customer_id) AS m FROM cust),
seg AS (
  SELECT monetary, CASE WHEN r>=4 AND f>=4 AND m>=4 THEN 'Champions' WHEN r>=3 AND f>=3 THEN 'Loyal'
         WHEN r>=4 THEN 'Recent / Promising' WHEN r<=2 AND (f>=3 OR m>=4) THEN 'At Risk'
         WHEN r<=2 THEN 'Lost' ELSE 'Needs Attention' END AS segment FROM scored)
SELECT segment, COUNT(*) AS customers,
       ROUND(100*SUM(monetary)/SUM(SUM(monetary)) OVER (), 1) AS sales_share_pct
FROM seg GROUP BY segment ORDER BY sales_share_pct DESC;



-- ======================================================================
--  QUESTION 9
-- ======================================================================
-- Cohort retention by first-purchase quarter. Why is 2023 Q1 so much larger?
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- 2023 Q1 has 312,882 customers because the data starts on 1 Jan 2023, so existing customers look new.
-- Its retention is 24% to 49%, peaking in Q4 holiday quarters. 2025 Q1 is a partial quarter.

-- >>> Q9: Quarterly cohort retention >>>
-- 2023 Q1 is large because the data starts on 1 Jan 2023: older customers look "new" there.
-- 2025 Q1 is a partial quarter (data ends 18 Mar 2025).
WITH activity AS (
  SELECT DISTINCT customer_id, YEAR(transaction_date)*4+QUARTER(transaction_date)-1 AS q_no
  FROM transactions WHERE transaction_type='Sale'),
cohort AS (SELECT customer_id, MIN(q_no) AS first_q FROM activity GROUP BY customer_id),
counts AS (
  SELECT c.first_q, a.q_no-c.first_q AS quarters_later, COUNT(*) AS customers
  FROM cohort c JOIN activity a ON a.customer_id=c.customer_id
  GROUP BY c.first_q, quarters_later),
pct AS (
  SELECT *, MAX(IF(quarters_later=0, customers, 0)) OVER (PARTITION BY first_q) AS cohort_size FROM counts)
SELECT CONCAT(FLOOR(first_q/4),' Q',MOD(first_q,4)+1) AS cohort, cohort_size, quarters_later,
       customers, ROUND(100*customers/cohort_size,1) AS retention_pct
FROM pct WHERE quarters_later>0 ORDER BY first_q, quarters_later;



-- ======================================================================
--  QUESTION 10
-- ======================================================================
-- Shopping patterns and staff: day of week, hour, payment mix, associates ranked in store, staff counts.
--
-- >>> ANSWER (KEY FINDINGS) <<<
-- Weekends (Sat $61M, Sun $64M) are about double a weekday. 4-8 pm is busiest.
-- About 80% card and 20% cash in every country. Associate ranks: see Q10d output.
-- All 35 stores have 3 more people in employees.csv than in stores.csv.

-- >>> Q10a: Day of week >>>
SELECT DAYNAME(transaction_date) AS day_name, ROUND(SUM(line_total_usd)) AS net_sales_usd
FROM sales_clean GROUP BY day_name, WEEKDAY(transaction_date) ORDER BY WEEKDAY(transaction_date);


-- Q10b: hour (sales only; return times are not reliable)
SELECT HOUR(transaction_date) AS hour_of_day, ROUND(SUM(line_total_usd)) AS sales_usd
FROM sales_clean WHERE transaction_type='Sale' GROUP BY hour_of_day ORDER BY hour_of_day;


-- Q10c: payment method mix by country
SELECT s.country, c.payment_method,
       ROUND(100*COUNT(DISTINCT c.invoice_id)/SUM(COUNT(DISTINCT c.invoice_id)) OVER (PARTITION BY s.country),1) AS invoice_share_pct
FROM sales_clean c JOIN stores s ON s.store_id=c.store_id
WHERE c.transaction_type='Sale' GROUP BY s.country, c.payment_method ORDER BY s.country, c.payment_method;


-- Q10d: Sales Associates ranked within their store
WITH a AS (
  SELECT c.store_id, c.employee_id, SUM(c.line_total_usd) AS net_sales,
         COUNT(DISTINCT IF(c.transaction_type='Sale', c.invoice_id, NULL)) AS invoices,
         SUM(IF(c.transaction_type='Sale', c.line_total_usd, 0)) AS sale_value
  FROM sales_clean c GROUP BY c.store_id, c.employee_id)
SELECT s.store_name, e.name, ROUND(a.net_sales) AS net_sales_usd, a.invoices,
       ROUND(a.sale_value/a.invoices,2) AS basket_value,
       DENSE_RANK() OVER (PARTITION BY a.store_id ORDER BY a.net_sales DESC) AS rank_in_store
FROM a JOIN employees e ON e.employee_id=a.employee_id
JOIN stores s ON s.store_id=a.store_id
WHERE e.position='Sales Associate' ORDER BY s.store_name, rank_in_store;


-- Q10e: staff count in stores.csv vs employees.csv
SELECT s.store_id, s.store_name, s.number_of_employees AS in_stores_file,
       COUNT(e.employee_id) AS in_employees_file,
       s.number_of_employees-COUNT(e.employee_id) AS difference
FROM stores s LEFT JOIN employees e ON e.store_id=s.store_id
GROUP BY s.store_id, s.store_name, s.number_of_employees ORDER BY s.store_id;