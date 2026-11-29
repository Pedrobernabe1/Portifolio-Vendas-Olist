-- Camada SILVER: pagamentos por pedido — tipagem e dedup por (order_id, payment_sequential, payment_type)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.order_payments (
  CONSTRAINT chaves_preenchidas EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT tipo_pagamento_preenchido EXPECT (payment_type IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valor_nao_negativo EXPECT (payment_value >= 0) ON VIOLATION DROP ROW
)
COMMENT 'Pagamentos limpos: valor em DECIMAL, parcelas e sequencia em INT.'
AS
SELECT
  order_id,
  try_cast(payment_sequential AS INT) AS payment_sequential,
  lower(trim(payment_type)) AS payment_type,
  try_cast(payment_installments AS INT) AS payment_installments,
  try_cast(payment_value AS DECIMAL(12,2)) AS payment_value
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY order_id, payment_sequential, payment_type ORDER BY payment_value DESC) AS _rn
  FROM workspace.olist_bronze.olist_order_payments_dataset
)
WHERE _rn = 1