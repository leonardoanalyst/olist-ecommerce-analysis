USE olist;

-- ============================================================
-- Query 1 — Faturamento mensal
-- Pergunta: Como o faturamento evoluiu ao longo do tempo?
-- ============================================================
SELECT
  DATE_FORMAT(p.data_compra, '%Y-%m') AS mes,
  COUNT(DISTINCT p.order_id)           AS total_pedidos,
  ROUND(SUM(pg.valor), 2)              AS faturamento_total,
  ROUND(AVG(pg.valor), 2)              AS ticket_medio
FROM pedidos p
JOIN pagamentos pg ON p.order_id = pg.order_id
WHERE p.status = 'delivered'
GROUP BY mes
ORDER BY mes;

-- ============================================================
-- Query 2 — Atraso na entrega vs avaliação
-- Pergunta: Entregas atrasadas realmente pioram a nota do cliente?
-- ============================================================
SELECT
  CASE
    WHEN p.data_entrega_cliente > p.data_entrega_estimada THEN 'Atrasado'
    ELSE 'No prazo'
  END                              AS status_entrega,
  COUNT(*)                         AS total_pedidos,
  ROUND(AVG(a.nota), 2)            AS media_avaliacao,
  ROUND(
    SUM(CASE WHEN a.nota <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
  )                                AS pct_notas_ruins
FROM pedidos p
JOIN avaliacoes a ON p.order_id = a.order_id
WHERE p.data_entrega_cliente IS NOT NULL
GROUP BY status_entrega;

-- ============================================================
-- Query 3 — Top categorias por receita
-- Pergunta: Quais categorias de produto geram mais receita?
-- ============================================================
SELECT
  COALESCE(c.nome_en, pr.categoria) AS categoria,
  COUNT(DISTINCT ip.order_id)        AS total_pedidos,
  ROUND(SUM(ip.preco), 2)            AS receita_total,
  ROUND(AVG(ip.preco), 2)            AS preco_medio,
  ROUND(AVG(av.nota), 2)             AS media_avaliacao
FROM itens_pedido ip
JOIN produtos pr        ON ip.product_id = pr.product_id
LEFT JOIN categorias c  ON pr.categoria  = c.nome_pt
LEFT JOIN avaliacoes av ON ip.order_id   = av.order_id
GROUP BY categoria
ORDER BY receita_total DESC
LIMIT 15;

-- ============================================================
-- Query 4 — CTE: tempo médio de entrega por estado
-- Pergunta: Qual estado tem a logística mais rápida?
-- ============================================================
WITH tempo_entrega AS (
  SELECT
    cl.estado,
    p.order_id,
    DATEDIFF(
      p.data_entrega_cliente,
      p.data_compra
    ) AS dias_ate_entrega
  FROM pedidos p
  JOIN clientes cl ON p.customer_id = cl.customer_id
  WHERE p.data_entrega_cliente IS NOT NULL
    AND p.status = 'delivered'
)
SELECT
  estado,
  COUNT(*)                        AS total_pedidos,
  ROUND(AVG(dias_ate_entrega), 1) AS media_dias,
  MIN(dias_ate_entrega)           AS entrega_mais_rapida,
  MAX(dias_ate_entrega)           AS entrega_mais_lenta
FROM tempo_entrega
GROUP BY estado
ORDER BY media_dias;

-- ============================================================
-- Query 5 — Window Function: ranking de vendedores
-- Pergunta: Qual o ranking de vendedores por receita dentro de cada estado?
-- ============================================================
SELECT
  v.estado,
  v.seller_id,
  ROUND(SUM(ip.preco), 2)                AS receita_total,
  RANK() OVER (
    PARTITION BY v.estado
    ORDER BY SUM(ip.preco) DESC
  )                                      AS ranking_no_estado
FROM itens_pedido ip
JOIN vendedores v ON ip.seller_id = v.seller_id
GROUP BY v.estado, v.seller_id
ORDER BY v.estado, ranking_no_estado
LIMIT 50;
