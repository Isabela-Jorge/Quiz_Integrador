
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TESTE: trg_validar_status_tentativa
--
-- Verifica o bloqueio e a permissao de respostas.
-- ============================================================

USE quiz_ds_db;

-- Consulta as tentativas existentes
SELECT
    id,
    quiz_id,
    status
FROM tentativa
ORDER BY id;

-- Confirma se a trigger esta instalada
SHOW TRIGGERS
WHERE `Table` = 'resposta_aluno';

-- ============================================================
-- RESULTADOS DOS TESTES MANUAIS
-- ============================================================

-- TESTE 1: Tentativa FINALIZADA
-- INSERT bloqueado com Error Code 1644.
-- Resultado: APROVADO.

-- TESTE 2: Tentativa EM_ANDAMENTO
-- INSERT executado com 1 row affected.
-- Resultado: APROVADO.

-- TESTE 3: ROLLBACK
-- Tentativa temporaria removida.
-- Resultado: APROVADO.
