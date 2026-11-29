-- Camada SILVER: pedidos Olist — 1 linha por order_id, datas tipadas, status normalizado
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.orders (
  CONSTRAINT order_id_obrigatorio EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT status_preenchido EXPECT (order_status IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT data_compra_valida EXPECT (order_purchase_timestamp IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Pedidos Olist limpos: dedup por order_id, datas em TIMESTAMP, status em minusculo.'
AS
SELECT
  order_id,
  customer_id,
  lower(trim(order_status)) AS order_status,
  try_to_timestamp(order_purchase_timestamp) AS order_purchase_timestamp,
  try_to_timestamp(order_approved_at) AS order_approved_at,
  try_to_timestamp(order_delivered_carrier_date) AS order_delivered_carrier_date,
  try_to_timestamp(order_delivered_customer_date) AS order_delivered_customer_date,
  try_to_timestamp(order_estimated_delivery_date) AS order_estimated_delivery_date,
  date_trunc('month', try_to_timestamp(order_purchase_timestamp)) AS order_month
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY order_id ORDER BY order_purchase_timestamp DESC) AS _rn
  FROM workspace.olist_bronze.olist_orders_dataset
)
WHERE _rn = 1