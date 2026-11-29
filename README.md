# Portifolio-Vendas-Olist
##1. As planilhas importadas (Google Drive → Bronze)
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
