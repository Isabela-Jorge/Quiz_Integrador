-- Projeto Quiz Integrador
-- Migração: recuperação de senha e versão das sessões.
--
-- Executar uma única vez no banco de destino.
-- Selecionar e conferir o banco antes da execução.
-- Não reaplicar onde os objetos já foram criados.
--
-- Esta migração já foi aplicada manualmente em quiz_ds_escola.
-- A aplicação em quiz_ds_publico será feita na implantação.

SELECT DATABASE() AS banco_destino;

CREATE TABLE recuperacao_senha (
    id INT AUTO_INCREMENT PRIMARY KEY,

    usuario_id INT NOT NULL,

    token_hash CHAR(64)
        CHARACTER SET ascii COLLATE ascii_bin NOT NULL,

    criado_em DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3),

    expira_em DATETIME(3) NOT NULL,

    utilizado_em DATETIME(3) NULL,

    CONSTRAINT uq_recuperacao_token
        UNIQUE (token_hash),

    INDEX idx_recuperacao_usuario (usuario_id),

    CONSTRAINT fk_recuperacao_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

ALTER TABLE usuario
ADD COLUMN versao_sessao INT UNSIGNED NOT NULL DEFAULT 0;