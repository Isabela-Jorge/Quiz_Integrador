-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TRIGGER: trg_validar_alteracao_resposta
--
-- Impede alterar respostas de tentativas encerradas.
-- ============================================================

USE quiz_ds_db;

DROP TRIGGER IF EXISTS trg_validar_alteracao_resposta;

DELIMITER $$

CREATE TRIGGER trg_validar_alteracao_resposta
BEFORE UPDATE ON resposta_aluno
FOR EACH ROW
BEGIN
    -- Guarda o status da tentativa
    DECLARE v_status VARCHAR(20);

    -- Consulta o status da tentativa original
    SELECT status
    INTO v_status
    FROM tentativa
    WHERE id = OLD.tentativa_id;

    -- Bloqueia alteracoes em tentativas encerradas
    IF v_status IS NULL OR v_status <> 'EM_ANDAMENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Nao e permitido alterar resposta de tentativa encerrada.';
    END IF;

    -- Impede transferir a resposta para outra tentativa
    IF NEW.tentativa_id <> OLD.tentativa_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Nao e permitido alterar a tentativa da resposta.';
    END IF;

END $$

DELIMITER ;
