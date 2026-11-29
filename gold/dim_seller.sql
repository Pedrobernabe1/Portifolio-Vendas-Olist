-- Camada GOLD: dimensao de vendedor com cidade/estado e coordenadas do prefixo do CEP
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.dim_seller
COMMENT 'Dimensao de vendedor: cidade/estado e lat/lng do prefixo do CEP (join com geolocation silver, 1 linha por prefixo).'
AS
SELECT
  s.seller_id,
  s.seller_zip_code_prefix,
  s.seller_city,
  s.seller_state,
  g.geolocation_lat AS seller_lat,
  g.geolocation_lng AS seller_lng
FROM workspace.olist_silver.sellers AS s
LEFT JOIN workspace.olist_silver.geolocation AS g
  ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix