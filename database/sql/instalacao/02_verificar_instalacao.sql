-- VERIFICACAO SOMENTE LEITURA: executar apos a instalacao.
USE quiz_ds_escola;
SELECT DATABASE() AS banco, VERSION() AS versao;
SELECT 'disciplina' AS item, COUNT(*) AS encontrado, 20 AS esperado FROM disciplina
UNION ALL SELECT 'quiz', COUNT(*), 20 FROM quiz
UNION ALL SELECT 'questao', COUNT(*), 1200 FROM questao
UNION ALL SELECT 'alternativa', COUNT(*), 4800 FROM alternativa;
-- As proximas consultas devem retornar ZERO linhas.
SELECT d.id, d.nome, COUNT(q.id) AS quizzes
FROM disciplina d LEFT JOIN quiz q ON q.disciplina_id=d.id
GROUP BY d.id,d.nome HAVING COUNT(q.id)<>1;
SELECT q.id, q.titulo, COUNT(p.id) AS questoes,
 SUM(p.dificuldade='FACIL') AS faceis,
 SUM(p.dificuldade='MEDIO') AS medias,
 SUM(p.dificuldade='DIFICIL') AS dificeis
FROM quiz q LEFT JOIN questao p ON p.quiz_id=q.id
GROUP BY q.id,q.titulo
HAVING COUNT(p.id)<>60 OR faceis<>20 OR medias<>20 OR dificeis<>20;
SELECT q.id, COUNT(a.id) AS alternativas, COALESCE(SUM(a.is_correta),0) AS corretas
FROM questao q LEFT JOIN alternativa a ON a.questao_id=q.id
GROUP BY q.id HAVING COUNT(a.id)<>4 OR COALESCE(SUM(a.is_correta),0)<>1;
SELECT id FROM questao WHERE tempo_limite_segundos<>15
 OR NOT ((dificuldade='FACIL' AND pontos=5)
 OR (dificuldade='MEDIO' AND pontos=10)
 OR (dificuldade='DIFICIL' AND pontos=15));
SELECT quiz_id,enunciado,COUNT(*) AS repeticoes FROM questao
GROUP BY quiz_id,enunciado HAVING COUNT(*)>1;
-- Inventario esperado: 8 tabelas; avatar e iniciada_em; 3 procedures da aplicacao + instalador; 2 triggers.
SELECT TABLE_NAME FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME;
SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND ((TABLE_NAME='usuario' AND COLUMN_NAME='avatar')
 OR (TABLE_NAME='tentativa_questao' AND COLUMN_NAME='iniciada_em'));
SELECT ROUTINE_NAME FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA=DATABASE() ORDER BY ROUTINE_NAME;
SELECT TRIGGER_NAME FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME;
-- Cadastrar o primeiro usuario pela tela, depois consultar os IDs atuais (nao reutilizar IDs 14/9 dos testes antigos).
SELECT d.id AS materiaId,d.nome,d.modulo,q.id AS quizId
FROM disciplina d JOIN quiz q ON q.disciplina_id=d.id ORDER BY d.modulo,d.nome;
