-- RF21: armazenar o avatar selecionado pelo aluno.
-- Guarda o nome do arquivo disponível no frontend.
-- NULL representa um perfil sem avatar selecionado.

USE quiz_ds_db;

ALTER TABLE usuario
    ADD COLUMN avatar VARCHAR(50) NULL;