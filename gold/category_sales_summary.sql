-- Camada GOLD: receita por categoria de produto (pedidos entregues)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.category_sales_summary
COMMENT 'Receita, pedidos e itens por categoria de produto (pedidos entregues), ordenado por receita.'
AS
SELECT
  product_category,
  count(DISTINCT order_id) AS pedidos,
  count(*) AS itens,
  sum(item_revenue) AS receita_total
FROM workspace.olist_gold.fact_order_sales
WHERE order_status = 'delivered'
GROUP BY product_category
ORDER BY receita_total DESC