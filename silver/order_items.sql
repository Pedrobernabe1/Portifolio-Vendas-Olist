-- Camada SILVER: itens de pedido — tipagem numerica e dedup por (order_id, order_item_id)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.order_items (
  CONSTRAINT chaves_preenchidas EXPECT (order_id IS NOT NULL AND product_id IS NOT NULL AND seller_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valores_nao_negativos EXPECT (price >= 0 AND freight_value >= 0) ON VIOLATION DROP ROW,
  CONSTRAINT item_sequencial_valido EXPECT (order_item_id >= 1)
)
COMMENT 'Itens de pedido limpos: preco e frete em DECIMAL, receita do item = price + freight_value.'
AS
SELECT
  order_id,
  try_cast(order_item_id AS INT) AS order_item_id,
  product_id,
  seller_id,
  try_to_timestamp(shipping_limit_date) AS shipping_limit_date,
  try_cast(price AS DECIMAL(10,2)) AS price,
  try_cast(freight_value AS DECIMAL(10,2)) AS freight_value,
  try_cast(price AS DECIMAL(10,2)) + try_cast(freight_value AS DECIMAL(10,2)) AS item_revenue
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY order_id, order_item_id ORDER BY shipping_limit_date DESC) AS _rn
  FROM workspace.olist_bronze.olist_order_items_dataset
)
WHERE _rn = 1