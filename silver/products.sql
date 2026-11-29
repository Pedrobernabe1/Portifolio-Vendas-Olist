-- Camada SILVER: produtos — 1 linha por product_id, medidas tipadas, categoria traduzida (pt -> en)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.products (
  CONSTRAINT product_id_preenchido EXPECT (product_id IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Produtos limpos com categoria traduzida para ingles e medidas fisicas tipadas.'
AS
SELECT
  p.product_id,
  coalesce(trim(p.product_category_name), 'sem_categoria') AS product_category_name,
  trim(t.product_category_name_english) AS product_category_name_english,
  try_cast(p.product_name_lenght AS INT) AS product_name_length,
  try_cast(p.product_description_lenght AS INT) AS product_description_length,
  try_cast(p.product_photos_qty AS INT) AS product_photos_qty,
  try_cast(p.product_weight_g AS INT) AS product_weight_g,
  try_cast(p.product_length_cm AS INT) AS product_length_cm,
  try_cast(p.product_height_cm AS INT) AS product_height_cm,
  try_cast(p.product_width_cm AS INT) AS product_width_cm
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY product_id ORDER BY product_category_name DESC) AS _rn
  FROM workspace.olist_bronze.olist_products_dataset
) p
LEFT JOIN workspace.olist_bronze.product_category_name_translation t
  ON trim(p.product_category_name) = trim(t.product_category_name)
WHERE p._rn = 1