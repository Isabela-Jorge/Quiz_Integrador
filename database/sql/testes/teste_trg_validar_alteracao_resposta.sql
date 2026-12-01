
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TESTE: trg_validar_alteracao_resposta
--
-- Registra os resultados dos testes manuais da trigger.
-- ============================================================

USE quiz_ds_db;

-- Confirma que a trigger esta instalada
SHOW TRIGGERS
WHERE `Table` = 'resposta_aluno';

-- ============================================================
-- RESULTADOS DOS TESTES MANUAIS
-- ============================================================

-- TESTE 1: Tentativa FINALIZADA
-- UPDATE bloqueado com Error Code 1644.
-- Resultado: APROVADO.

-- TESTE 2: Tentativa EM_ANDAMENTO
-- UPDATE executado sem erros.
-- Rows matched: 1, Changed: 0, Warnings: 0.
-- Resultado: APROVADO.

-- TESTE 3: ROLLBACK
-- Tentativa e resposta temporarias removidas.
-- Resultado: APROVADO.
