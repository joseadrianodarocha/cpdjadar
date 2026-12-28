-- =====================================================================
-- 03_pkg_transacoes.sql — Package principal de autorização
-- Demonstra: spec/body, exceções próprias, SELECT ... FOR UPDATE,
--            BULK COLLECT/FORALL, funções e procedures públicas/privadas
-- =====================================================================

CREATE OR REPLACE PACKAGE pkg_transacoes AS

  -- Códigos de erro da aplicação (faixa -20000 a -20999)
  e_cartao_inexistente EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cartao_inexistente, -20001);
  e_cartao_inativo EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cartao_inativo, -20002);
  e_limite_insuficiente EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_limite_insuficiente, -20003);
  e_valor_invalido EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_valor_invalido, -20004);

  -- Autoriza uma transação, debitando o limite do cartão.
  -- Levanta exceção de negócio em caso de recusa.
  PROCEDURE autorizar(
    p_cartao_id    IN  cartoes.cartao_id%TYPE,
    p_valor        IN  transacoes.valor%TYPE,
    p_moeda        IN  transacoes.moeda%TYPE DEFAULT 'BRL',
    p_id_transacao OUT transacoes.transacao_id%TYPE
  );

  -- Estorna uma transação autorizada, devolvendo o limite.
  PROCEDURE estornar(p_transacao_id IN transacoes.transacao_id%TYPE);

  -- Limite disponível atual do cartão.
  FUNCTION limite_disponivel(p_cartao_id IN cartoes.cartao_id%TYPE)
    RETURN NUMBER;

  -- Processa em lote as transações pendentes antigas (expira > 24h).
  -- Retorna a quantidade processada. Demonstra BULK COLLECT + FORALL.
  FUNCTION expirar_pendentes(p_horas IN NUMBER DEFAULT 24) RETURN NUMBER;

END pkg_transacoes;
/

CREATE OR REPLACE PACKAGE BODY pkg_transacoes AS

  -- Gera um código de autorização pseudoaleatório de 6 dígitos.
  FUNCTION gerar_codigo_autorizacao RETURN VARCHAR2 IS
  BEGIN
    RETURN LPAD(TRUNC(DBMS_RANDOM.VALUE(0, 999999)), 6, '0');
  END gerar_codigo_autorizacao;

  FUNCTION limite_disponivel(p_cartao_id IN cartoes.cartao_id%TYPE)
    RETURN NUMBER IS
    v_disponivel NUMBER;
  BEGIN
    SELECT limite_total - limite_usado
      INTO v_disponivel
      FROM cartoes
     WHERE cartao_id = p_cartao_id;
    RETURN v_disponivel;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Cartao inexistente: ' || p_cartao_id);
  END limite_disponivel;

  PROCEDURE autorizar(
    p_cartao_id    IN  cartoes.cartao_id%TYPE,
    p_valor        IN  transacoes.valor%TYPE,
    p_moeda        IN  transacoes.moeda%TYPE DEFAULT 'BRL',
    p_id_transacao OUT transacoes.transacao_id%TYPE
  ) IS
    v_status       cartoes.status%TYPE;
    v_disponivel   NUMBER;
  BEGIN
    IF p_valor IS NULL OR p_valor <= 0 THEN
      RAISE_APPLICATION_ERROR(-20004, 'Valor invalido: ' || p_valor);
    END IF;

    -- Trava a linha do cartão para evitar corrida entre autorizações
    -- simultâneas consumindo o mesmo limite.
    BEGIN
      SELECT status, limite_total - limite_usado
        INTO v_status, v_disponivel
        FROM cartoes
       WHERE cartao_id = p_cartao_id
         FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Cartao inexistente: ' || p_cartao_id);
    END;

    IF v_status <> 'ATIVO' THEN
      INSERT INTO transacoes (cartao_id, valor, moeda, status, motivo_recusa,
                              processado_em)
      VALUES (p_cartao_id, p_valor, p_moeda, 'RECUSADA',
              'Cartao ' || v_status, SYSTIMESTAMP)
      RETURNING transacao_id INTO p_id_transacao;
      COMMIT;
      RAISE_APPLICATION_ERROR(-20002, 'Cartao inativo: ' || v_status);
    END IF;

    IF p_valor > v_disponivel THEN
      INSERT INTO transacoes (cartao_id, valor, moeda, status, motivo_recusa,
                              processado_em)
      VALUES (p_cartao_id, p_valor, p_moeda, 'RECUSADA',
              'Limite insuficiente', SYSTIMESTAMP)
      RETURNING transacao_id INTO p_id_transacao;
      COMMIT;
      RAISE_APPLICATION_ERROR(-20003,
        'Limite insuficiente. Disponivel: ' || v_disponivel);
    END IF;

    INSERT INTO transacoes (cartao_id, valor, moeda, status,
                            codigo_autorizacao, processado_em)
    VALUES (p_cartao_id, p_valor, p_moeda, 'AUTORIZADA',
            gerar_codigo_autorizacao, SYSTIMESTAMP)
    RETURNING transacao_id INTO p_id_transacao;

    UPDATE cartoes
       SET limite_usado = limite_usado + p_valor
     WHERE cartao_id = p_cartao_id;

    COMMIT;
  END autorizar;

  PROCEDURE estornar(p_transacao_id IN transacoes.transacao_id%TYPE) IS
    v_cartao_id transacoes.cartao_id%TYPE;
    v_valor     transacoes.valor%TYPE;
    v_status    transacoes.status%TYPE;
  BEGIN
    SELECT cartao_id, valor, status
      INTO v_cartao_id, v_valor, v_status
      FROM transacoes
     WHERE transacao_id = p_transacao_id
       FOR UPDATE;

    IF v_status <> 'AUTORIZADA' THEN
      RAISE_APPLICATION_ERROR(-20005,
        'Somente transacoes AUTORIZADAS podem ser estornadas. Status: '
        || v_status);
    END IF;

    UPDATE transacoes
       SET status = 'ESTORNADA', processado_em = SYSTIMESTAMP
     WHERE transacao_id = p_transacao_id;

    UPDATE cartoes
       SET limite_usado = GREATEST(limite_usado - v_valor, 0)
     WHERE cartao_id = v_cartao_id;

    COMMIT;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20006,
        'Transacao inexistente: ' || p_transacao_id);
  END estornar;

  FUNCTION expirar_pendentes(p_horas IN NUMBER DEFAULT 24) RETURN NUMBER IS
    TYPE t_ids IS TABLE OF transacoes.transacao_id%TYPE;
    v_ids t_ids;
  BEGIN
    SELECT transacao_id
      BULK COLLECT INTO v_ids
      FROM transacoes
     WHERE status = 'PENDENTE'
       AND criado_em < SYSTIMESTAMP - NUMTODSINTERVAL(p_horas, 'HOUR');

    IF v_ids.COUNT = 0 THEN
      RETURN 0;
    END IF;

    FORALL i IN 1 .. v_ids.COUNT
      UPDATE transacoes
         SET status = 'RECUSADA',
             motivo_recusa = 'Expirada sem processamento',
             processado_em = SYSTIMESTAMP
       WHERE transacao_id = v_ids(i);

    COMMIT;
    RETURN v_ids.COUNT;
  END expirar_pendentes;

END pkg_transacoes;
/
