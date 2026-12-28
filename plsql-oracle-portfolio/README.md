# PL/SQL Oracle — Portfólio

Projeto de exemplo de **José Adriano da Rocha**, Analista de TI III com especialidade em PL/SQL Oracle e engenharia de software, com experiência em sistemas de pagamentos digitais, integrações com APIs REST e autorizadores.

> Código autoral de demonstração, escrito para portfólio. Não contém código, dados ou regras de negócio de empregadores ou clientes.

## O que este projeto demonstra

Um mini sistema de **processamento de transações de pagamento** em Oracle Database, cobrindo as técnicas mais pedidas em vagas de PL/SQL:

| Técnica | Onde |
|---|---|
| Modelagem relacional, constraints, índices | `sql/01_schema.sql` |
| Packages com especificação e corpo separados | `sql/03_pkg_transacoes.sql` |
| Procedures, functions, cursores, `BULK COLLECT` / `FORALL` | `sql/03_pkg_transacoes.sql` |
| Tratamento de exceções e códigos de erro próprios | `sql/03_pkg_transacoes.sql` |
| Triggers de auditoria | `sql/04_triggers_auditoria.sql` |
| Views analíticas e funções analíticas (window functions) | `sql/05_views_analiticas.sql` |
| Integração REST a partir do Oracle (`UTL_HTTP` + JSON) | `sql/06_integracao_rest.sql` |
| Jobs agendados (`DBMS_SCHEDULER`) | `sql/07_jobs.sql` |
| Testes unitários em PL/SQL | `sql/08_testes.sql` |
| Tuning: plano de execução e índices | `docs/tuning.md` |

## Como executar

Pré-requisito: Oracle Database 19c+ (ou Oracle XE / Autonomous Database gratuito).

```sql
-- conectado como usuário com permissão de criar objetos
@sql/01_schema.sql
@sql/02_dados_exemplo.sql
@sql/03_pkg_transacoes.sql
@sql/04_triggers_auditoria.sql
@sql/05_views_analiticas.sql
@sql/06_integracao_rest.sql
@sql/07_jobs.sql
@sql/08_testes.sql
```

## Exemplo de uso

```sql
DECLARE
  v_id NUMBER;
BEGIN
  pkg_transacoes.autorizar(
    p_cartao_id => 1,
    p_valor     => 149.90,
    p_moeda     => 'BRL',
    p_id_transacao => v_id
  );
  DBMS_OUTPUT.PUT_LINE('Transação autorizada: ' || v_id);
END;
/
```

## Estrutura

```
plsql-oracle-portfolio/
├── README.md
├── sql/
│   ├── 01_schema.sql
│   ├── 02_dados_exemplo.sql
│   ├── 03_pkg_transacoes.sql
│   ├── 04_triggers_auditoria.sql
│   ├── 05_views_analiticas.sql
│   ├── 06_integracao_rest.sql
│   ├── 07_jobs.sql
│   └── 08_testes.sql
└── docs/
    └── tuning.md
```

## Sobre o autor

- LinkedIn: https://www.linkedin.com/in/jos%C3%A9-adriano-da-rocha/
- Certificação AWS Cloud Practitioner (2026)
- Formação em Engenharia de Software (UniCesumar)
