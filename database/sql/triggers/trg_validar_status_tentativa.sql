
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TRIGGER: trg_validar_status_tentativa
--
-- Permite respostas somente em tentativas em andamento.
-- ============================================================

USE quiz_ds_db;

DROP TRIGGER IF EXISTS trg_validar_status_tentativa;

DELIMITER $$

CREATE TRIGGER trg_validar_status_tentativa
BEFORE INSERT ON resposta_aluno
FOR EACH ROW
BEGIN
    -- Guarda o status da tentativa
    DECLARE v_status VARCHAR(20);

    -- Consulta o status da tentativa
    SELECT status
    INTO v_status
    FROM tentativa
    WHERE id = NEW.tentativa_id;

    -- Bloqueia tentativas encerradas
    IF v_status IS NULL OR v_status <> 'EM_ANDAMENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Nao e permitido responder uma tentativa encerrada.';
    END IF;

END $$

DELIMITER ;
