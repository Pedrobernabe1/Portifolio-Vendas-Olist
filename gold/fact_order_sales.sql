-- Camada GOLD: fato de vendas na granularidade item de pedido
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.fact_order_sales
COMMENT 'Fato de vendas por item de pedido: status/datas do pedido, categoria do produto (EN), cidade/estado do CLIENTE e score medio de review do pedido. Receita do item = price + freight_value.'
AS
SELECT
  oi.order_id,
  oi.order_item_id,
  o.customer_id,
  c.customer_city,
  c.customer_state,
  oi.product_id,
  oi.seller_id,
  coalesce(p.product_category_name_english, 'sem_categoria') AS product_category,
  o.order_status,
  r.avg_review_score,
  o.order_purchase_timestamp,
  o.order_month,
  o.order_delivered_customer_date,
  oi.shipping_limit_date,
  oi.price,
  oi.freight_value,
  oi.item_revenue
FROM workspace.olist_silver.order_items AS oi
INNER JOIN workspace.olist_silver.orders AS o
  ON oi.order_id = o.order_id
LEFT JOIN workspace.olist_silver.products AS p
  ON oi.product_id = p.product_id
LEFT JOIN (
  SELECT order_id, round(avg(review_score), 2) AS avg_review_score
  FROM workspace.olist_silver.order_reviews
  GROUP BY order_id
) AS r
  ON oi.order_id = r.order_id
LEFT JOIN workspace.olist_silver.customers AS c
  ON o.customer_id = c.customer_id