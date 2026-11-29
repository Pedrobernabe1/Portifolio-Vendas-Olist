-- Camada SILVER: geolocalizacao — 1 linha por prefixo de CEP (prefixos com multiplas coordenadas ficam com uma so linha)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.geolocation (
  CONSTRAINT prefixo_preenchido EXPECT (geolocation_zip_code_prefix IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Geolocalizacao: 1 linha por prefixo de CEP, lat/lng em DOUBLE, cidade/estado normalizados.'
AS
SELECT
  try_cast(geolocation_zip_code_prefix AS INT) AS geolocation_zip_code_prefix,
  try_cast(geolocation_lat AS DOUBLE) AS geolocation_lat,
  try_cast(geolocation_lng AS DOUBLE) AS geolocation_lng,
  trim(geolocation_city) AS geolocation_city,
  upper(trim(geolocation_state)) AS geolocation_state
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY geolocation_zip_code_prefix ORDER BY geolocation_city, geolocation_lat, geolocation_lng) AS _rn
  FROM workspace.olist_bronze.olist_geolocation_dataset
)
WHERE _rn = 1