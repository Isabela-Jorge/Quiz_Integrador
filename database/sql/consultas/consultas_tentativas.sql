
-- ============================================================
-- PROJETO: Quiz Integrador
-- ARQUIVO: consultas_tentativas.sql
--
-- OBJETIVO:
-- Consultar tentativas e respostas dos alunos.
--
-- REQUISITOS RELACIONADOS:
-- RF04 - Iniciar quiz
-- RF14 - Refazer quiz
-- RF15 - Registrar acertos e erros
-- RF19 - Consultar desempenho dos alunos
--
-- OBSERVAÇÃO:
-- Estas consultas apenas leem informações.
-- Não inserem, atualizam ou excluem registros.
-- ============================================================

USE quiz_ds_db;


-- ============================================================
-- CONSULTA 01 - TENTATIVAS EM ANDAMENTO
--
-- OBJETIVO:
-- Identificar tentativas que ainda não foram finalizadas.
-- ============================================================

SELECT
    id AS tentativa_id,
    usuario_id,
    quiz_id,
    data_hora_inicio,
    status
FROM tentativa

-- Filtra somente tentativas em andamento.
WHERE status = 'EM_ANDAMENTO'

-- Exibe as mais recentes primeiro.
ORDER BY data_hora_inicio DESC, id DESC;


-- ============================================================
-- CONSULTA 02 - RESPOSTAS DE UMA TENTATIVA
--
-- OBJETIVO:
-- Recuperar as questões e alternativas escolhidas
-- pelo aluno em uma tentativa específica.
-- ============================================================

-- ID da tentativa que desejamos consultar.
SET @tentativa_id = 6;

SELECT
    ra.tentativa_id,
    ra.questao_id,
    q.enunciado,
    ra.alternativa_escolhida_id

FROM resposta_aluno AS ra

-- Relaciona cada resposta à sua questão.
INNER JOIN questao AS q
    ON q.id = ra.questao_id
   AND q.quiz_id = ra.quiz_id

-- Consulta somente a tentativa informada.
WHERE ra.tentativa_id = @tentativa_id

ORDER BY ra.questao_id;


-- ============================================================
-- CONSULTA 03 - TENTATIVAS DE UM ALUNO
--
-- OBJETIVO:
-- Consultar as tentativas realizadas pelo aluno,
-- incluindo pontuação, status e datas.
-- ============================================================

-- ID do aluno que desejamos consultar.
SET @usuario_id = 7;

SELECT
    id AS tentativa_id,
    quiz_id,
    pontuacao_total,
    status,
    data_hora_inicio,
    data_hora_fim

FROM tentativa

-- Filtra somente as tentativas do aluno.
WHERE usuario_id = @usuario_id

-- Organiza pelas tentativas mais recentes.
ORDER BY data_hora_inicio DESC, id DESC;


-- ============================================================
-- CONSULTA 04 - TENTATIVA MAIS RECENTE DE UM QUIZ
-- REQUISITO: RF14
--
-- OBJETIVO:
-- Identificar a tentativa mais recente do aluno
-- em um quiz específico.
--
-- IMPORTANTE:
-- A consulta identifica a tentativa mais recente.
-- A regra de substituição será tratada pelo backend.
-- ============================================================

-- Define o aluno e o quiz que serão consultados.
SET @usuario_id = 7;
SET @quiz_id = 26;

SELECT
    id AS tentativa_id,
    usuario_id,
    quiz_id,
    data_hora_inicio,
    status

FROM tentativa

-- Filtra pelo aluno e pelo quiz.
WHERE usuario_id = @usuario_id
  AND quiz_id = @quiz_id

-- Coloca a tentativa mais recente primeiro.
ORDER BY data_hora_inicio DESC, id DESC

-- Retorna somente uma tentativa.
LIMIT 1;
