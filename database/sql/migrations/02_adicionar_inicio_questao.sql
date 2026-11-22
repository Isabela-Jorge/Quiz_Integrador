-- Registra quando cada questão foi liberada pelo servidor.
-- NULL identifica uma questão ainda não liberada.
-- Aplicar uma única vez.

USE quiz_ds_db;

ALTER TABLE tentativa_questao
    ADD COLUMN iniciada_em DATETIME(3) NULL;