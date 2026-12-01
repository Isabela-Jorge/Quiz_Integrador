
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_registrar_resposta
--
-- Registra uma resposta com controle de transacao.
-- ============================================================

USE quiz_ds_db;

DROP PROCEDURE IF EXISTS sp_registrar_resposta;

DELIMITER $$

CREATE PROCEDURE sp_registrar_resposta(
    IN p_tentativa_id INT,
    IN p_questao_id INT,
    IN p_alternativa_id INT
)
BEGIN
    -- Variaveis da tentativa
    DECLARE v_quiz_id INT DEFAULT NULL;
    DECLARE v_status VARCHAR(20) DEFAULT NULL;

    -- Guarda o ID da resposta cadastrada
    DECLARE v_resposta_id INT;

    -- Desfaz a transacao se ocorrer algum erro
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Bloqueia a tentativa durante o registro
    SELECT quiz_id, status
    INTO v_quiz_id, v_status
    FROM tentativa
    WHERE id = p_tentativa_id
    FOR UPDATE;

    -- Verifica se a tentativa permite respostas
    IF v_status IS NULL OR v_status <> 'EM_ANDAMENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tentativa inexistente ou encerrada.';
    END IF;

    -- Registra a resposta
    INSERT INTO resposta_aluno (
        quiz_id,
        tentativa_id,
        questao_id,
        alternativa_escolhida_id
    )
    VALUES (
        v_quiz_id,
        p_tentativa_id,
        p_questao_id,
        p_alternativa_id
    );

    -- Guarda o ID da resposta
    SET v_resposta_id = LAST_INSERT_ID();

    -- Confirma a transacao
    COMMIT;

    -- Retorna o ID para o backend
    SELECT v_resposta_id AS resposta_id;

    END $$

DELIMITER ;
