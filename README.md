[Dashboard Executivo Olist.lvdash.json](https://github.com/user-attachments/files/35572204/Dashboard.Executivo.Olist.lvdash.json)# Portifolio-Vendas-Olist
## 1. As planilhas importadas (Google Drive → Bronze)
9 CSVs do dataset Olist (Kaggle) ingeridos via Lakeflow Connect do Google Drive para workspace.olist_bronze: orders (99.441), order_items (112.650), payments (103.886), reviews (104.162), products (32.951), sellers (3.095), customers (99.441), geolocation (1.000.163) e tradução de categorias (71). Observação: ~4.938 linhas de reviews vieram corrompidas no CSV original (quebras de linha mal formatadas) e foram legitimamente descartadas pelas validações.

## 2. O que fizemos
Pipeline SDP "ETL Olist Medallion" em SQL com arquitetura medalhão: silver (deduplicação, casts seguros, tradução de categorias pt→en, geolocalização por prefixo de CEP) e gold (8 MVs: fact_order_sales, dimensões de produto/vendedor/cliente/data e sumários).
Dashboard Executivo Olist: 5 KPIs + 6 gráficos + filtros globais (período, estado do cliente, categoria). Todos os 11 widgets validados.
## 3. Resultado (números validados)
Indicador
Valor
Receita entregue (96.478 pedidos)
R$ 15.419.773,75
Entregas no prazo
91,9%
Atraso médio
8,9 dias (pedidos atrasados)
NPS
34,8
Receita Top 10 vendedores
12,9% do total
## 4. Insights do dashboard
Satisfação caminha junto com pontualidade: o NPS despenca exatamente nos piores meses de entrega — fev/2018 (NPS 20,7; 84% no prazo) e mar/2018 (NPS 17,1; 78,6% no prazo). A Black Friday nov/2017 também degrada os dois (85,7% no prazo; NPS 25,0). O NPS recupera (46+) quando a pontualidade volta a ~95-98%.
Categorias que geram receita: health_beauty (R$ 1,41M), watches_gifts (R$ 1,26M), bed_bath_table (R$ 1,23M), sports_leisure (R$ 1,12M) e computers_accessories (R$ 1,03M) lideram.
Atraso por categoria: o grupo de móveis/conforto doméstico é o mais atrasado (furniture_mattress_and_upholstery ~2,1 dias; home_appliances_2 ~1,4; home_confort ~1,3) — categorias grandes como health_beauty e bed_bath_table entregham melhor (~0,7-0,8).
Receita muito pulverizada: curva de Pareto quase plana — Top 10 vendedores = 12,9%, Top 100 = 44,8% de 2.970 vendedores. Não há dependência de poucos vendedores; o crescimento depende da cauda longa.
2018 começou mal operacionalmente (fev-abr: queda de pontualidade e NPS) e se recuperou ao longo do ano até ago/2018 (~90%).

[Up{
  "datasets": [
    {
      "name": "pedidos",
      "displayName": "Pedidos Entregues",
      "queryLines": [
        "SELECT\n",
        "  f.order_id,\n",
        "  f.customer_state,\n",
        "  f.order_month,\n",
        "  MAX(f.order_purchase_timestamp) AS order_purchase_timestamp,\n",
        "  MAX(f.order_delivered_customer_date) AS order_delivered_customer_date,\n",
        "  MAX(o.order_estimated_delivery_date) AS order_estimated_delivery_date,\n",
        "  SUM(f.item_revenue) AS receita_pedido,\n",
        "  MAX(f.avg_review_score) AS nota_media_pedido,\n",
        "  CASE WHEN MAX(f.order_delivered_customer_date) <= MAX(o.order_estimated_delivery_date) THEN 1 ELSE 0 END AS no_prazo,\n",
        "  CASE WHEN MAX(f.order_delivered_customer_date) <= MAX(o.order_estimated_delivery_date) THEN 100 ELSE 0 END AS no_prazo_pct,\n",
        "  CASE WHEN MAX(f.order_delivered_customer_date) > MAX(o.order_estimated_delivery_date) THEN DATEDIFF(MAX(f.order_delivered_customer_date), MAX(o.order_estimated_delivery_date)) END AS atraso_dias\n",
        "FROM workspace.olist_gold.fact_order_sales AS f\n",
        "JOIN workspace.olist_silver.orders AS o\n",
        "  ON f.order_id = o.order_id\n",
        "WHERE f.order_status = 'delivered'\n",
        "GROUP BY f.order_id, f.customer_state, f.order_month"
      ]
    },
    {
      "name": "pedidos_categoria",
      "displayName": "Pedidos por Categoria",
      "queryLines": [
        "SELECT\n",
        "  f.order_id,\n",
        "  f.product_category AS categoria,\n",
        "  f.customer_state,\n",
        "  f.order_month,\n",
        "  CASE WHEN MAX(f.order_delivered_customer_date) > MAX(o.order_estimated_delivery_date) THEN DATEDIFF(MAX(f.order_delivered_customer_date), MAX(o.order_estimated_delivery_date)) ELSE 0 END AS atraso_dias,\n",
        "  MAX(f.avg_review_score) AS nota_media_pedido,\n",
        "  SUM(f.item_revenue) AS receita\n",
        "FROM workspace.olist_gold.fact_order_sales AS f\n",
        "JOIN workspace.olist_silver.orders AS o\n",
        "  ON f.order_id = o.order_id\n",
        "WHERE f.order_status = 'delivered'\n",
        "GROUP BY f.order_id, f.product_category, f.customer_state, f.order_month"
      ]
    },
    {
      "name": "reviews",
      "displayName": "Avaliações de Clientes",
      "queryLines": [
        "SELECT\n",
        "  o.order_month,\n",
        "  c.customer_state,\n",
        "  r.review_score,\n",
        "  CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END AS promotor,\n",
        "  CASE WHEN r.review_score <= 3 THEN 1 ELSE 0 END AS detrator,\n",
        "  CASE WHEN r.review_score = 5 THEN 1 WHEN r.review_score <= 3 THEN -1 ELSE 0 END AS nps_contrib,\n",
        "  CASE WHEN r.review_score = 5 THEN 100 WHEN r.review_score <= 3 THEN -100 ELSE 0 END AS nps_pct\n",
        "FROM workspace.olist_silver.order_reviews AS r\n",
        "JOIN workspace.olist_silver.orders AS o\n",
        "  ON r.order_id = o.order_id\n",
        "JOIN workspace.olist_silver.customers AS c\n",
        "  ON o.customer_id = c.customer_id"
      ]
    },
    {
      "name": "vendedores",
      "displayName": "Receita por Vendedor (Pareto)",
      "queryLines": [
        "WITH rs AS (\n",
        "  SELECT seller_id, SUM(item_revenue) AS receita\n",
        "  FROM workspace.olist_gold.fact_order_sales\n",
        "  WHERE order_status = 'delivered'\n",
        "  GROUP BY seller_id\n",
        ")\n",
        "SELECT\n",
        "  seller_id,\n",
        "  receita,\n",
        "  ROW_NUMBER() OVER (ORDER BY receita DESC) AS pos,\n",
        "  ROUND(100 * SUM(receita) OVER (ORDER BY receita DESC) / SUM(receita) OVER (), 2) AS pct_acumulado,\n",
        "  CASE WHEN ROW_NUMBER() OVER (ORDER BY receita DESC) <= 10 THEN receita / SUM(receita) OVER () ELSE 0 END AS share_top10\n",
        "FROM rs"
      ]
    },
    {
      "name": "categorias_receita",
      "displayName": "Receita por Categoria e Região",
      "queryLines": [
        "SELECT\n",
        "  product_category AS categoria,\n",
        "  customer_state,\n",
        "  order_month,\n",
        "  SUM(item_revenue) AS receita\n",
        "FROM workspace.olist_gold.fact_order_sales\n",
        "WHERE order_status = 'delivered'\n",
        "GROUP BY product_category, customer_state, order_month"
      ]
    }
  ],
  "pages": [
    {
      "name": "visao_executiva",
      "displayName": "Visão Executiva",
      "layout": [
        {
          "widget": {
            "name": "kpi_receita",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "receita",
                      "expression": "SUM(`receita_pedido`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "counter",
              "frame": {
                "title": "Receita Entregue",
                "showTitle": true
              },
              "encodings": {
                "value": {
                  "fieldName": "receita",
                  "displayName": "Receita Entregue",
                  "format": {
                    "type": "number-currency",
                    "currencyCode": "BRL",
                    "abbreviation": "compact",
                    "decimalPlaces": {
                      "type": "max",
                      "places": 1
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 0,
            "y": 0,
            "width": 4,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "kpi_no_prazo",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "pct_no_prazo",
                      "expression": "AVG(`no_prazo`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "counter",
              "frame": {
                "title": "Entregas no Prazo",
                "showTitle": true
              },
              "encodings": {
                "value": {
                  "fieldName": "pct_no_prazo",
                  "displayName": "Entregas no Prazo",
                  "format": {
                    "type": "number-percent",
                    "decimalPlaces": {
                      "type": "max",
                      "places": 1
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 4,
            "y": 0,
            "width": 2,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "kpi_atraso",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "atraso_medio",
                      "expression": "AVG(`atraso_dias`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "counter",
              "frame": {
                "title": "Atraso Médio (dias)",
                "showTitle": true
              },
              "encodings": {
                "value": {
                  "fieldName": "atraso_medio",
                  "displayName": "Atraso Médio (dias)",
                  "format": {
                    "type": "number-plain",
                    "abbreviation": "none",
                    "decimalPlaces": {
                      "type": "max",
                      "places": 1
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 6,
            "y": 0,
            "width": 2,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "kpi_nps",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "reviews",
                  "fields": [
                    {
                      "name": "nps",
                      "expression": "AVG(`nps_contrib`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "counter",
              "frame": {
                "title": "NPS",
                "showTitle": true
              },
              "encodings": {
                "value": {
                  "fieldName": "nps",
                  "displayName": "NPS",
                  "format": {
                    "type": "number-percent",
                    "decimalPlaces": {
                      "type": "max",
                      "places": 1
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 8,
            "y": 0,
            "width": 2,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "kpi_top10",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "vendedores",
                  "fields": [
                    {
                      "name": "share_top10",
                      "expression": "SUM(`share_top10`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "counter",
              "frame": {
                "title": "Receita Top 10 Vendedores",
                "showTitle": true
              },
              "encodings": {
                "value": {
                  "fieldName": "share_top10",
                  "displayName": "Receita Top 10 Vendedores",
                  "format": {
                    "type": "number-percent",
                    "decimalPlaces": {
                      "type": "max",
                      "places": 1
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 10,
            "y": 0,
            "width": 2,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "chart_prazo_mensal",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "mes",
                      "expression": "`order_month`"
                    },
                    {
                      "name": "pct_no_prazo",
                      "expression": "AVG(`no_prazo_pct`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "line",
              "frame": {
                "title": "% Entregas no Prazo por Mês",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "mes",
                  "displayName": "Mês da Compra",
                  "scale": {
                    "type": "temporal"
                  }
                },
                "y": {
                  "fieldName": "pct_no_prazo",
                  "displayName": "% no prazo",
                  "scale": {
                    "type": "quantitative"
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 0,
            "y": 9,
            "width": 6,
            "height": 7
          }
        },
        {
          "widget": {
            "name": "chart_nps_mensal",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "reviews",
                  "fields": [
                    {
                      "name": "mes",
                      "expression": "`order_month`"
                    },
                    {
                      "name": "nps",
                      "expression": "AVG(`nps_pct`)"
                    },
                    {
                      "name": "total_reviews",
                      "expression": "COUNT(*)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "line",
              "frame": {
                "title": "NPS Mensal e Volume de Avaliações",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "mes",
                  "displayName": "Mês da Compra",
                  "scale": {
                    "type": "temporal"
                  }
                },
                "y": {
                  "primary": {
                    "scale": {
                      "type": "quantitative"
                    },
                    "fields": [
                      {
                        "fieldName": "nps",
                        "displayName": "NPS"
                      }
                    ]
                  },
                  "secondary": {
                    "scale": {
                      "type": "quantitative"
                    },
                    "fields": [
                      {
                        "fieldName": "total_reviews",
                        "displayName": "Avaliações"
                      }
                    ]
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 6,
            "y": 2,
            "width": 6,
            "height": 7
          }
        },
        {
          "widget": {
            "name": "chart_atraso_categoria",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos_categoria",
                  "fields": [
                    {
                      "name": "categoria",
                      "expression": "`categoria`"
                    },
                    {
                      "name": "atraso_medio",
                      "expression": "AVG(`atraso_dias`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "bar",
              "frame": {
                "title": "Atraso Médio por Categoria (dias)",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "atraso_medio",
                  "displayName": "Atraso médio (dias)",
                  "scale": {
                    "type": "quantitative"
                  }
                },
                "y": {
                  "fieldName": "categoria",
                  "displayName": "Categoria",
                  "scale": {
                    "type": "categorical",
                    "categorySize": {
                      "type": "number-of-categories",
                      "number": 12
                    },
                    "sort": {
                      "by": "measure-reversed",
                      "measure": {
                        "fieldName": "atraso_medio"
                      }
                    }
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 0,
            "y": 2,
            "width": 6,
            "height": 7
          }
        },
        {
          "widget": {
            "name": "chart_atraso_satisfacao",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "pedidos_categoria",
                  "fields": [
                    {
                      "name": "categoria",
                      "expression": "`categoria`"
                    },
                    {
                      "name": "atraso_medio",
                      "expression": "AVG(`atraso_dias`)"
                    },
                    {
                      "name": "nota_media",
                      "expression": "AVG(`nota_media_pedido`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "scatter",
              "frame": {
                "title": "Atraso vs. Satisfação por Categoria",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "atraso_medio",
                  "displayName": "Atraso médio (dias)",
                  "scale": {
                    "type": "quantitative"
                  }
                },
                "y": {
                  "fieldName": "nota_media",
                  "displayName": "Nota média",
                  "scale": {
                    "type": "quantitative"
                  }
                },
                "color": {
                  "fieldName": "categoria",
                  "displayName": "Categoria",
                  "scale": {
                    "type": "categorical"
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 6,
            "y": 9,
            "width": 6,
            "height": 7
          }
        },
        {
          "widget": {
            "name": "chart_pareto",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "vendedores",
                  "fields": [
                    {
                      "name": "pos",
                      "expression": "`pos`"
                    },
                    {
                      "name": "pct_acumulado",
                      "expression": "`pct_acumulado`"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "line",
              "frame": {
                "title": "Concentração de Receita por Vendedor (Pareto)",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "pos",
                  "displayName": "Vendedores (rank de receita)",
                  "scale": {
                    "type": "quantitative"
                  }
                },
                "y": {
                  "fieldName": "pct_acumulado",
                  "displayName": "% acumulado da receita",
                  "scale": {
                    "type": "quantitative"
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 0,
            "y": 16,
            "width": 6,
            "height": 7
          }
        },
        {
          "widget": {
            "name": "chart_top_categorias",
            "queries": [
              {
                "name": "main",
                "query": {
                  "datasetName": "categorias_receita",
                  "fields": [
                    {
                      "name": "categoria",
                      "expression": "`categoria`"
                    },
                    {
                      "name": "receita",
                      "expression": "SUM(`receita`)"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 3,
              "widgetType": "bar",
              "frame": {
                "title": "Top Categorias por Receita Entregue",
                "showTitle": true
              },
              "encodings": {
                "x": {
                  "fieldName": "categoria",
                  "displayName": "Categoria",
                  "scale": {
                    "type": "categorical",
                    "categorySize": {
                      "type": "number-of-categories",
                      "number": 10
                    },
                    "sort": {
                      "by": "measure-reversed",
                      "measure": {
                        "fieldName": "receita"
                      }
                    }
                  }
                },
                "y": {
                  "fieldName": "receita",
                  "displayName": "Receita entregue",
                  "scale": {
                    "type": "quantitative"
                  }
                }
              },
              "data": {
                "queryName": "main"
              }
            }
          },
          "position": {
            "x": 6,
            "y": 16,
            "width": 6,
            "height": 7
          }
        }
      ],
      "pageType": "PAGE_TYPE_CANVAS",
      "layoutVersion": "GRID_V1"
    },
    {
      "name": "filtros_globais",
      "displayName": "Filtros Globais",
      "layout": [
        {
          "widget": {
            "name": "filtro_periodo",
            "queries": [
              {
                "name": "dom_pedidos",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "order_purchase_timestamp",
                      "expression": "`order_purchase_timestamp`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_pedidos_categoria",
                "query": {
                  "datasetName": "pedidos_categoria",
                  "fields": [
                    {
                      "name": "order_month",
                      "expression": "`order_month`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_reviews",
                "query": {
                  "datasetName": "reviews",
                  "fields": [
                    {
                      "name": "order_month",
                      "expression": "`order_month`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_categorias_receita",
                "query": {
                  "datasetName": "categorias_receita",
                  "fields": [
                    {
                      "name": "order_month",
                      "expression": "`order_month`"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "filter-date-range-picker",
              "frame": {
                "title": "Período da Compra",
                "showTitle": true
              },
              "encodings": {
                "fields": [
                  {
                    "fieldName": "order_purchase_timestamp",
                    "queryName": "dom_pedidos",
                    "displayName": "Período"
                  },
                  {
                    "fieldName": "order_month",
                    "queryName": "dom_pedidos_categoria",
                    "displayName": "Período"
                  },
                  {
                    "fieldName": "order_month",
                    "queryName": "dom_reviews",
                    "displayName": "Período"
                  },
                  {
                    "fieldName": "order_month",
                    "queryName": "dom_categorias_receita",
                    "displayName": "Período"
                  }
                ]
              }
            }
          },
          "position": {
            "x": 0,
            "y": 0,
            "width": 3,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "filtro_regiao",
            "queries": [
              {
                "name": "dom_pedidos",
                "query": {
                  "datasetName": "pedidos",
                  "fields": [
                    {
                      "name": "customer_state",
                      "expression": "`customer_state`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_pedidos_categoria",
                "query": {
                  "datasetName": "pedidos_categoria",
                  "fields": [
                    {
                      "name": "customer_state",
                      "expression": "`customer_state`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_reviews",
                "query": {
                  "datasetName": "reviews",
                  "fields": [
                    {
                      "name": "customer_state",
                      "expression": "`customer_state`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_categorias_receita",
                "query": {
                  "datasetName": "categorias_receita",
                  "fields": [
                    {
                      "name": "customer_state",
                      "expression": "`customer_state`"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "filter-multi-select",
              "frame": {
                "title": "Estado do Cliente",
                "showTitle": true
              },
              "encodings": {
                "fields": [
                  {
                    "fieldName": "customer_state",
                    "queryName": "dom_pedidos",
                    "displayName": "Estado do Cliente"
                  },
                  {
                    "fieldName": "customer_state",
                    "queryName": "dom_pedidos_categoria",
                    "displayName": "Estado do Cliente"
                  },
                  {
                    "fieldName": "customer_state",
                    "queryName": "dom_reviews",
                    "displayName": "Estado do Cliente"
                  },
                  {
                    "fieldName": "customer_state",
                    "queryName": "dom_categorias_receita",
                    "displayName": "Estado do Cliente"
                  }
                ]
              }
            }
          },
          "position": {
            "x": 3,
            "y": 0,
            "width": 3,
            "height": 2
          }
        },
        {
          "widget": {
            "name": "filtro_categoria",
            "queries": [
              {
                "name": "dom_pedidos_categoria",
                "query": {
                  "datasetName": "pedidos_categoria",
                  "fields": [
                    {
                      "name": "categoria",
                      "expression": "`categoria`"
                    }
                  ],
                  "disaggregated": false
                }
              },
              {
                "name": "dom_categorias_receita",
                "query": {
                  "datasetName": "categorias_receita",
                  "fields": [
                    {
                      "name": "categoria",
                      "expression": "`categoria`"
                    }
                  ],
                  "disaggregated": false
                }
              }
            ],
            "spec": {
              "version": 2,
              "widgetType": "filter-multi-select",
              "frame": {
                "title": "Categoria do Produto",
                "showTitle": true
              },
              "encodings": {
                "fields": [
                  {
                    "fieldName": "categoria",
                    "queryName": "dom_pedidos_categoria",
                    "displayName": "Categoria"
                  },
                  {
                    "fieldName": "categoria",
                    "queryName": "dom_categorias_receita",
                    "displayName": "Categoria"
                  }
                ]
              }
            }
          },
          "position": {
            "x": 6,
            "y": 0,
            "width": 3,
            "height": 2
          }
        }
      ],
      "pageType": "PAGE_TYPE_GLOBAL_FILTERS",
      "layoutVersion": "GRID_V1"
    }
  ],
  "uiSettings": {
    "theme": {
      "canvasBackgroundColor": {
        "light": "#1F1B2E",
        "dark": "#0C0B1D"
      },
      "widgetBackgroundColor": {
        "light": "#2A2442",
        "dark": "#1B1833"
      },
      "widgetBorderColor": {
        "light": "#5E5A80",
        "dark": "#3F3B60"
      },
      "fontColor": {
        "light": "#FDFDFD",
        "dark": "#F5F5F5"
      },
      "selectionColor": {
        "light": "#FF6EC7",
        "dark": "#FF6EC7"
      },
      "visualizationColors": [
        "#FF6EC7",
        "#00FFF7",
        "#BF00FF",
        "#FF5F1F",
        "#FFFF4D",
        "#D9007F",
        "#007FFF"
      ],
      "widgetHeaderAlignment": "LEFT"
    },
    "applyModeEnabled": false
  }
}
loading Dashboard Executivo Olist.lvdash.json…]()
