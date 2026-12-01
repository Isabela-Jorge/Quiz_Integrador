
-- ============================================================
-- PROJETO: Quiz Integrador
-- ARQUIVO: consultas_sorteio_questoes.sql
--
-- OBJETIVO:
-- Realizar o sorteio de 10 questões por quiz.
--
-- REQUISITOS:
-- RF04 - Iniciar quiz com 10 questões.
-- RF14 - Refazer quiz com questões aleatórias,
--        sem repetir as da tentativa anterior.
--
-- OBSERVAÇÃO:
-- Estas consultas apenas selecionam dados.
-- Não inserem, atualizam ou excluem registros.
-- ============================================================

USE quiz_ds_db;


-- ============================================================
-- CONSULTA 01 - SORTEIO INICIAL DO QUIZ
-- REQUISITO: RF04
--
-- OBJETIVO:
-- Selecionar 10 questões aleatórias do quiz.
-- Utilizada quando o aluno inicia o quiz.
-- ============================================================

-- Define o quiz que será utilizado.
SET @quiz_id = 26;

SELECT
    q.id AS questao_id,
    q.enunciado,
    q.dificuldade,
    q.pontos

-- Busca as questões cadastradas.
FROM questao AS q

-- Filtra pelo quiz selecionado.
WHERE q.quiz_id = @quiz_id

-- Embaralha as questões.
ORDER BY RAND()

-- Retorna somente 10 questões.
LIMIT 10;


-- ============================================================
-- CONSULTA 02 - QUESTÕES DA TENTATIVA ANTERIOR
-- REQUISITO: RF14
--
-- OBJETIVO:
-- Identificar as questões utilizadas na tentativa
-- anterior para evitar repetições no novo sorteio.
-- ============================================================

-- Define a tentativa anterior.
SET @tentativa_anterior_id = 12;

SELECT
    tq.questao_id,
    tq.ordem

-- Consulta as questões registradas.
FROM tentativa_questao AS tq

-- Filtra somente a tentativa anterior.
WHERE tq.tentativa_id = @tentativa_anterior_id

-- Organiza pela sequência de apresentação.
ORDER BY tq.ordem;


-- ============================================================
-- CONSULTA 03 - SORTEIO PARA REFAZER O QUIZ
-- REQUISITO: RF14
--
-- OBJETIVO:
-- Sortear 10 questões aleatórias sem repetir
-- nenhuma questão da tentativa anterior.
--
-- IMPORTANTE:
-- O backend deverá identificar automaticamente
-- a tentativa anterior do aluno.
-- ============================================================

-- Define o quiz e a tentativa anterior.
SET @quiz_id = 26;
SET @tentativa_anterior_id = 12;

SELECT
    q.id AS questao_id,
    q.enunciado,
    q.dificuldade,
    q.pontos

FROM questao AS q

-- Seleciona somente questões do quiz informado.
WHERE q.quiz_id = @quiz_id

-- Exclui questões da tentativa anterior.
AND NOT EXISTS (

    -- Verifica se a questão foi utilizada antes.
    SELECT 1

    FROM tentativa_questao AS tq

    WHERE tq.questao_id = q.id

      -- Considera somente a tentativa anterior.
      AND tq.tentativa_id = @tentativa_anterior_id
)

-- Embaralha as questões disponíveis.
ORDER BY RAND()

-- Retorna 10 questões.
LIMIT 10;
