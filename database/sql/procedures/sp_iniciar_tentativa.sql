-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_iniciar_tentativa
--
-- Inicia uma tentativa para um aluno e um quiz.
-- ============================================================

USE quiz_ds_db;

DROP PROCEDURE IF EXISTS sp_iniciar_tentativa;

DELIMITER $$

CREATE PROCEDURE sp_iniciar_tentativa(
    IN p_usuario_id INT,
    IN p_quiz_id INT
)
BEGIN
    -- Verifica se os IDs foram informados
    IF p_usuario_id IS NULL OR p_quiz_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Usuario e quiz sao obrigatorios.';
    END IF;

    -- Cria a tentativa
    INSERT INTO tentativa (
        usuario_id,
        quiz_id,
        data_hora_inicio,
        status
    )
    VALUES (
        p_usuario_id,
        p_quiz_id,
        NOW(),
        'EM_ANDAMENTO'
    );

    -- Retorna o ID da tentativa criada
    SELECT LAST_INSERT_ID() AS tentativa_id;

END $$

DELIMITER ;
