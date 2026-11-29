-- Camada SILVER: avaliacoes de pedido — nota tipada, datas em TIMESTAMP, dedup por (review_id, order_id)
CREATE OR REFRESH MATERIALIZED VIEW workspace.olist_silver.order_reviews (
  CONSTRAINT chaves_preenchidas EXPECT (review_id IS NOT NULL AND order_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT nota_valida EXPECT (review_score BETWEEN 1 AND 5) ON VIOLATION DROP ROW
)
COMMENT 'Avaliacoes limpas: nota entre 1 e 5, textos sem espacos extras.'
AS
SELECT
  review_id,
  order_id,
  try_cast(review_score AS INT) AS review_score,
  trim(review_comment_title) AS review_comment_title,
  trim(review_comment_message) AS review_comment_message,
  try_to_timestamp(review_creation_date) AS review_creation_date,
  try_to_timestamp(review_answer_timestamp) AS review_answer_timestamp
FROM (
  SELECT
    *,
    row_number() OVER (PARTITION BY review_id, order_id ORDER BY review_creation_date DESC) AS _rn
  FROM workspace.olist_bronze.olist_order_reviews_dataset
)
WHERE _rn = 1