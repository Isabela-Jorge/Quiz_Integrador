-- Altera o prazo das questões de 15 para 30 segundos.
-- Executar uma única vez no banco de destino selecionado.
-- Já aplicada em quiz_ds_escola.
-- Conferir o nome do CHECK antes de aplicar em outro banco.

SELECT DATABASE() AS banco_destino;

ALTER TABLE questao
    DROP CHECK questao_chk_2,
    ADD CONSTRAINT questao_chk_2
        CHECK (tempo_limite_segundos IN (15, 30)),
    ALTER COLUMN tempo_limite_segundos SET DEFAULT 30;

UPDATE questao
SET tempo_limite_segundos = 30
WHERE id > 0
  AND tempo_limite_segundos = 15;

ALTER TABLE questao
    DROP CHECK questao_chk_2,
    ADD CONSTRAINT questao_chk_2
        CHECK (tempo_limite_segundos = 30);

SELECT tempo_limite_segundos, COUNT(*) AS total_questoes
FROM questao
GROUP BY tempo_limite_segundos;