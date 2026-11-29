-- Camada SILVER: vendedores — 1 linha por seller_id, CEP tipado, cidade/estado normalizados
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.sellers (
  CONSTRAINT seller_id_preenchido EXPECT (seller_id IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Vendedores limpos: cidade sem espacos extras, estado em maiusculo.'
AS
SELECT
  seller_id,
  try_cast(seller_zip_code_prefix AS INT) AS seller_zip_code_prefix,
  trim(seller_city) AS seller_city,
  upper(trim(seller_state)) AS seller_state
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY seller_id ORDER BY seller_zip_code_prefix DESC) AS _rn
  FROM workspace.olist_bronze.olist_sellers_dataset
)
WHERE _rn = 1