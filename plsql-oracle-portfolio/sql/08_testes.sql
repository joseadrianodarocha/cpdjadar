-- =====================================================================
-- 08_testes.sql — Testes manuais/unitários simples em PL/SQL
-- Executar com SERVEROUTPUT ligado. Cada teste imprime OK ou FALHOU.
-- =====================================================================

SET SERVEROUTPUT ON

DECLARE
  v_cartao_ok      NUMBER;
  v_cartao_sem     NUMBER;
  v_cartao_bloq    NUMBER;
  v_transacao      NUMBER;
  v_disponivel     NUMBER;

  PROCEDURE afirmar(p_condicao BOOLEAN, p_nome VARCHAR2) IS
  BEGIN
    IF p_condicao THEN
      DBMS_OUTPUT.PUT_LINE('OK     - ' || p_nome);
    ELSE
      DBMS_OUTPUT.PUT_LINE('FALHOU - ' || p_nome);
    END IF;
  END;
BEGIN
  SELECT cartao_id INTO v_cartao_ok
    FROM cartoes WHERE numero_mascarado LIKE '%1001';
  SELECT cartao_id INTO v_cartao_sem
    FROM cartoes WHERE numero_mascarado LIKE '%2002';
  SELECT cartao_id INTO v_cartao_bloq
    FROM cartoes WHERE numero_mascarado LIKE '%3003';

  -- 1) Autorização dentro do limite
  pkg_transacoes.autorizar(v_cartao_ok, 100, 'BRL', v_transacao);
  afirmar(v_transacao IS NOT NULL, 'autoriza dentro do limite');

  v_disponivel := pkg_transacoes.limite_disponivel(v_cartao_ok);
  afirmar(v_disponivel = 4900, 'limite debitado apos autorizacao');

  -- 2) Estorno devolve o limite
  pkg_transacoes.estornar(v_transacao);
  v_disponivel := pkg_transacoes.limite_disponivel(v_cartao_ok);
  afirmar(v_disponivel = 5000, 'estorno devolve o limite');

  -- 3) Limite insuficiente levanta -20003
  BEGIN
    pkg_transacoes.autorizar(v_cartao_sem, 500, 'BRL', v_transacao);
    afirmar(FALSE, 'recusa por limite insuficiente');
  EXCEPTION
    WHEN pkg_transacoes.e_limite_insuficiente THEN
      afirmar(TRUE, 'recusa por limite insuficiente');
  END;

  -- 4) Cartão bloqueado levanta -20002
  BEGIN
    pkg_transacoes.autorizar(v_cartao_bloq, 10, 'BRL', v_transacao);
    afirmar(FALSE, 'recusa cartao bloqueado');
  EXCEPTION
    WHEN pkg_transacoes.e_cartao_inativo THEN
      afirmar(TRUE, 'recusa cartao bloqueado');
  END;

  -- 5) Valor inválido levanta -20004
  BEGIN
    pkg_transacoes.autorizar(v_cartao_ok, -1, 'BRL', v_transacao);
    afirmar(FALSE, 'recusa valor invalido');
  EXCEPTION
    WHEN pkg_transacoes.e_valor_invalido THEN
      afirmar(TRUE, 'recusa valor invalido');
  END;

  DBMS_OUTPUT.PUT_LINE('Testes concluidos.');
END;
/
