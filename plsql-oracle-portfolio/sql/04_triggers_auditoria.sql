-- =====================================================================
-- 04_triggers_auditoria.sql — Auditoria de mudanças de status
-- Demonstra: trigger AFTER UPDATE OF, :OLD/:NEW, WHEN
-- =====================================================================

CREATE OR REPLACE TRIGGER trg_transacoes_auditoria
AFTER INSERT OR UPDATE OF status ON transacoes
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO transacoes_auditoria (transacao_id, status_antigo, status_novo)
    VALUES (:NEW.transacao_id, NULL, :NEW.status);
  ELSIF :OLD.status <> :NEW.status THEN
    INSERT INTO transacoes_auditoria (transacao_id, status_antigo, status_novo)
    VALUES (:NEW.transacao_id, :OLD.status, :NEW.status);
  END IF;
END;
/
