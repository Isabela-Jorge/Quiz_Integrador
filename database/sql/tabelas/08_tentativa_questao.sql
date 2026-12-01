-- ============================================================
-- PROJETO: Quiz Integrador
-- TABELA: tentativa_questao
-- REQUISITOS: RF04 e RF14
--
-- OBJETIVO:
-- Registrar as 10 questões sorteadas para cada tentativa.
-- Isso permite controlar quais questões o aluno já
-- visualizou, evitando repetições enquanto houver
-- questões inéditas disponíveis.
-- ============================================================

USE quiz_ds_db;

CREATE TABLE tentativa_questao (

    -- Identifica a tentativa realizada pelo aluno.
    tentativa_id INT NOT NULL,

    -- Identifica o quiz ao qual a tentativa pertence.
    quiz_id INT NOT NULL,

    -- Identifica a questão sorteada.
    questao_id INT NOT NULL,

    -- Define a posição da questão no quiz.
    -- TINYINT UNSIGNED armazena números pequenos
    -- sem permitir valores negativos.
    ordem TINYINT UNSIGNED NOT NULL,

    -- Chave primária composta.
    -- Impede cadastrar a mesma questão duas vezes
    -- dentro de uma mesma tentativa.
    PRIMARY KEY (tentativa_id, questao_id),

    -- Impede que duas questões ocupem a mesma
    -- posição dentro da mesma tentativa.
    UNIQUE (tentativa_id, ordem),

    -- Relaciona a tentativa ao quiz correspondente.
    -- Garante que a tentativa pertence ao quiz informado.
    FOREIGN KEY (tentativa_id, quiz_id)
        REFERENCES tentativa(id, quiz_id),

    -- Relaciona a questão ao quiz correspondente.
    -- Impede associar questões de outro quiz.
    FOREIGN KEY (questao_id, quiz_id)
        REFERENCES questao(id, quiz_id),

    -- Permite apenas posições de 1 até 10.
    CHECK (ordem BETWEEN 1 AND 10)
);

-- ============================================================
-- OBSERVAÇÕES:
--
-- 1. Cada tentativa terá 10 questões sorteadas.
--
-- 2. A tabela registra as questões selecionadas,
--    mesmo que o aluno não responda.
--
-- 3. O sorteio será realizado pela lógica do sistema.
--
-- 4. O sistema deverá priorizar questões que o aluno
--    ainda não visualizou.
--
-- 5. Quando não houver questões inéditas suficientes,
--    será permitido reutilizar questões anteriores.
--
-- 6. As restrições impedem duplicidades e posições
--    inválidas, mas não garantem sozinhas que todas
--    as 10 posições sejam preenchidas.
-- ============================================================
