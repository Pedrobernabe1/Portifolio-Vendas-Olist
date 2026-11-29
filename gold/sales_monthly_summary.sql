-- Camada GOLD: KPIs mensais de vendas (somente pedidos entregues)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_gold.sales_monthly_summary
COMMENT 'KPIs mensais de vendas Olist (pedidos entregues): receita total, pedidos, itens, ticket medio e frete.'
AS
SELECT
  order_month,
  count(DISTINCT order_id) AS pedidos,
  count(*) AS itens,
  sum(price) AS receita_produtos,
  sum(freight_value) AS receita_frete,
  sum(item_revenue) AS receita_total,
  round(sum(item_revenue) / count(DISTINCT order_id), 2) AS ticket_medio
FROM workspace.olist_gold.fact_order_sales
WHERE order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month