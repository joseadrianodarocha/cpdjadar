-- =====================================================================
-- 07_jobs.sql — Job agendado de expiração de pendentes
-- Demonstra: DBMS_SCHEDULER com repeat_interval
-- =====================================================================

BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_EXPIRAR_PENDENTES',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'DECLARE v NUMBER; BEGIN
                          v := pkg_transacoes.expirar_pendentes(24);
                        END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=HOURLY; INTERVAL=1',
    enabled         => TRUE,
    comments        => 'Expira transacoes PENDENTES com mais de 24h'
  );
END;
/

-- Para remover:
-- BEGIN DBMS_SCHEDULER.DROP_JOB('JOB_EXPIRAR_PENDENTES'); END;
