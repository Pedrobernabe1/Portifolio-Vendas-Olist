-- Camada GOLD: dimensao de produto com categoria traduzida para ingles
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.dim_product
COMMENT 'Dimensao de produto: atributos fisicos e categoria (pt e en, com fallback para pt quando nao ha traducao).'
AS
SELECT
  product_id,
  product_category_name AS product_category_pt,
  coalesce(product_category_name_english, product_category_name) AS product_category_en,
  product_name_length,
  product_description_length,
  product_photos_qty,
  product_weight_g,
  product_length_cm,
  product_height_cm,
  product_width_cm
FROM workspace.olist_silver.products