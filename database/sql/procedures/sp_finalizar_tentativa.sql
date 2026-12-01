-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_finalizar_tentativa
--
-- Finaliza uma tentativa e calcula a pontuacao do aluno.
-- Recebe o ID da tentativa como parametro.
-- ============================================================

USE quiz_ds_db;

-- Remove a procedure anterior, se existir
DROP PROCEDURE IF EXISTS sp_finalizar_tentativa;

-- Permite utilizar varios comandos dentro da procedure
DELIMITER $$

CREATE PROCEDURE sp_finalizar_tentativa(
    IN p_tentativa_id INT
)
BEGIN

    -- Guarda o status e a pontuacao da tentativa
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_pontuacao DECIMAL(7,2) DEFAULT 0;

    -- Identifica quando a tentativa nao existe
    DECLARE v_nao_encontrada BOOLEAN DEFAULT FALSE;

    -- Trata tentativa nao encontrada
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_nao_encontrada = TRUE;

    -- Desfaz as alteracoes caso ocorra algum erro
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Inicia a transacao
    START TRANSACTION;

    -- Busca o status e bloqueia a tentativa durante a operacao
    SELECT status
    INTO v_status
    FROM tentativa
    WHERE id = p_tentativa_id
    FOR UPDATE;

    -- Verifica se a tentativa existe
    IF v_nao_encontrada THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tentativa nao encontrada.';
    END IF;

    -- Permite finalizar somente tentativas em andamento
    IF v_status IS NULL OR v_status <> 'EM_ANDAMENTO' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A tentativa nao esta em andamento.';
    END IF;

    -- Soma os pontos das respostas corretas
    -- Respostas erradas recebem zero
    SELECT COALESCE(
        SUM(
            CASE
                WHEN a.is_correta = 1 THEN q.pontos
                ELSE 0
            END
        ), 0
    )
    INTO v_pontuacao
    FROM resposta_aluno AS ra

    -- Relaciona a resposta com sua questao
    INNER JOIN questao AS q
        ON q.id = ra.questao_id
       AND q.quiz_id = ra.quiz_id

    -- Relaciona a resposta com a alternativa escolhida
    INNER JOIN alternativa AS a
        ON a.id = ra.alternativa_escolhida_id
       AND a.questao_id = ra.questao_id

    WHERE ra.tentativa_id = p_tentativa_id;

    -- Salva a pontuacao e finaliza a tentativa
    UPDATE tentativa
    SET
        pontuacao_total = v_pontuacao,
        data_hora_fim = NOW(),
        status = 'FINALIZADA'
    WHERE id = p_tentativa_id;

    -- Confirma as alteracoes
    COMMIT;

END $$

-- Restaura o delimitador padrao
DELIMITER ;
