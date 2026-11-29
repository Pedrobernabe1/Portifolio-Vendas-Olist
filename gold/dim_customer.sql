-- Camada GOLD: dimensao de cliente com cidade/estado e coordenadas do prefixo do CEP
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.dim_customer
COMMENT 'Dimensao de cliente: cidade/estado e lat/lng do prefixo do CEP (join com geolocation silver, 1 linha por prefixo).'
AS
SELECT
  c.customer_id,
  c.customer_unique_id,
  c.customer_zip_code_prefix,
  c.customer_city,
  c.customer_state,
  g.geolocation_lat AS customer_lat,
  g.geolocation_lng AS customer_lng
FROM workspace.olist_silver.customers AS c
LEFT JOIN workspace.olist_silver.geolocation AS g
  ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix