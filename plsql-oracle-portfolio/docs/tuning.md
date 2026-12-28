# Tuning — notas de performance

## Consulta crítica: extrato por cartão

```sql
SELECT *
  FROM transacoes
 WHERE cartao_id = :cartao
 ORDER BY criado_em DESC
 FETCH FIRST 50 ROWS ONLY;
```

Sem índice, o Oracle faz **TABLE ACCESS FULL** em `transacoes` e ordena o
resultado. Com o índice composto abaixo, a leitura vira **INDEX RANGE SCAN**
já na ordem pedida, sem etapa de SORT:

```sql
CREATE INDEX ix_transacoes_cartao_data
  ON transacoes (cartao_id, criado_em DESC);
```

Verificação:

```sql
EXPLAIN PLAN FOR
SELECT * FROM transacoes
 WHERE cartao_id = 1
 ORDER BY criado_em DESC
 FETCH FIRST 50 ROWS ONLY;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```

## Processamento em lote

`pkg_transacoes.expirar_pendentes` usa `BULK COLLECT` + `FORALL` para
trocar N idas e vindas PL/SQL ↔ SQL por duas operações em lote, reduzindo
o custo de *context switch* em volumes grandes.

## Concorrência

A autorização usa `SELECT ... FOR UPDATE` na linha do cartão. Isso
serializa autorizações simultâneas do mesmo cartão e impede que duas
transações consumam o mesmo limite — ao custo de bloquear apenas aquele
cartão, não a tabela.

## Boas práticas aplicadas

- Variáveis ancoradas com `%TYPE` para acompanhar mudanças de schema.
- Exceções de negócio com códigos próprios (`-20001` a `-20010`).
- Constraints no banco como última linha de defesa (status, valores,
  limite usado ≤ limite total), mesmo com validação no PL/SQL.
- Auditoria por trigger, sem depender de a aplicação lembrar de gravar.
