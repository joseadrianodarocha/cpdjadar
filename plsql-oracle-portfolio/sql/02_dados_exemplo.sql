-- =====================================================================
-- 02_dados_exemplo.sql — Massa de dados fictícia para demonstração
-- =====================================================================

INSERT INTO clientes (nome, documento, email) VALUES
  ('Cliente Exemplo Um',   '11111111111', 'um@exemplo.com.br');
INSERT INTO clientes (nome, documento, email) VALUES
  ('Cliente Exemplo Dois', '22222222222', 'dois@exemplo.com.br');
INSERT INTO clientes (nome, documento, email) VALUES
  ('Cliente Exemplo Tres', '33333333333', 'tres@exemplo.com.br');

INSERT INTO cartoes (cliente_id, numero_mascarado, limite_total, limite_usado)
SELECT cliente_id, '**** **** **** 1001', 5000, 0
  FROM clientes WHERE documento = '11111111111';

INSERT INTO cartoes (cliente_id, numero_mascarado, limite_total, limite_usado)
SELECT cliente_id, '**** **** **** 2002', 2000, 1800
  FROM clientes WHERE documento = '22222222222';

INSERT INTO cartoes (cliente_id, numero_mascarado, limite_total, limite_usado, status)
SELECT cliente_id, '**** **** **** 3003', 10000, 0, 'BLOQUEADO'
  FROM clientes WHERE documento = '33333333333';

COMMIT;
