-- =====================================================================
-- 05_views_analiticas.sql — Consultas analíticas
-- Demonstra: views, agregações, CASE, funções analíticas (window)
-- =====================================================================

-- Resumo diário por status
CREATE OR REPLACE VIEW vw_resumo_diario AS
SELECT TRUNC(criado_em)                    AS dia,
       status,
       COUNT(*)                            AS qtd_transacoes,
       SUM(valor)                          AS valor_total,
       ROUND(AVG(valor), 2)                AS ticket_medio
  FROM transacoes
 GROUP BY TRUNC(criado_em), status;

-- Extrato do cliente com saldo acumulado de limite usado (window function)
CREATE OR REPLACE VIEW vw_extrato_cliente AS
SELECT c.nome,
       ca.numero_mascarado,
       t.transacao_id,
       t.criado_em,
       t.valor,
       t.status,
       SUM(CASE WHEN t.status = 'AUTORIZADA' THEN t.valor ELSE 0 END)
         OVER (PARTITION BY t.cartao_id ORDER BY t.criado_em
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
         AS acumulado_autorizado,
       RANK() OVER (PARTITION BY t.cartao_id ORDER BY t.valor DESC)
         AS ranking_valor_no_cartao
  FROM transacoes t
  JOIN cartoes ca ON ca.cartao_id = t.cartao_id
  JOIN clientes c ON c.cliente_id = ca.cliente_id;

-- Taxa de aprovação por cliente
CREATE OR REPLACE VIEW vw_taxa_aprovacao AS
SELECT c.cliente_id,
       c.nome,
       COUNT(*) AS total,
       SUM(CASE WHEN t.status = 'AUTORIZADA' THEN 1 ELSE 0 END) AS aprovadas,
       ROUND(100 * SUM(CASE WHEN t.status = 'AUTORIZADA' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS pct_aprovacao
  FROM clientes c
  JOIN cartoes ca ON ca.cliente_id = c.cliente_id
  JOIN transacoes t ON t.cartao_id = ca.cartao_id
 GROUP BY c.cliente_id, c.nome;
