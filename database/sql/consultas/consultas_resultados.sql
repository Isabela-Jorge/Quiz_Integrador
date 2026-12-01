-- ============================================================
-- PROJETO: Quiz Integrador
-- CONSULTAS: Resultados das tentativas
-- ============================================================

USE quiz_ds_db;

-- ============================================================
-- CONSULTA 01 - RESULTADO DE UMA TENTATIVA
-- ============================================================

-- Substituir pelo ID de uma tentativa existente
SET @tentativa_id = 6;

SELECT
    t.id AS tentativa_id,
    t.usuario_id,
    q.titulo AS quiz,
    q.disciplina_id AS materiaId,
    t.status,
    t.pontuacao_total,
    t.data_hora_inicio,
    t.data_hora_fim,

    TIMESTAMPDIFF(
        SECOND,
        t.data_hora_inicio,
        t.data_hora_fim
    ) AS tempo_gasto_segundos,

    -- Conta somente questões com alternativa selecionada.
    -- Registros de tempo esgotado possuem alternativa NULL.
    COUNT(r.alternativa_escolhida_id) AS questoes_respondidas,

    COALESCE(SUM(
        CASE
            WHEN a.is_correta = TRUE THEN 1
            ELSE 0
        END
    ), 0) AS total_acertos,

    COALESCE(SUM(
        CASE
            WHEN a.is_correta = FALSE THEN 1
            ELSE 0
        END
    ), 0) AS total_erros

FROM tentativa t

INNER JOIN quiz q
    ON q.id = t.quiz_id

LEFT JOIN resposta_aluno r
    ON r.tentativa_id = t.id
   AND r.quiz_id = t.quiz_id

LEFT JOIN alternativa a
    ON a.id = r.alternativa_escolhida_id
   AND a.questao_id = r.questao_id

WHERE t.id = @tentativa_id

GROUP BY
    t.id,
    t.usuario_id,
    q.titulo,
    q.disciplina_id,
    t.status,
    t.pontuacao_total,
    t.data_hora_inicio,
    t.data_hora_fim;
    

-- ============================================================
-- CONSULTA 02 - DETALHAMENTO DAS QUESTÕES
--
-- OBJETIVO:
-- Consultar todas as questões sorteadas para
-- uma tentativa, incluindo aquelas sem resposta.
--
-- REQUISITOS: RF11, RF12, RF13 e RF15
--
-- A consulta utiliza @tentativa_id, definido
-- anteriormente no arquivo.
--
-- Não modifica nenhum registro do banco.
-- ============================================================

SET @tentativa_id = 12;

SELECT
    tq.ordem,
    q.id AS questao_id,
    q.enunciado,

    -- Verifica se a alternativa escolhida está correta.
    -- Sem resposta, o resultado será falso (0).
    CASE
        WHEN a.is_correta = TRUE THEN TRUE
        ELSE FALSE
    END AS correta

FROM tentativa_questao AS tq

-- Recupera o enunciado da questão sorteada.
INNER JOIN questao AS q
    ON q.id = tq.questao_id
   AND q.quiz_id = tq.quiz_id

-- Recupera a resposta, quando existir.
LEFT JOIN resposta_aluno AS r
    ON r.tentativa_id = tq.tentativa_id
   AND r.quiz_id = tq.quiz_id
   AND r.questao_id = tq.questao_id

-- Verifica se a alternativa escolhida é correta.
LEFT JOIN alternativa AS a
    ON a.id = r.alternativa_escolhida_id
   AND a.questao_id = r.questao_id

-- Filtra a tentativa que queremos consultar.
WHERE tq.tentativa_id = @tentativa_id

-- Mantém a ordem original do sorteio.
ORDER BY tq.ordem;

