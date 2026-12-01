-- ============================================================
-- PROJETO: Quiz Integrador
-- ARQUIVO: consultas_ranking.sql
-- REFERÊNCIAS: RF22, RF23, RF24, RN12, RN13 e RN14
--
-- Ranking geral pela pontuação vigente de cada quiz.
-- ============================================================

USE quiz_ds_db;

-- Identifica a tentativa mais recente de cada aluno por quiz.
WITH ultimas_tentativas AS (
    SELECT
        usuario_id,
        quiz_id,
        pontuacao_total,
        status,
        ROW_NUMBER() OVER (
            PARTITION BY usuario_id, quiz_id
            ORDER BY data_hora_inicio DESC, id DESC
        ) AS numero
    FROM tentativa
),

-- Soma somente as tentativas vigentes que estão finalizadas.
pontuacoes AS (
    SELECT
        usuario_id,
        SUM(pontuacao_total) AS pontuacao
    FROM ultimas_tentativas
    WHERE numero = 1
      AND status = 'FINALIZADA'
    GROUP BY usuario_id
)

SELECT
    -- Alunos com a mesma pontuação recebem a mesma posição.
    RANK() OVER (
        ORDER BY COALESCE(p.pontuacao, 0) DESC
    ) AS posicao,

    u.id AS alunoId,
    u.nome,

    -- Inclui com zero pontos quem ainda não finalizou um quiz.
    COALESCE(p.pontuacao, 0) AS pontuacao

FROM usuario AS u

LEFT JOIN pontuacoes AS p
    ON p.usuario_id = u.id

WHERE u.tipo = 'ALUNO'

-- Nome e ID organizam a exibição entre empatados.
-- A posição continua sendo calculada somente pela pontuação.
ORDER BY posicao, u.nome, u.id;