
-- ============================================================
-- PROJETO: Quiz Integrador
-- ARQUIVO: teste_sorteio_questoes.sql
-- REQUISITOS: RF04 e RF14
--
-- OBJETIVO:
-- Testar o sorteio e a numeração de 10 questões
-- sem modificar os dados do banco.
--
-- OBSERVAÇÃO:
-- O registro definitivo das questões sorteadas
-- será realizado na integração com o backend.
-- ============================================================

USE quiz_ds_db;


-- ============================================================
-- TESTE 01 - SORTEIO INICIAL
-- REQUISITO: RF04
--
-- OBJETIVO:
-- Verificar se 10 questões são sorteadas
-- e numeradas de 1 até 10.
-- ============================================================

-- Define o quiz utilizado no teste.
SET @quiz_id = 26;

SELECT
    -- Numera as questões sorteadas.
    ROW_NUMBER() OVER (
        ORDER BY sorteio.posicao_aleatoria
    ) AS ordem,

    sorteio.id AS questao_id

FROM (
    -- Seleciona 10 questões aleatórias.
    SELECT
        id,
        RAND() AS posicao_aleatoria
    FROM questao
    WHERE quiz_id = @quiz_id
    ORDER BY posicao_aleatoria
    LIMIT 10
) AS sorteio;


-- ============================================================
-- TESTE 02 - SORTEIO PARA REFAZER
-- REQUISITO: RF14
--
-- OBJETIVO:
-- Sortear 10 questões sem repetir as questões
-- registradas na tentativa anterior.
-- ============================================================

-- Define o quiz e a tentativa anterior.
SET @quiz_id = 26;
SET @tentativa_anterior_id = 12;

SELECT
    -- Numera as questões sorteadas.
    ROW_NUMBER() OVER (
        ORDER BY sorteio.posicao_aleatoria
    ) AS ordem,

    sorteio.id AS questao_id

FROM (
    -- Sorteia questões do quiz informado.
    SELECT
        q.id,
        RAND() AS posicao_aleatoria

    FROM questao AS q

    WHERE q.quiz_id = @quiz_id

    -- Exclui as questões da tentativa anterior.
    AND NOT EXISTS (
        SELECT 1
        FROM tentativa_questao AS tq
        WHERE tq.questao_id = q.id
          AND tq.tentativa_id = @tentativa_anterior_id
    )

    -- Embaralha as questões disponíveis.
    ORDER BY posicao_aleatoria

    -- Seleciona somente 10 questões.
    LIMIT 10

) AS sorteio;
