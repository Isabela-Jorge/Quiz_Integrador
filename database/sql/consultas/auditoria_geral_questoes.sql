-- ============================================================
-- PROJETO: QUIZ INTEGRADOR
-- AUDITORIA GERAL DAS QUESTOES
--
-- Verifica a quantidade de questoes e alternativas
-- cadastradas em cada quiz.
-- ============================================================

USE quiz_ds_db;

SELECT
    -- ID do quiz
    q.id AS quiz_id,

    -- Nome e modulo da disciplina
    d.nome AS disciplina,
    d.modulo,

    -- Conta as questoes sem repetir IDs
    COUNT(DISTINCT qu.id) AS total_questoes,

    -- Conta somente as questoes faceis
    COUNT(DISTINCT CASE
        WHEN qu.dificuldade = 'FACIL' THEN qu.id
    END) AS faceis,

    -- Conta somente as questoes medias
    COUNT(DISTINCT CASE
        WHEN qu.dificuldade = 'MEDIO' THEN qu.id
    END) AS medias,

    -- Conta somente as questoes dificeis
    COUNT(DISTINCT CASE
        WHEN qu.dificuldade = 'DIFICIL' THEN qu.id
    END) AS dificeis,

    -- Conta todas as alternativas
    COUNT(a.id) AS total_alternativas,

    -- Soma as alternativas corretas (TRUE = 1)
    -- COALESCE troca NULL por zero
    COALESCE(SUM(a.is_correta), 0) AS total_corretas

-- Tabela principal da consulta
FROM quiz q

-- Relaciona o quiz com sua disciplina
INNER JOIN disciplina d
    ON d.id = q.disciplina_id

-- Busca as questoes, mesmo que o quiz esteja vazio
LEFT JOIN questao qu
    ON qu.quiz_id = q.id

-- Busca as alternativas de cada questao
LEFT JOIN alternativa a
    ON a.questao_id = qu.id

-- Agrupa os resultados por quiz
GROUP BY
    q.id,
    d.nome,
    d.modulo

-- Organiza por modulo e nome da disciplina
ORDER BY
    d.modulo,
    d.nome;

-- ============================================================
-- ETAPA 02 - VERIFICAR INCONSISTENCIAS POR QUESTAO
-- ============================================================

SELECT
    -- Identifica o quiz e a questao
    q.id AS quiz_id,
    qu.id AS questao_id,
    qu.enunciado,

    -- Conta as alternativas da questao
    COUNT(a.id) AS total_alternativas,

    -- Conta quantas estao corretas
    COALESCE(SUM(a.is_correta), 0) AS total_corretas

FROM quiz q

-- Relaciona quizzes e questoes
INNER JOIN questao qu
    ON qu.quiz_id = q.id

-- Inclui questoes sem alternativas
LEFT JOIN alternativa a
    ON a.questao_id = qu.id

-- Agrupa por questao
GROUP BY
    q.id,
    qu.id,
    qu.enunciado

-- Mostra somente questoes com problemas
HAVING COUNT(a.id) <> 4
    OR COALESCE(SUM(a.is_correta), 0) <> 1

-- Organiza os resultados
ORDER BY
    q.id,
    qu.id;

-- ============================================================
-- ETAPA 03 - VALIDAR PONTUACAO E TEMPO DAS QUESTOES
-- ============================================================

SELECT
    -- Identifica o quiz e a questao
    quiz_id,
    id AS questao_id,
    dificuldade,
    pontos,
    tempo_limite_segundos

FROM questao

-- Mostra apenas questoes fora do padrao
WHERE
    (dificuldade = 'FACIL' AND pontos <> 5)
    OR (dificuldade = 'MEDIO' AND pontos <> 10)
    OR (dificuldade = 'DIFICIL' AND pontos <> 15)
    OR dificuldade IS NULL
    OR dificuldade NOT IN ('FACIL', 'MEDIO', 'DIFICIL')
    OR pontos IS NULL
    OR tempo_limite_segundos IS NULL
    OR tempo_limite_segundos <> 15

-- Organiza por quiz e questao
ORDER BY
    quiz_id,
    id;
