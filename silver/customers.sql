-- Camada SILVER: clientes — 1 linha por customer_id, CEP tipado, cidade/estado normalizados
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.customers (
  CONSTRAINT customer_id_preenchido EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT unique_id_preenchido EXPECT (customer_unique_id IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Clientes limpos: 1 linha por customer_id, cidade sem espacos extras, estado em maiusculo.'
AS
SELECT
  customer_id,
  customer_unique_id,
  try_cast(customer_zip_code_prefix AS INT) AS customer_zip_code_prefix,
  trim(customer_city) AS customer_city,
  upper(trim(customer_state)) AS customer_state
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY customer_id ORDER BY customer_unique_id DESC) AS _rn
  FROM workspace.olist_bronze.olist_customers_dataset
)
WHERE _rn = 1