
-- ============================================================
-- PROJETO: Quiz Integrador
-- ARQUIVO: consultas_desempenho.sql
-- REQUISITOS: RF14 e RF19
--
-- OBJETIVO:
-- Consultar o desempenho dos alunos para o professor.
--
-- REGRAS:
-- 1. Exibir todos os alunos.
-- 2. Contabilizar acertos e erros.
-- 3. Considerar uma tentativa finalizada por quiz.
-- 4. Não duplicar resultados de quizzes refeitos.
--
-- OBSERVAÇÃO:
-- Esta consulta não modifica registros.
-- ============================================================

USE quiz_ds_db;


-- ============================================================
-- ETAPA 01 - IDENTIFICAR A ÚLTIMA TENTATIVA FINALIZADA
--
-- ROW_NUMBER():
-- Numera as tentativas por aluno e quiz.
--
-- A tentativa finalizada mais recente recebe 1.
-- ============================================================

WITH ultimas_tentativas AS (

    SELECT
        id,
        usuario_id,
        quiz_id,

        ROW_NUMBER() OVER (
            PARTITION BY usuario_id, quiz_id
            ORDER BY data_hora_fim DESC, id DESC
        ) AS numero

    FROM tentativa

    WHERE status = 'FINALIZADA'
),


-- ============================================================
-- ETAPA 02 - CONTABILIZAR ACERTOS E ERROS
--
-- SUM(CASE):
-- Soma os resultados das respostas registradas.
--
-- Respostas sem alternativa são contabilizadas
-- como erro quando o tempo esgota.
-- ============================================================

desempenho AS (

    SELECT
        t.usuario_id,

        SUM(
            CASE
                WHEN a.is_correta = TRUE THEN 1
                ELSE 0
            END
        ) AS acertos,

        SUM(
            CASE
                WHEN r.id IS NOT NULL
                 AND (
                     a.is_correta = FALSE
                     OR r.alternativa_escolhida_id IS NULL
                 )
                THEN 1
                ELSE 0
            END
        ) AS erros

    FROM ultimas_tentativas AS t

    LEFT JOIN resposta_aluno AS r
        ON r.tentativa_id = t.id
       AND r.quiz_id = t.quiz_id

    LEFT JOIN alternativa AS a
        ON a.id = r.alternativa_escolhida_id
       AND a.questao_id = r.questao_id

    -- Considera apenas a última tentativa por quiz.
    WHERE t.numero = 1

    GROUP BY t.usuario_id
)


-- ============================================================
-- ETAPA 03 - EXIBIR O DESEMPENHO DOS ALUNOS
--
-- LEFT JOIN:
-- Inclui alunos sem tentativas finalizadas.
--
-- COALESCE:
-- Exibe zero quando não existem respostas.
-- ============================================================

SELECT
    u.id AS alunoId,
    u.nome AS nome,

    COALESCE(d.acertos, 0) AS acertos,
    COALESCE(d.erros, 0) AS erros

FROM usuario AS u

LEFT JOIN desempenho AS d
    ON d.usuario_id = u.id

WHERE u.tipo = 'ALUNO'

ORDER BY u.nome, u.id;


-- ============================================================
-- CONSULTA 02 - DETALHAMENTO DO DESEMPENHO POR ALUNO
--
-- REQUISITO: RF19
--
-- OBJETIVO:
-- Consultar as questões respondidas por um aluno,
-- identificando a matéria e se houve acerto.
--
-- Considera somente a última tentativa finalizada
-- de cada quiz, conforme a regra de substituição.
--
-- Não modifica nenhum registro do banco.
-- ============================================================

-- ID do aluno que será consultado.
SET @aluno_id = 7;


-- ============================================================
-- ETAPA 01 - IDENTIFICAR AS TENTATIVAS VÁLIDAS
-- ============================================================

WITH ultimas_tentativas AS (

    SELECT
        id,
        usuario_id,
        quiz_id,

        ROW_NUMBER() OVER (
            PARTITION BY usuario_id, quiz_id
            ORDER BY data_hora_fim DESC, id DESC
        ) AS numero

    FROM tentativa

    WHERE status = 'FINALIZADA'
)


-- ============================================================
-- ETAPA 02 - CONSULTAR AS QUESTÕES RESPONDIDAS
-- ============================================================

SELECT
    u.id AS alunoId,
    u.nome AS nome,
    qu.enunciado,
    d.nome AS materia,

    -- Identifica se a resposta está correta.
    -- Alternativa NULL representa ausência de resposta.
    CASE
        WHEN a.is_correta = TRUE THEN TRUE
        ELSE FALSE
    END AS correta

FROM ultimas_tentativas AS t

INNER JOIN usuario AS u
    ON u.id = t.usuario_id

INNER JOIN quiz AS q
    ON q.id = t.quiz_id

INNER JOIN disciplina AS d
    ON d.id = q.disciplina_id

INNER JOIN resposta_aluno AS r
    ON r.tentativa_id = t.id
   AND r.quiz_id = t.quiz_id

INNER JOIN questao AS qu
    ON qu.id = r.questao_id
   AND qu.quiz_id = r.quiz_id

LEFT JOIN alternativa AS a
    ON a.id = r.alternativa_escolhida_id
   AND a.questao_id = r.questao_id

WHERE t.numero = 1
  AND u.id = @aluno_id
  AND u.tipo = 'ALUNO'

ORDER BY
    d.nome,
    qu.id;
