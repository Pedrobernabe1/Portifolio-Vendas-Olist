-- Camada GOLD: dimensao de tempo cobrindo todo o periodo de compras
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.dim_date
COMMENT 'Dimensao de tempo: um dia por linha, do primeiro ao ultimo pedido, com ano/trimestre/mes/semana/dia.'
AS
WITH bounds AS (
  SELECT
    min(date(order_purchase_timestamp)) AS first_day,
    max(date(order_purchase_timestamp)) AS last_day
  FROM workspace.olist_silver.orders
  WHERE order_purchase_timestamp IS NOT NULL
)
,dias AS (
  SELECT explode(sequence(first_day, last_day, INTERVAL 1 DAY)) AS order_date
  FROM bounds
)
SELECT
  order_date,
  year(order_date) AS order_year,
  quarter(order_date) AS order_quarter,
  month(order_date) AS order_month,
  date_format(order_date, 'MMMM') AS order_month_name,
  weekofyear(order_date) AS order_week,
  dayofmonth(order_date) AS order_day,
  dayofweek(order_date) AS order_day_of_week,
  date_format(order_date, 'EEEE') AS order_day_name
FROM dias