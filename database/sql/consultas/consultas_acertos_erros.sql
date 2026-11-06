-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- CONSULTA: Acertos e erros por tentativa
--
-- REQUISITOS: RF15 e RF19
-- ============================================================

USE quiz_ds_db;

-- ID da tentativa que sera consultada
SET @tentativa_id = 6;

SELECT
    u.id AS aluno_id,
    u.nome AS aluno,
    t.id AS tentativa_id,
    q.id AS questao_id,
    q.enunciado AS questao,
    a.texto_alternativa AS resposta_escolhida,

    CASE
        WHEN a.is_correta = 1 THEN 'ACERTO'
        WHEN a.is_correta = 0 THEN 'ERRO'
        ELSE 'SEM RESPOSTA'
    END AS resultado

FROM resposta_aluno ra

INNER JOIN tentativa t
    ON t.id = ra.tentativa_id

INNER JOIN usuario u
    ON u.id = t.usuario_id

INNER JOIN questao q
    ON q.id = ra.questao_id
   AND q.quiz_id = ra.quiz_id

LEFT JOIN alternativa a
    ON a.id = ra.alternativa_escolhida_id
   AND a.questao_id = ra.questao_id

WHERE t.id = @tentativa_id

ORDER BY q.id;
