-- =====================================================================
-- 06_integracao_rest.sql — Chamada REST a partir do Oracle
-- Demonstra: UTL_HTTP, JSON_OBJECT/JSON_VALUE, tratamento de timeout
-- Observação: requer ACL de rede liberada para o host de destino
-- (DBMS_NETWORK_ACL_ADMIN) e, para HTTPS, wallet com certificados.
-- =====================================================================

CREATE OR REPLACE PACKAGE pkg_integracao_rest AS
  -- Consulta um autorizador externo fictício e retorna o status HTTP.
  -- p_url deve apontar para um endpoint de teste controlado.
  FUNCTION consultar_autorizador(
    p_url          IN VARCHAR2,
    p_transacao_id IN NUMBER,
    p_valor        IN NUMBER
  ) RETURN NUMBER;
END pkg_integracao_rest;
/

CREATE OR REPLACE PACKAGE BODY pkg_integracao_rest AS

  FUNCTION consultar_autorizador(
    p_url          IN VARCHAR2,
    p_transacao_id IN NUMBER,
    p_valor        IN NUMBER
  ) RETURN NUMBER IS
    v_req    UTL_HTTP.REQ;
    v_resp   UTL_HTTP.RESP;
    v_corpo  VARCHAR2(4000);
    v_status NUMBER;
  BEGIN
    -- Monta o payload JSON com as funções nativas do Oracle
    SELECT JSON_OBJECT(
             'transacao_id' VALUE p_transacao_id,
             'valor'        VALUE p_valor,
             'moeda'        VALUE 'BRL'
           )
      INTO v_corpo
      FROM DUAL;

    UTL_HTTP.SET_TRANSFER_TIMEOUT(10);  -- segundos

    v_req := UTL_HTTP.BEGIN_REQUEST(p_url, 'POST', 'HTTP/1.1');
    UTL_HTTP.SET_HEADER(v_req, 'Content-Type', 'application/json');
    UTL_HTTP.SET_HEADER(v_req, 'Content-Length', LENGTH(v_corpo));
    UTL_HTTP.WRITE_TEXT(v_req, v_corpo);

    v_resp   := UTL_HTTP.GET_RESPONSE(v_req);
    v_status := v_resp.status_code;
    UTL_HTTP.END_RESPONSE(v_resp);

    RETURN v_status;
  EXCEPTION
    WHEN UTL_HTTP.TRANSFER_TIMEOUT THEN
      RAISE_APPLICATION_ERROR(-20010, 'Timeout ao chamar o autorizador');
    WHEN OTHERS THEN
      -- Garante que a resposta seja encerrada mesmo em erro
      BEGIN
        UTL_HTTP.END_RESPONSE(v_resp);
      EXCEPTION
        WHEN OTHERS THEN NULL;
      END;
      RAISE;
  END consultar_autorizador;

END pkg_integracao_rest;
/
