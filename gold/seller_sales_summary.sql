-- Camada GOLD: receita por vendedor com cidade e estado (pedidos entregues)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.seller_sales_summary
COMMENT 'Receita, pedidos e itens por vendedor com cidade/estado (pedidos entregues), ordenado por receita.'
AS
SELECT
  f.seller_id,
  s.seller_city,
  s.seller_state,
  count(DISTINCT f.order_id) AS pedidos,
  count(*) AS itens,
  sum(f.item_revenue) AS receita_total
FROM workspace.olist_gold.fact_order_sales AS f
INNER JOIN workspace.olist_silver.sellers AS s
  ON f.seller_id = s.seller_id
WHERE f.order_status = 'delivered'
GROUP BY f.seller_id, s.seller_city, s.seller_state
ORDER BY receita_total DESC