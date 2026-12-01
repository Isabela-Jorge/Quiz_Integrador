-- QUIZ INTEGRADOR - INSTALACAO NOVA PARA ENSAIO/ESCOLA
-- Banco separado: quiz_ds_escola. Nao modifica quiz_ds_db.
-- Executar UMA vez, arquivo inteiro, mesma conexao, UTF-8.
-- Parar ao primeiro erro. Nao executar seeds/migracoes antigos em seguida.
-- Requer MySQL com CHECK aplicado, CTE e funcoes de janela; usar a mesma versao do ambiente atual.
SET NAMES utf8mb4;
CREATE DATABASE quiz_ds_escola CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quiz_ds_escola;

-- Origem: tabelas/01_usuario.sql
-- ============================================================
-- TABELA: usuario
-- DESCRIÇÃO:
-- Armazena os dados dos usuários cadastrados no sistema.
-- Os usuários podem possuir dois perfis: ALUNO ou PROFESSOR.
-- ============================================================

CREATE TABLE usuario (

    -- Identificador único do usuário.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Nome do usuário.
    -- Campo obrigatório, com até 100 caracteres.
    nome VARCHAR(100) NOT NULL,
    avatar VARCHAR(50) NULL,

    -- Nome de usuário utilizado para identificação no sistema.
    -- UNIQUE: impede o cadastro de nomes de usuário repetidos.
    -- NOT NULL: preenchimento obrigatório.
    usuario VARCHAR(50) UNIQUE NOT NULL,

    -- Endereço de e-mail do usuário.
    -- UNIQUE: impede o cadastro de e-mails duplicados.
    -- Também poderá ser utilizado na recuperação de senha.
    email VARCHAR(100) UNIQUE NOT NULL,

    -- Armazena o hash da senha do usuário.
    -- A senha não deve ser armazenada em texto puro.
    -- A geração e a verificação do hash serão feitas pelo backend.
    senha VARCHAR(255) NOT NULL,

    -- Define o perfil de acesso do usuário.
    -- Os valores permitidos são ALUNO e PROFESSOR.
    tipo VARCHAR(20) NOT NULL,

    -- Restringe os valores aceitos no campo tipo.
    -- Impede o cadastro de perfis não previstos no sistema.
    CHECK (tipo IN ('ALUNO', 'PROFESSOR'))

);


-- Origem: tabelas/02_disciplina.sql
-- ============================================================
-- TABELA: disciplina
-- DESCRIÇÃO:
-- Armazena as disciplinas do curso de Desenvolvimento
-- de Sistemas, organizadas por módulos.
--
-- Cada disciplina poderá possuir um ou mais quizzes.
-- O cadastro das disciplinas será realizado pela
-- equipe de Banco de Dados.
-- ============================================================

CREATE TABLE disciplina (

    -- Identificador único da disciplina.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Nome da disciplina.
    -- VARCHAR(150): permite até 150 caracteres.
    -- NOT NULL: preenchimento obrigatório.
    nome VARCHAR(150) NOT NULL,

    -- Descrição da disciplina.
    -- TEXT: permite armazenar uma descrição mais extensa.
    -- Como não possui NOT NULL, o preenchimento é opcional.
    descricao TEXT,

    -- Identifica o módulo ao qual a disciplina pertence.
    -- TINYINT: armazena valores inteiros pequenos.
    -- NOT NULL: preenchimento obrigatório.
    modulo TINYINT NOT NULL,

    -- Restringe os módulos aos valores 1, 2 e 3.
    -- Impede cadastrar disciplinas em módulos inexistentes.
    CHECK (modulo BETWEEN 1 AND 3),

    -- Impede o cadastro da mesma disciplina duas vezes
    -- dentro de um mesmo módulo.
    --
    -- Permite que disciplinas com o mesmo nome existam
    -- em módulos diferentes.
    UNIQUE (nome, modulo)

);


-- Origem: tabelas/03_quiz.sql
-- ============================================================
-- TABELA: quiz
-- DESCRIÇÃO:
-- Armazena os quizzes disponíveis no sistema.
--
-- Cada quiz pertence a uma disciplina específica.
-- Uma disciplina pode possuir vários quizzes.
--
-- O cadastro dos quizzes será realizado exclusivamente
-- pela equipe de Banco de Dados.
-- ============================================================

CREATE TABLE quiz (

    -- Identificador único do quiz.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Identificador da disciplina à qual o quiz pertence.
    -- NOT NULL: todo quiz deve estar associado a uma disciplina.
    -- Este campo será utilizado como chave estrangeira.
    disciplina_id INT NOT NULL,

    -- Título do quiz que será apresentado ao aluno.
    -- VARCHAR(100): permite até 100 caracteres.
    -- NOT NULL: preenchimento obrigatório.
    titulo VARCHAR(100) NOT NULL,

    -- Define o relacionamento entre quiz e disciplina.
    --
    -- FOREIGN KEY: estabelece a chave estrangeira.
    -- REFERENCES: indica a tabela e a coluna referenciadas.
    --
    -- Impede cadastrar um quiz associado a uma
    -- disciplina que não existe no banco de dados.
    FOREIGN KEY (disciplina_id) REFERENCES disciplina(id)

);


-- Origem: tabelas/04_questao.sql
-- ============================================================
-- TABELA: questao
-- DESCRIÇÃO:
-- Armazena as questões que compõem os quizzes do sistema.
--
-- Cada questão pertence a um único quiz.
-- Um quiz pode possuir várias questões.
--
-- As questões serão cadastradas exclusivamente pela
-- equipe de Banco de Dados, juntamente com suas alternativas.
--
-- REGRAS DE NEGÓCIO:
-- FACIL   =  5 pontos
-- MEDIO   = 10 pontos
-- DIFICIL = 15 pontos
--
-- Todas as questões possuem 15 segundos para resposta.
-- ============================================================

CREATE TABLE questao (

    -- Identificador único da questão.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Identificador do quiz ao qual a questão pertence.
    -- NOT NULL: toda questão deve pertencer a um quiz.
    -- Será utilizado como chave estrangeira.
    quiz_id INT NOT NULL,

    -- Texto da pergunta apresentada ao aluno.
    -- TEXT: permite armazenar enunciados extensos.
    -- NOT NULL: preenchimento obrigatório.
    enunciado TEXT NOT NULL,

    -- Define o nível de dificuldade da questão.
    -- Valores permitidos: FACIL, MEDIO ou DIFICIL.
    -- NOT NULL: preenchimento obrigatório.
    dificuldade VARCHAR(20) NOT NULL,

    -- Pontuação atribuída à questão.
    -- O valor depende do nível de dificuldade.
    -- NOT NULL: preenchimento obrigatório.
    pontos INT NOT NULL,

    -- Tempo máximo permitido para responder à questão.
    -- DEFAULT 15: utiliza 15 segundos quando o valor
    -- não é informado no INSERT.
    -- NOT NULL: impede valores nulos.
    tempo_limite_segundos INT NOT NULL DEFAULT 15,

    -- Restringe os níveis de dificuldade permitidos.
    -- Impede cadastrar dificuldades não previstas.
    CHECK (dificuldade IN ('FACIL', 'MEDIO', 'DIFICIL')),

    -- Garante que todas as questões tenham
    -- exatamente 15 segundos para resposta.
    CHECK (tempo_limite_segundos = 15),

    -- Garante que a pontuação corresponda
    -- ao nível de dificuldade da questão.
    --
    -- FACIL:   5 pontos
    -- MEDIO:  10 pontos
    -- DIFICIL: 15 pontos
    CHECK (
        (dificuldade = 'FACIL' AND pontos = 5)
        OR
        (dificuldade = 'MEDIO' AND pontos = 10)
        OR
        (dificuldade = 'DIFICIL' AND pontos = 15)
    ),

    -- Cria uma chave única composta por id e quiz_id.
    --
    -- Essa combinação será utilizada pela tabela
    -- resposta_aluno para garantir que uma questão
    -- pertença ao mesmo quiz da tentativa realizada.
    UNIQUE (id, quiz_id),

    -- Define o relacionamento entre questão e quiz.
    --
    -- FOREIGN KEY: estabelece a chave estrangeira.
    -- REFERENCES: identifica a tabela referenciada.
    --
    -- Impede cadastrar uma questão vinculada
    -- a um quiz inexistente.
    FOREIGN KEY (quiz_id) REFERENCES quiz(id)

);


-- Origem: tabelas/05_alternativa.sql
-- ============================================================
-- TABELA: alternativa
-- DESCRIÇÃO:
-- Armazena as alternativas de resposta de cada questão.
--
-- Cada questão deverá possuir quatro alternativas,
-- sendo apenas uma delas correta.
--
-- O cadastro das alternativas e a definição do gabarito
-- serão realizados exclusivamente pela equipe de
-- Banco de Dados.
--
-- O backend utilizará essas informações para verificar
-- se a resposta escolhida pelo aluno está correta.
-- ============================================================

CREATE TABLE alternativa (

    -- Identificador único da alternativa.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Identificador da questão à qual a alternativa pertence.
    -- NOT NULL: toda alternativa deve pertencer a uma questão.
    -- Será utilizado como chave estrangeira.
    questao_id INT NOT NULL,

    -- Texto da alternativa apresentada ao aluno.
    -- TEXT: permite armazenar respostas mais extensas.
    -- NOT NULL: preenchimento obrigatório.
    texto_alternativa TEXT NOT NULL,

    -- Identifica se a alternativa é correta ou incorreta.
    --
    -- TRUE  (1): alternativa correta.
    -- FALSE (0): alternativa incorreta.
    --
    -- NOT NULL: impede valores nulos.
    is_correta BOOLEAN NOT NULL,

    -- Coluna gerada automaticamente pelo MySQL.
    --
    -- Se a alternativa estiver marcada como correta,
    -- recebe o ID da questão.
    --
    -- Se estiver incorreta, recebe NULL.
    --
    -- GENERATED ALWAYS AS: define uma coluna calculada.
    -- STORED: armazena o resultado calculado no banco.
    --
    -- Essa coluna auxilia na prevenção de duas
    -- alternativas corretas para a mesma questão.
    questao_correta_id INT
        GENERATED ALWAYS AS (
            CASE
                WHEN is_correta = TRUE THEN questao_id
                ELSE NULL
            END
        ) STORED,

    -- Restringe os valores de is_correta a 0 ou 1.
    -- Impede cadastrar valores como 2, 3 ou negativos.
    CHECK (is_correta IN (0, 1)),

    -- Cria uma chave única composta por id e questao_id.
    --
    -- Será utilizada pela tabela resposta_aluno para
    -- garantir que a alternativa escolhida pertença
    -- à questão que o aluno está respondendo.
    UNIQUE (id, questao_id),

    -- Impede que duas alternativas sejam marcadas
    -- como corretas para uma mesma questão.
    --
    -- Como o MySQL permite múltiplos valores NULL
    -- em uma restrição UNIQUE, várias alternativas
    -- incorretas continuam sendo permitidas.
    UNIQUE (questao_correta_id),

    -- Define o relacionamento entre alternativa e questao.
    --
    -- Impede cadastrar uma alternativa associada
    -- a uma questão inexistente.
    FOREIGN KEY (questao_id) REFERENCES questao(id)

);


-- Origem: tabelas/06_tentativa.sql
-- ============================================================
-- TABELA: tentativa
-- DESCRIÇÃO:
-- Registra cada tentativa de realização de um quiz.
--
-- Cada tentativa pertence a um usuário e a um quiz.
--
-- Um aluno poderá realizar o mesmo quiz várias vezes,
-- gerando um novo registro para cada tentativa.
--
-- O backend será responsável por criar e atualizar
-- os registros desta tabela.
--
-- REGRAS DE NEGÓCIO:
-- Uma tentativa inicia com status EM_ANDAMENTO.
-- Ao concluir o quiz, recebe o status FINALIZADA.
-- A pontuação inicial é 0.00.
-- ============================================================

CREATE TABLE tentativa (

    -- Identificador único da tentativa.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Identificador do usuário que está realizando o quiz.
    -- NOT NULL: toda tentativa deve pertencer a um usuário.
    -- Será utilizado como chave estrangeira.
    usuario_id INT NOT NULL,

    -- Identificador do quiz que está sendo realizado.
    -- NOT NULL: toda tentativa deve estar associada a um quiz.
    -- Será utilizado como chave estrangeira.
    quiz_id INT NOT NULL,

    -- Registra a data e a hora de início da tentativa.
    --
    -- DATETIME: armazena data e horário.
    -- DEFAULT CURRENT_TIMESTAMP: utiliza automaticamente
    -- a data e a hora atuais quando o valor não é informado.
    data_hora_inicio DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Registra a data e a hora de conclusão da tentativa.
    --
    -- NULL: permite que o campo fique vazio enquanto
    -- o aluno ainda estiver realizando o quiz.
    --
    -- O backend deverá preencher esse campo
    -- quando a tentativa for finalizada.
    data_hora_fim DATETIME NULL,

    -- Armazena a pontuação total obtida na tentativa.
    --
    -- DECIMAL(7,2): permite até cinco dígitos antes
    -- da vírgula e dois dígitos decimais.
    --
    -- NOT NULL: preenchimento obrigatório.
    -- DEFAULT 0.00: toda tentativa começa com zero pontos.
    pontuacao_total DECIMAL(7,2) NOT NULL DEFAULT 0.00,

    -- Identifica a situação atual da tentativa.
    --
    -- EM_ANDAMENTO: quiz iniciado, ainda não finalizado.
    -- FINALIZADA: quiz concluído.
    --
    -- DEFAULT 'EM_ANDAMENTO': status inicial automático.
    status VARCHAR(20) NOT NULL DEFAULT 'EM_ANDAMENTO',

    -- Impede o armazenamento de pontuações negativas.
    CHECK (pontuacao_total >= 0),

    -- Restringe os valores permitidos para o status.
    -- Impede registrar situações não previstas no sistema.
    CHECK (status IN ('EM_ANDAMENTO', 'FINALIZADA')),

    -- Cria uma chave única composta por id e quiz_id.
    --
    -- Essa combinação será utilizada pela tabela
    -- resposta_aluno para garantir que as respostas
    -- estejam associadas ao quiz correto da tentativa.
    UNIQUE (id, quiz_id),

    -- Relaciona a tentativa ao usuário que a realizou.
    --
    -- Impede registrar uma tentativa para um usuário
    -- inexistente no banco de dados.
    FOREIGN KEY (usuario_id) REFERENCES usuario(id),

    -- Relaciona a tentativa ao quiz realizado.
    --
    -- Impede registrar uma tentativa associada
    -- a um quiz inexistente.
    FOREIGN KEY (quiz_id) REFERENCES quiz(id)

);


-- Origem: tabelas/07_resposta_aluno.sql
-- ============================================================
-- TABELA: resposta_aluno
-- DESCRIÇÃO:
-- Armazena as respostas selecionadas pelos alunos
-- durante a realização dos quizzes.
--
-- Cada resposta pertence a uma tentativa e a uma questão.
--
-- O backend será responsável por inserir os registros
-- conforme o aluno responder às questões.
--
-- O gabarito NÃO é armazenado nesta tabela.
-- A alternativa correta está definida no campo
-- is_correta da tabela alternativa.
--
-- REGRAS DE NEGÓCIO:
-- 1. Cada questão pode ser respondida apenas uma vez
--    dentro da mesma tentativa.
--
-- 2. A questão respondida deve pertencer ao quiz
--    que está sendo realizado.
--
-- 3. A alternativa escolhida deve pertencer
--    à questão respondida.
--
-- 4. Uma resposta pode não possuir alternativa
--    selecionada, representando uma questão sem resposta.
-- ============================================================

CREATE TABLE resposta_aluno (

    -- Identificador único do registro de resposta.
    -- PRIMARY KEY: define a chave primária da tabela.
    -- AUTO_INCREMENT: gera automaticamente o próximo ID.
    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Identificador do quiz ao qual a resposta pertence.
    --
    -- Será utilizado nas chaves estrangeiras compostas
    -- para validar o relacionamento entre a tentativa
    -- e a questão respondida.
    quiz_id INT NOT NULL,

    -- Identificador da tentativa realizada pelo aluno.
    --
    -- Permite identificar em qual execução do quiz
    -- a resposta foi registrada.
    tentativa_id INT NOT NULL,

    -- Identificador da questão que está sendo respondida.
    --
    -- Permite relacionar a resposta do aluno
    -- à pergunta cadastrada pela equipe de Banco de Dados.
    questao_id INT NOT NULL,

    -- Identificador da alternativa selecionada pelo aluno.
    --
    -- Quando preenchido, deve corresponder a uma
    -- alternativa pertencente à questão respondida.
    --
    -- NULL: permite registrar uma questão sem resposta,
    -- por exemplo, quando o tempo se esgota.
    alternativa_escolhida_id INT,

    -- Impede que a mesma questão seja registrada
    -- duas vezes dentro de uma única tentativa.
    --
    -- O aluno poderá responder à mesma questão
    -- em outra tentativa do quiz.
    UNIQUE (tentativa_id, questao_id),

    -- CHAVE ESTRANGEIRA COMPOSTA:
    --
    -- Relaciona a resposta à tentativa e ao quiz.
    --
    -- Garante que o quiz_id informado na resposta
    -- corresponda ao quiz_id da tentativa.
    --
    -- Impede associar uma resposta a um quiz diferente
    -- daquele que o aluno está realizando.
    FOREIGN KEY (tentativa_id, quiz_id)
        REFERENCES tentativa(id, quiz_id),

    -- CHAVE ESTRANGEIRA COMPOSTA:
    --
    -- Relaciona a resposta à questão e ao quiz.
    --
    -- Garante que a questão respondida realmente
    -- pertença ao quiz associado à tentativa.
    --
    -- Impede responder questões de outros quizzes.
    FOREIGN KEY (questao_id, quiz_id)
        REFERENCES questao(id, quiz_id),

    -- CHAVE ESTRANGEIRA COMPOSTA:
    --
    -- Relaciona a alternativa escolhida à questão.
    --
    -- Garante que a alternativa selecionada
    -- pertença à questão que está sendo respondida.
    --
    -- Impede utilizar uma alternativa cadastrada
    -- para outra questão.
    --
    -- Quando alternativa_escolhida_id é NULL,
    -- essa chave estrangeira permite o registro.
    FOREIGN KEY (alternativa_escolhida_id, questao_id)
        REFERENCES alternativa(id, questao_id)

);


-- Origem: tabelas/08_tentativa_questao.sql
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

    iniciada_em DATETIME(3) NULL,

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

-- Origem: procedures/sp_finalizar_tentativa.sql
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_finalizar_tentativa
--
-- Finaliza uma tentativa e calcula a pontuacao do aluno.
-- Recebe o ID da tentativa como parametro.
-- ============================================================

-- Remove a procedure anterior, se existir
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

-- Origem: procedures/sp_iniciar_tentativa.sql
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_iniciar_tentativa
--
-- Inicia uma tentativa para um aluno e um quiz.
-- ============================================================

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

-- Origem: procedures/sp_registrar_resposta.sql
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- PROCEDURE: sp_registrar_resposta
--
-- Registra uma resposta com controle de transacao.
-- ============================================================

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

-- Origem: triggers/trg_validar_alteracao_resposta.sql
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TRIGGER: trg_validar_alteracao_resposta
--
-- Impede alterar respostas de tentativas encerradas.
-- ============================================================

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

-- Origem: triggers/trg_validar_status_tentativa.sql
-- ============================================================
-- PROJETO: QUIZ EDUCACIONAL
-- TRIGGER: trg_validar_status_tentativa
--
-- Permite respostas somente em tentativas em andamento.
-- ============================================================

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

-- A carga inteira e transacional; nenhuma alternativa usa ID do banco antigo.
-- LAST_INSERT_ID identifica cada questao inserida nesta conexao.
DELIMITER $$
CREATE PROCEDURE instalar_conteudo_escola()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF (SELECT COUNT(*) FROM disciplina) <> 0
       OR (SELECT COUNT(*) FROM quiz) <> 0
       OR (SELECT COUNT(*) FROM questao) <> 0
       OR (SELECT COUNT(*) FROM alternativa) <> 0
       OR (SELECT COUNT(*) FROM usuario) <> 0
       OR (SELECT COUNT(*) FROM tentativa) <> 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Instalacao requer tabelas vazias. Nao reaplique em banco em uso.';
    END IF;
    START TRANSACTION;
-- =====================================================
-- DISCIPLINAS DO 1º MÓDULO
-- =====================================================

INSERT INTO disciplina (nome, descricao, modulo)
VALUES
(
    'Projetos de Tecnologia de Informação e Comunicação',
    'Operação de sistemas informatizados básicos e especialistas e execução de atividades essenciais em computação.',
    1
),
(
    'Programação e Algoritmos',
    'Elaboração de programas de computador com linguagem de programação – Classificação: Execução.',
    1
),
(
    'Sistemas Embarcados e IoT',
    'Desenvolvimento de aplicações para sistemas embarcados e Internet das Coisas.',
    1
),
(
    'Bancos de Dados I',
    'Uso de dados em modelo relacional.',
    1
),
(
    'Programação Web I',
    'Codificação de documentos em padrões web.',
    1
),
(
    'Inglês Instrumental',
    'Montagem de argumentos e elaboração de textos.',
    1
);

-- =====================================================
-- DISCIPLINAS DO 2º MÓDULO
-- =====================================================

INSERT INTO disciplina (nome, descricao, modulo)
VALUES
(
    'Bancos de Dados II',
    'Aplicação com modelos de bancos de dados.',
    2
),
(
    'Programação Web II',
    'Desenvolvimento de front end para web.',
    2
),
(
    'Análise e Projeto de Sistemas',
    'Análise de aplicações no desenvolvimento de sistemas.',
    2
),
(
    'Projetos de Desenvolvimento de Sistemas',
    'Planejamento e design de soluções de software seguras e de alta qualidade.',
    2
),
(
    'Desenvolvimento de Sistemas I',
    'Desenvolvimento de aplicações back-end.',
    2
),
(
    'Programação de Aplicativos Mobile I',
    'Desenvolvimento de aplicativos mobile.',
    2
),
(
    'Planejamento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas',
    'Estudo de projetos na área profissional.',
    2
);

-- =====================================================
-- DISCIPLINAS DO 3º MÓDULO
-- =====================================================

INSERT INTO disciplina (nome, descricao, modulo)
VALUES
(
    'Programação Web III',
    'Utilização de plataforma de desenvolvimento de aplicações sem servidor.',
    3
),
(
    'Desenvolvimento de Sistemas II',
    'Desenvolvimento de APIs.',
    3
),
(
    'Programação de Aplicativos Mobile II',
    'Desenvolvimento de sistemas integrados com interface mobile.',
    3
),
(
    'Computação em Nuvem',
    'Utilização de plataforma de computação em nuvem.',
    3
),
(
    'Conduta Profissional e Relações de Trabalho',
    'Estudos de procedimentos éticos no ambiente de trabalho.',
    3
),
(
    'Linguagem, Trabalho e Tecnologia',
    'Montagem de argumento e elaboração de textos.',
    3
),
(
    'Desenvolvimento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas',
    'Desenvolvimento e gerenciamento de projetos na área profissional.',
    3
);

-- =====================================================
-- CARGA INICIAL DE QUIZZES
-- =====================================================
-- Cria um quiz para cada disciplina cadastrada.
--
-- Pré-requisito:
-- Executar sql/seeds/disciplinas.sql primeiro.
--
-- O NOT EXISTS evita criar novos quizzes para
-- disciplinas que já possuem um quiz.
-- =====================================================

INSERT INTO quiz (disciplina_id, titulo)
SELECT
    d.id,
    CONCAT('Quiz - ', d.nome)
FROM disciplina d
WHERE NOT EXISTS (
    SELECT 1
    FROM quiz q
    WHERE q.disciplina_id = d.id
);

-- Origem: seeds/modulo_1/questoes_banco_dados_1_dificil.sql

SET @quiz_bd1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Uma tabela matricula possui aluno_id e disciplina_id e deve impedir a mesma matrícula duplicada. Qual solução atende diretamente à regra?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UNIQUE (aluno_id)', FALSE),
(@questao_instalada_id, 'UNIQUE (aluno_id, disciplina_id)', TRUE),
(@questao_instalada_id, 'DEFAULT (aluno_id, disciplina_id)', FALSE),
(@questao_instalada_id, 'UNIQUE (disciplina_id)', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Uma coluna email deve ser obrigatória e não permitir duplicidade. Qual combinação de restrições é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'NOT NULL e UNIQUE', TRUE),
(@questao_instalada_id, 'CHECK e AUTO_INCREMENT', FALSE),
(@questao_instalada_id, 'DEFAULT e NULL', FALSE),
(@questao_instalada_id, 'FOREIGN KEY e NULL', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Por que SELECT * pode ser inadequado em consultas de produção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque sempre remove índices existentes.', FALSE),
(@questao_instalada_id, 'Porque altera todos os registros retornados.', FALSE),
(@questao_instalada_id, 'Porque impede o uso de WHERE em qualquer situação.', FALSE),
(@questao_instalada_id, 'Porque pode trazer colunas desnecessárias e aumentar o volume de dados transferidos.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual consulta identifica departamentos com mais de cinco funcionários na tabela funcionario?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SELECT departamento_id FROM funcionario GROUP BY departamento_id WHERE COUNT(*) > 5;', FALSE),
(@questao_instalada_id, 'SELECT departamento_id FROM funcionario GROUP BY departamento_id HAVING COUNT(*) > 5;', TRUE),
(@questao_instalada_id, 'SELECT departamento_id FROM funcionario WHERE COUNT(*) > 5;', FALSE),
(@questao_instalada_id, 'SELECT departamento_id FROM funcionario HAVING COUNT(*) > 5 ORDER BY departamento_id;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Uma tabela pedidos possui cliente_id que referencia cliente(id). O que acontece ao inserir um pedido com cliente_id inexistente, se a FK estiver ativa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A inserção é rejeitada pela restrição de chave estrangeira.', TRUE),
(@questao_instalada_id, 'O pedido é salvo e a FK é ignorada.', FALSE),
(@questao_instalada_id, 'O MySQL cria automaticamente o cliente ausente.', FALSE),
(@questao_instalada_id, 'O valor cliente_id vira zero automaticamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a diferença entre DELETE FROM produto WHERE id = 7 e DROP TABLE produto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ambos apenas ocultam dados da consulta.', FALSE),
(@questao_instalada_id, 'Ambos removem apenas a linha indicada.', FALSE),
(@questao_instalada_id, 'DELETE remove a estrutura; DROP remove apenas dados filtrados.', FALSE),
(@questao_instalada_id, 'DELETE remove a linha indicada; DROP remove a tabela e sua estrutura.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Por que uma chave primária composta pode ser útil em uma tabela associativa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque permite repetir livremente a mesma associação.', FALSE),
(@questao_instalada_id, 'Porque a combinação de colunas pode identificar cada associação de forma única.', TRUE),
(@questao_instalada_id, 'Porque obriga todas as colunas a serem textos.', FALSE),
(@questao_instalada_id, 'Porque elimina a necessidade de relacionamentos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma tabela venda, o campo valor_total é DECIMAL(10,2). O que representam os parâmetros?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dez casas decimais e dois dígitos inteiros.', FALSE),
(@questao_instalada_id, 'Até dez dígitos no total, dos quais dois são decimais.', TRUE),
(@questao_instalada_id, 'Dez registros e duas colunas.', FALSE),
(@questao_instalada_id, 'Dez bytes fixos e duas tabelas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que caracteriza uma dependência funcional A → B em um modelo relacional?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cada valor de B precisa determinar vários valores de A.', FALSE),
(@questao_instalada_id, 'A e B precisam ser chaves estrangeiras.', FALSE),
(@questao_instalada_id, 'Cada valor de A determina um único valor de B dentro da relação.', TRUE),
(@questao_instalada_id, 'A e B precisam ter tipos de dados diferentes.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma relação que satisfaz a primeira forma normal (1FN), como devem ser armazenados os valores de cada atributo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Como registros obrigatoriamente sem valores nulos.', FALSE),
(@questao_instalada_id, 'Como tabelas sem qualquer chave candidata.', FALSE),
(@questao_instalada_id, 'Como listas separadas por vírgula em todas as colunas.', FALSE),
(@questao_instalada_id, 'Como valores atômicos no contexto do modelo, sem listas repetidas em uma célula.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Uma tabela tem chave primária composta (pedido_id, produto_id) e descricao_produto depende somente de produto_id. Qual problema de normalização isso exemplifica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dependência transitiva exclusivamente entre chaves candidatas.', FALSE),
(@questao_instalada_id, 'Dependência parcial, incompatível com a segunda forma normal.', TRUE),
(@questao_instalada_id, 'Ausência de primeira forma normal por conter números.', FALSE),
(@questao_instalada_id, 'Violação automática de integridade referencial.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Uma tabela funcionario contém funcionario_id, departamento_id e nome_departamento; nome_departamento depende de departamento_id. Qual problema pode ocorrer?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impossibilidade de usar JOIN com departamento.', FALSE),
(@questao_instalada_id, 'Ausência obrigatória de qualquer chave estrangeira.', FALSE),
(@questao_instalada_id, 'Dependência transitiva entre chave e atributo não chave, contrariando a terceira forma normal.', TRUE),
(@questao_instalada_id, 'Dependência parcial de uma chave simples, contrariando a segunda forma normal.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma consulta com LEFT JOIN, como encontrar registros da esquerda sem correspondência na direita, usando uma chave não nula da direita?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Adicionar ORDER BY direita.id DESC.', FALSE),
(@questao_instalada_id, 'Adicionar WHERE direita.id IS NULL.', TRUE),
(@questao_instalada_id, 'Adicionar WHERE direita.id = 0 obrigatoriamente.', FALSE),
(@questao_instalada_id, 'Trocar LEFT JOIN por INNER JOIN.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a diferença entre COUNT(*) e COUNT(coluna) em SQL?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COUNT(*) conta linhas; COUNT(coluna) ignora linhas em que essa coluna é NULL.', TRUE),
(@questao_instalada_id, 'COUNT(coluna) conta somente valores distintos automaticamente.', FALSE),
(@questao_instalada_id, 'Ambos somam valores numéricos.', FALSE),
(@questao_instalada_id, 'COUNT(*) ignora NULL em qualquer coluna; COUNT(coluna) não ignora.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Por que usar parâmetros preparados em consultas com dados fornecidos pelo usuário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para permitir que o usuário execute qualquer comando SQL.', FALSE),
(@questao_instalada_id, 'Para desativar todas as restrições do banco.', FALSE),
(@questao_instalada_id, 'Para eliminar a necessidade de autenticação.', FALSE),
(@questao_instalada_id, 'Para separar valores da estrutura SQL e reduzir o risco de injeção de SQL.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual propriedade ACID assegura que uma transação seja aplicada por inteiro ou não seja aplicada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Isolamento.', FALSE),
(@questao_instalada_id, 'Consistência.', FALSE),
(@questao_instalada_id, 'Atomicidade.', TRUE),
(@questao_instalada_id, 'Durabilidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual propriedade ACID trata da persistência de transações confirmadas após falhas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Normalização.', FALSE),
(@questao_instalada_id, 'Durabilidade.', TRUE),
(@questao_instalada_id, 'Isolamento.', FALSE),
(@questao_instalada_id, 'Atomicidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma transação, qual é o objetivo do isolamento?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar permanentemente a necessidade de bloqueios.', FALSE),
(@questao_instalada_id, 'Controlar a interferência entre transações concorrentes.', TRUE),
(@questao_instalada_id, 'Garantir que toda consulta retorne apenas uma linha.', FALSE),
(@questao_instalada_id, 'Impedir que existam transações simultâneas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em MySQL/InnoDB, qual comportamento descreve ON DELETE CASCADE em uma chave estrangeira?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir toda exclusão da tabela referenciada.', FALSE),
(@questao_instalada_id, 'Atualizar automaticamente a chave primária para um novo valor aleatório.', FALSE),
(@questao_instalada_id, 'Definir os valores dependentes como zero.', FALSE),
(@questao_instalada_id, 'Excluir automaticamente linhas dependentes quando a linha referenciada for excluída.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma tabela com UNIQUE (codigo, versao), qual inserção é proibida se já existe (12, 3) e ambas as colunas são NOT NULL?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma linha com codigo 12 e versao 4.', FALSE),
(@questao_instalada_id, 'Uma linha com codigo 13 e versao 3.', FALSE),
(@questao_instalada_id, 'Outra linha com codigo 12 e versao 3.', TRUE),
(@questao_instalada_id, 'Uma linha com codigo 13 e versao 4.', FALSE);

-- Origem: seeds/modulo_1/questoes_banco_dados_1_facil.sql

SET @quiz_bd1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que é um banco de dados relacional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um conjunto de dados organizados em tabelas relacionadas.', TRUE),
(@questao_instalada_id, 'Um equipamento físico de armazenamento.', FALSE),
(@questao_instalada_id, 'Um programa usado apenas para editar imagens.', FALSE),
(@questao_instalada_id, 'Um arquivo que contém somente senhas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando SQL é usado para consultar registros?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SELECT', TRUE),
(@questao_instalada_id, 'DELETE', FALSE),
(@questao_instalada_id, 'INSERT', FALSE),
(@questao_instalada_id, 'UPDATE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando SQL adiciona novos registros a uma tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DROP', FALSE),
(@questao_instalada_id, 'SELECT', FALSE),
(@questao_instalada_id, 'INSERT', TRUE),
(@questao_instalada_id, 'ALTER', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando SQL altera dados já cadastrados?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UPDATE', TRUE),
(@questao_instalada_id, 'TRUNCATE', FALSE),
(@questao_instalada_id, 'CREATE', FALSE),
(@questao_instalada_id, 'SELECT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando SQL remove registros conforme uma condição?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'CREATE', FALSE),
(@questao_instalada_id, 'DELETE', TRUE),
(@questao_instalada_id, 'INSERT', FALSE),
(@questao_instalada_id, 'GRANT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que representa uma linha de uma tabela relacional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um registro.', TRUE),
(@questao_instalada_id, 'Um banco inteiro.', FALSE),
(@questao_instalada_id, 'Um índice obrigatório.', FALSE),
(@questao_instalada_id, 'Uma chave estrangeira.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que representa uma coluna em uma tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma cópia do banco.', FALSE),
(@questao_instalada_id, 'Um atributo dos registros.', TRUE),
(@questao_instalada_id, 'Uma conexão de rede.', FALSE),
(@questao_instalada_id, 'Um comando de exclusão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a finalidade de uma chave primária?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Identificar de forma única cada registro da tabela.', TRUE),
(@questao_instalada_id, 'Definir a cor dos relatórios.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de tabelas.', FALSE),
(@questao_instalada_id, 'Armazenar obrigatoriamente uma senha.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a função de uma chave estrangeira?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir qualquer consulta à tabela.', FALSE),
(@questao_instalada_id, 'Referenciar uma chave de outra tabela, estabelecendo um relacionamento.', TRUE),
(@questao_instalada_id, 'Converter textos em números automaticamente.', FALSE),
(@questao_instalada_id, 'Criar cópias de segurança.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual tipo de dado é apropriado para armazenar números inteiros no MySQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'INT', TRUE),
(@questao_instalada_id, 'DATE', FALSE),
(@questao_instalada_id, 'VARCHAR', FALSE),
(@questao_instalada_id, 'TEXT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual tipo de dado é indicado para armazenar datas sem horário no MySQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DATE', TRUE),
(@questao_instalada_id, 'DECIMAL', FALSE),
(@questao_instalada_id, 'BOOLEAN', FALSE),
(@questao_instalada_id, 'INT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual cláusula SQL filtra linhas de acordo com uma condição?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'WHERE', TRUE),
(@questao_instalada_id, 'FROM', FALSE),
(@questao_instalada_id, 'AS', FALSE),
(@questao_instalada_id, 'ORDER BY', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual cláusula ordena os resultados de uma consulta?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'WHERE', FALSE),
(@questao_instalada_id, 'SET', FALSE),
(@questao_instalada_id, 'ORDER BY', TRUE),
(@questao_instalada_id, 'VALUES', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual palavra-chave remove linhas duplicadas do resultado de uma consulta?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PRIMARY', FALSE),
(@questao_instalada_id, 'DEFAULT', FALSE),
(@questao_instalada_id, 'DISTINCT', TRUE),
(@questao_instalada_id, 'REFERENCES', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que significa NULL em uma coluna SQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma cadeia de texto vazia obrigatória.', FALSE),
(@questao_instalada_id, 'O número zero em qualquer contexto.', FALSE),
(@questao_instalada_id, 'Ausência de valor conhecido ou informado.', TRUE),
(@questao_instalada_id, 'O valor booleano falso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando cria uma nova tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'CREATE TABLE', TRUE),
(@questao_instalada_id, 'UPDATE TABLE', FALSE),
(@questao_instalada_id, 'SELECT TABLE', FALSE),
(@questao_instalada_id, 'INSERT TABLE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando remove a estrutura de uma tabela no MySQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'ORDER BY', FALSE),
(@questao_instalada_id, 'SELECT FROM', FALSE),
(@questao_instalada_id, 'DROP TABLE', TRUE),
(@questao_instalada_id, 'DELETE FROM', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando mostra todos os campos de uma tabela chamada aluno?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GET ALL aluno;', FALSE),
(@questao_instalada_id, 'SELECT * FROM aluno;', TRUE),
(@questao_instalada_id, 'SELECT aluno FROM *;', FALSE),
(@questao_instalada_id, 'SHOW * WHERE aluno;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual operador SQL verifica igualdade em uma condição?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '=', TRUE),
(@questao_instalada_id, '!=', FALSE),
(@questao_instalada_id, '<>', FALSE),
(@questao_instalada_id, '>=', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual restrição impede valores repetidos em uma coluna ou conjunto de colunas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UNIQUE', TRUE),
(@questao_instalada_id, 'NULL', FALSE),
(@questao_instalada_id, 'DEFAULT', FALSE),
(@questao_instalada_id, 'CHECKPOINT', FALSE);

-- Origem: seeds/modulo_1/questoes_banco_dados_1_medio.sql

SET @quiz_bd1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual consulta retorna alunos cujo campo idade é maior que 18?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SELECT * FROM aluno WHERE idade = 18;', FALSE),
(@questao_instalada_id, 'SELECT * FROM aluno ORDER BY idade > 18;', FALSE),
(@questao_instalada_id, 'SELECT * FROM aluno WHERE idade > 18;', TRUE),
(@questao_instalada_id, 'SELECT * FROM aluno WHERE idade < 18;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em uma tabela produto com coluna preco, como listar do maior para o menor preço?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SELECT * FROM produto ORDER BY preco ASC;', FALSE),
(@questao_instalada_id, 'SELECT * FROM produto WHERE preco DESC;', FALSE),
(@questao_instalada_id, 'SELECT * FROM produto ORDER BY preco DESC;', TRUE),
(@questao_instalada_id, 'SELECT * FROM produto GROUP BY preco DESC;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando adiciona uma coluna telefone a uma tabela cliente existente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'ALTER TABLE cliente ADD COLUMN telefone VARCHAR(20);', TRUE),
(@questao_instalada_id, 'INSERT INTO cliente COLUMN telefone VARCHAR(20);', FALSE),
(@questao_instalada_id, 'UPDATE TABLE cliente ADD telefone VARCHAR(20);', FALSE),
(@questao_instalada_id, 'CREATE COLUMN telefone IN cliente;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que ocorre ao usar WHERE nome LIKE ''Ana%''?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'São encontrados nomes que começam com Ana.', TRUE),
(@questao_instalada_id, 'São encontrados nomes que terminam com Ana.', FALSE),
(@questao_instalada_id, 'São encontrados apenas nomes iguais a Ana%.', FALSE),
(@questao_instalada_id, 'São encontrados todos os nomes que contêm a letra A.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual função de agregação conta as linhas retornadas, inclusive quando uma coluna específica é nula?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COUNT(*)', TRUE),
(@questao_instalada_id, 'SUM(coluna)', FALSE),
(@questao_instalada_id, 'COUNT(coluna)', FALSE),
(@questao_instalada_id, 'AVG(coluna)', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual função calcula a média dos valores numéricos não nulos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COUNT()', FALSE),
(@questao_instalada_id, 'AVG()', TRUE),
(@questao_instalada_id, 'MAX()', FALSE),
(@questao_instalada_id, 'SUM()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual função retorna o maior valor de uma coluna?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'MIN()', FALSE),
(@questao_instalada_id, 'AVG()', FALSE),
(@questao_instalada_id, 'MAX()', TRUE),
(@questao_instalada_id, 'COUNT()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a finalidade da cláusula GROUP BY?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Agrupar linhas por valores de uma ou mais colunas para produzir agregações.', TRUE),
(@questao_instalada_id, 'Alterar os tipos de dados de uma tabela.', FALSE),
(@questao_instalada_id, 'Eliminar automaticamente tabelas duplicadas.', FALSE),
(@questao_instalada_id, 'Ordenar registros exclusivamente em ordem crescente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual cláusula filtra grupos depois da aplicação de GROUP BY?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HAVING', TRUE),
(@questao_instalada_id, 'LIMIT', FALSE),
(@questao_instalada_id, 'ORDER BY', FALSE),
(@questao_instalada_id, 'WHERE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Em SQL, o que faz INNER JOIN?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Une tabelas ignorando qualquer condição.', FALSE),
(@questao_instalada_id, 'Retorna combinações de linhas que satisfazem a condição de junção em ambas as tabelas.', TRUE),
(@questao_instalada_id, 'Retorna sempre todas as linhas da primeira tabela.', FALSE),
(@questao_instalada_id, 'Exclui as linhas que possuem correspondência.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é a finalidade de LEFT JOIN?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Preservar somente as linhas da tabela à direita.', FALSE),
(@questao_instalada_id, 'Ordenar a tabela da esquerda automaticamente.', FALSE),
(@questao_instalada_id, 'Preservar todas as linhas da tabela à esquerda, mesmo sem correspondência à direita.', TRUE),
(@questao_instalada_id, 'Retornar apenas linhas sem correspondência nas duas tabelas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual restrição exige que uma coluna receba um valor não nulo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DEFAULT', FALSE),
(@questao_instalada_id, 'NOT NULL', TRUE),
(@questao_instalada_id, 'UNIQUE', FALSE),
(@questao_instalada_id, 'AUTO_INCREMENT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual é o objetivo da normalização em bancos relacionais?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar todas as chaves primárias.', FALSE),
(@questao_instalada_id, 'Substituir consultas SQL por planilhas.', FALSE),
(@questao_instalada_id, 'Aumentar intencionalmente a duplicação de dados.', FALSE),
(@questao_instalada_id, 'Reduzir redundâncias e anomalias de atualização por meio de uma estrutura adequada.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que caracteriza um relacionamento um-para-muitos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todos os registros se relacionam obrigatoriamente com todos os outros.', FALSE),
(@questao_instalada_id, 'Um registro da tabela principal pode estar associado a vários registros da tabela relacionada.', TRUE),
(@questao_instalada_id, 'Cada registro só pode existir em uma única tabela.', FALSE),
(@questao_instalada_id, 'Uma tabela não pode ter chaves estrangeiras.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual estrutura costuma representar um relacionamento muitos-para-muitos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma única coluna de texto com todos os identificadores.', FALSE),
(@questao_instalada_id, 'Duas chaves primárias repetidas na mesma tabela sem restrições.', FALSE),
(@questao_instalada_id, 'Uma tabela associativa com referências às duas entidades.', TRUE),
(@questao_instalada_id, 'A exclusão de uma das entidades.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando inicia explicitamente uma transação no MySQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'OPEN TABLE;', FALSE),
(@questao_instalada_id, 'START DATABASE;', FALSE),
(@questao_instalada_id, 'BEGIN SELECT;', FALSE),
(@questao_instalada_id, 'START TRANSACTION;', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando confirma as alterações de uma transação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SAVEPOINT;', FALSE),
(@questao_instalada_id, 'SELECT;', FALSE),
(@questao_instalada_id, 'ROLLBACK;', FALSE),
(@questao_instalada_id, 'COMMIT;', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'Qual comando desfaz alterações ainda não confirmadas de uma transação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COMMIT;', FALSE),
(@questao_instalada_id, 'ROLLBACK;', TRUE),
(@questao_instalada_id, 'SHOW;', FALSE),
(@questao_instalada_id, 'ALTER;', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que faz a cláusula LIMIT 10 em uma consulta MySQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Restringe o resultado a no máximo dez linhas.', TRUE),
(@questao_instalada_id, 'Ordena as dez maiores linhas automaticamente.', FALSE),
(@questao_instalada_id, 'Garante que a tabela tenha dez registros.', FALSE),
(@questao_instalada_id, 'Remove dez registros do banco.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd1_id, 'O que significa integridade referencial?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de índices.', FALSE),
(@questao_instalada_id, 'Garantir que referências entre tabelas respeitem as chaves e regras definidas.', TRUE),
(@questao_instalada_id, 'Guardar somente dados criptografados.', FALSE),
(@questao_instalada_id, 'Permitir que qualquer chave estrangeira aponte para valores inexistentes.', FALSE);

-- Origem: seeds/modulo_1/questoes_ingles_instrumental_dificil.sql

SET @quiz_ingles_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Inglês Instrumental'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Despite having sufficient storage, the installation was aborted due to missing permissions.” Qual foi a causa da interrupção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Falta de armazenamento', FALSE),
(@questao_instalada_id, 'Falta de permissões', TRUE),
(@questao_instalada_id, 'Ausência de conexão sem fio', FALSE),
(@questao_instalada_id, 'Incompatibilidade do monitor', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “Had the administrator configured the firewall correctly, the incident might have been prevented”, a frase expressa:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma hipótese contrária ao passado', TRUE),
(@questao_instalada_id, 'Uma instrução obrigatória no presente', FALSE),
(@questao_instalada_id, 'Um evento futuro confirmado', FALSE),
(@questao_instalada_id, 'Uma rotina habitual', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The patch addresses vulnerabilities that could otherwise be exploited remotely.” Qual é a finalidade principal do patch?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar o tamanho dos arquivos', FALSE),
(@questao_instalada_id, 'Desativar toda comunicação externa', FALSE),
(@questao_instalada_id, 'Criar novas contas de usuário', FALSE),
(@questao_instalada_id, 'Corrigir vulnerabilidades exploráveis remotamente', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual interpretação de “The findings are consistent with the initial assessment” é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Os resultados contradizem obrigatoriamente a avaliação inicial.', FALSE),
(@questao_instalada_id, 'A avaliação inicial ainda não foi realizada.', FALSE),
(@questao_instalada_id, 'Os resultados estão de acordo com a avaliação inicial.', TRUE),
(@questao_instalada_id, 'Os resultados foram descartados sem análise.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Only after the logs had been reviewed was the root cause identified.” O que ocorreu primeiro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A identificação da causa raiz', FALSE),
(@questao_instalada_id, 'A análise dos logs', TRUE),
(@questao_instalada_id, 'A publicação da correção', FALSE),
(@questao_instalada_id, 'A substituição do servidor', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um relatório técnico, “The outage was traced back to a misconfigured router” indica que:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A interrupção foi atribuída a um roteador mal configurado', TRUE),
(@questao_instalada_id, 'A interrupção foi causada por falta de energia comprovada', FALSE),
(@questao_instalada_id, 'O roteador foi instalado após a interrupção', FALSE),
(@questao_instalada_id, 'O problema foi resolvido por um novo navegador', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Provided that the credentials remain valid, the service will continue operating.” Qual condição é necessária?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O serviço ser desinstalado', FALSE),
(@questao_instalada_id, 'O usuário alterar o hardware', FALSE),
(@questao_instalada_id, 'O servidor permanecer desligado', FALSE),
(@questao_instalada_id, 'As credenciais permanecerem válidas', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Na frase “The dataset, which had been anonymized, was shared with researchers”, qual informação é acrescentada pela oração relativa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Os pesquisadores anonimizaram os dados após recebê-los', FALSE),
(@questao_instalada_id, 'Os dados continham obrigatoriamente nomes completos', FALSE),
(@questao_instalada_id, 'O conjunto de dados havia sido anonimizado', TRUE),
(@questao_instalada_id, 'O conjunto de dados não foi compartilhado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The update is unlikely to affect backward compatibility.” Qual é a previsão?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A atualização certamente eliminará a compatibilidade', FALSE),
(@questao_instalada_id, 'É pouco provável que a atualização afete a compatibilidade retroativa', TRUE),
(@questao_instalada_id, 'A compatibilidade já foi removida', FALSE),
(@questao_instalada_id, 'A atualização depende da exclusão de versões anteriores', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual é o sentido de “whereas” em “The first model prioritizes speed, whereas the second emphasizes accuracy”?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Estabelecer contraste entre os modelos', TRUE),
(@questao_instalada_id, 'Indicar que ambos são idênticos', FALSE),
(@questao_instalada_id, 'Introduzir uma condição de instalação', FALSE),
(@questao_instalada_id, 'Expressar uma consequência inevitável', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The system shall retain audit records for no less than ninety days.” Qual é o requisito?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir registros após exatamente 30 dias', FALSE),
(@questao_instalada_id, 'Manter somente os últimos nove registros', FALSE),
(@questao_instalada_id, 'Apagar todos os registros a cada acesso', FALSE),
(@questao_instalada_id, 'Manter registros de auditoria por pelo menos 90 dias', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “The feature would have worked if the dependency had been installed”, conclui-se que:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A funcionalidade funcionou normalmente', FALSE),
(@questao_instalada_id, 'A dependência será instalada com certeza', FALSE),
(@questao_instalada_id, 'A dependência não havia sido instalada na situação descrita', TRUE),
(@questao_instalada_id, 'A instalação da dependência é irrelevante', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The documentation omits the steps required to reproduce the bug.” Qual é a deficiência da documentação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Não informa a data de lançamento do produto', FALSE),
(@questao_instalada_id, 'Não apresenta as etapas necessárias para reproduzir o erro', TRUE),
(@questao_instalada_id, 'Não contém imagens decorativas', FALSE),
(@questao_instalada_id, 'Não identifica o fabricante do teclado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um artigo, “The results suggest a correlation, not necessarily causation” significa que:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma associação observada não comprova relação de causa e efeito', TRUE),
(@questao_instalada_id, 'Toda correlação comprova causalidade', FALSE),
(@questao_instalada_id, 'Os resultados descartam qualquer associação', FALSE),
(@questao_instalada_id, 'O estudo demonstrou uma causa única e definitiva', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Once the migration is complete, legacy endpoints will be deprecated.” O que acontecerá após a migração?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Os endpoints antigos serão obrigatoriamente ampliados', FALSE),
(@questao_instalada_id, 'A migração será cancelada', FALSE),
(@questao_instalada_id, 'Todos os dados serão publicados', FALSE),
(@questao_instalada_id, 'Os endpoints antigos serão descontinuados gradualmente', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “Notwithstanding the limitations, the proposed solution remains viable”, o termo inicial indica:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Causa direta das limitações', FALSE),
(@questao_instalada_id, 'Finalidade exclusiva da solução', FALSE),
(@questao_instalada_id, 'Concessão, apesar das limitações', TRUE),
(@questao_instalada_id, 'Sequência cronológica obrigatória', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The request was rejected because the payload did not conform to the schema.” Por que houve rejeição?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O servidor estava sem energia', FALSE),
(@questao_instalada_id, 'O conteúdo enviado não seguia a estrutura exigida', TRUE),
(@questao_instalada_id, 'O usuário não havia aberto o navegador', FALSE),
(@questao_instalada_id, 'O arquivo tinha sido compactado corretamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “The report should have been submitted by Friday”, a estrutura indica:', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma obrigação ou expectativa passada possivelmente não cumprida', TRUE),
(@questao_instalada_id, 'Uma obrigação que só começa no próximo mês', FALSE),
(@questao_instalada_id, 'Uma proibição permanente de enviar relatórios', FALSE),
(@questao_instalada_id, 'Uma confirmação de envio na sexta-feira', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The proposed change may introduce unintended side effects.” Qual risco está sendo apontado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantia de ausência de falhas', FALSE),
(@questao_instalada_id, 'Redução obrigatória do consumo de memória', FALSE),
(@questao_instalada_id, 'Eliminação de toda necessidade de testes', FALSE),
(@questao_instalada_id, 'Consequências não previstas decorrentes da alteração', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Unless otherwise specified, all timestamps are expressed in UTC.” Qual regra deve ser adotada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar sempre o horário local do leitor', FALSE),
(@questao_instalada_id, 'Ignorar a indicação de fuso horário', FALSE),
(@questao_instalada_id, 'Usar UTC para os horários, salvo indicação diferente', TRUE),
(@questao_instalada_id, 'Converter todos os horários para minutos', FALSE);

-- Origem: seeds/modulo_1/questoes_ingles_instrumental_facil.sql

SET @quiz_ingles_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Inglês Instrumental'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um manual, o termo “save” indica qual ação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Imprimir', FALSE),
(@questao_instalada_id, 'Salvar', TRUE),
(@questao_instalada_id, 'Excluir', FALSE),
(@questao_instalada_id, 'Fechar', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual é a tradução adequada de “keyboard” em informática?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Teclado', TRUE),
(@questao_instalada_id, 'Tela', FALSE),
(@questao_instalada_id, 'Mouse', FALSE),
(@questao_instalada_id, 'Impressora', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em uma interface, “settings” geralmente significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Downloads', FALSE),
(@questao_instalada_id, 'Arquivos', FALSE),
(@questao_instalada_id, 'Mensagens', FALSE),
(@questao_instalada_id, 'Configurações', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'O botão “cancel” normalmente permite:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar uma compra', FALSE),
(@questao_instalada_id, 'Salvar um arquivo', FALSE),
(@questao_instalada_id, 'Cancelar uma operação', TRUE),
(@questao_instalada_id, 'Atualizar uma página', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em instruções de software, “click” significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Arrastar', FALSE),
(@questao_instalada_id, 'Clicar', TRUE),
(@questao_instalada_id, 'Copiar', FALSE),
(@questao_instalada_id, 'Digitar', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual palavra inglesa significa “senha”?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Password', TRUE),
(@questao_instalada_id, 'Username', FALSE),
(@questao_instalada_id, 'Folder', FALSE),
(@questao_instalada_id, 'Window', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um formulário, “required field” indica:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Campo oculto', FALSE),
(@questao_instalada_id, 'Campo desativado', FALSE),
(@questao_instalada_id, 'Campo opcional', FALSE),
(@questao_instalada_id, 'Campo obrigatório', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'O termo “download” corresponde a:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Enviar um arquivo', FALSE),
(@questao_instalada_id, 'Excluir um arquivo', FALSE),
(@questao_instalada_id, 'Baixar um arquivo', TRUE),
(@questao_instalada_id, 'Renomear um arquivo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em uma mensagem, “error” indica:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sucesso', FALSE),
(@questao_instalada_id, 'Erro', TRUE),
(@questao_instalada_id, 'Ajuda', FALSE),
(@questao_instalada_id, 'Aviso de conclusão', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual expressão indica que um dispositivo está conectado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Connected', TRUE),
(@questao_instalada_id, 'Deleted', FALSE),
(@questao_instalada_id, 'Expired', FALSE),
(@questao_instalada_id, 'Disabled', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “Open the file”, o verbo “open” significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Salvar', FALSE),
(@questao_instalada_id, 'Fechar', FALSE),
(@questao_instalada_id, 'Mover', FALSE),
(@questao_instalada_id, 'Abrir', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em uma página de cadastro, “first name” significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sobrenome', FALSE),
(@questao_instalada_id, 'Nome de usuário', FALSE),
(@questao_instalada_id, 'Primeiro nome', TRUE),
(@questao_instalada_id, 'Nome da empresa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'A palavra “update”, em um aplicativo, indica:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desinstalação', FALSE),
(@questao_instalada_id, 'Atualização', TRUE),
(@questao_instalada_id, 'Impressão', FALSE),
(@questao_instalada_id, 'Tradução', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual expressão significa “tente novamente”?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Try again', TRUE),
(@questao_instalada_id, 'Turn off', FALSE),
(@questao_instalada_id, 'Sign out', FALSE),
(@questao_instalada_id, 'Go back', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um site, “search” identifica a função de:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar', FALSE),
(@questao_instalada_id, 'Arquivar', FALSE),
(@questao_instalada_id, 'Imprimir', FALSE),
(@questao_instalada_id, 'Pesquisar', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'A palavra “warning” indica:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmação', FALSE),
(@questao_instalada_id, 'Arquivo', FALSE),
(@questao_instalada_id, 'Aviso ou alerta', TRUE),
(@questao_instalada_id, 'Permissão', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em uma conta de usuário, “sign in” significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar uma pasta', FALSE),
(@questao_instalada_id, 'Entrar na conta', TRUE),
(@questao_instalada_id, 'Alterar o idioma', FALSE),
(@questao_instalada_id, 'Desligar o aparelho', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “The system is ready”, “ready” significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pronto', TRUE),
(@questao_instalada_id, 'Lento', FALSE),
(@questao_instalada_id, 'Vazio', FALSE),
(@questao_instalada_id, 'Bloqueado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'O termo “attachment”, em um e-mail, significa:', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Assunto', FALSE),
(@questao_instalada_id, 'Destinatário', FALSE),
(@questao_instalada_id, 'Rascunho', FALSE),
(@questao_instalada_id, 'Anexo', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual palavra inglesa indica “impressora”?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Scanner', FALSE),
(@questao_instalada_id, 'Speaker', FALSE),
(@questao_instalada_id, 'Printer', TRUE),
(@questao_instalada_id, 'Router', FALSE);

-- Origem: seeds/modulo_1/questoes_ingles_instrumental_medio.sql

SET @quiz_ingles_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Inglês Instrumental'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Please restart your computer after installing the update.” O que deve ser feito após a instalação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desligar o roteador', FALSE),
(@questao_instalada_id, 'Reiniciar o computador', TRUE),
(@questao_instalada_id, 'Excluir a atualização', FALSE),
(@questao_instalada_id, 'Trocar a senha', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Do not share your password with anyone.” Qual é a orientação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Não compartilhar a senha com ninguém', TRUE),
(@questao_instalada_id, 'Enviar a senha ao suporte', FALSE),
(@questao_instalada_id, 'Alterar a senha diariamente', FALSE),
(@questao_instalada_id, 'Anotar a senha na tela', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “The file was uploaded successfully”, o arquivo foi:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Baixado com erro', FALSE),
(@questao_instalada_id, 'Excluído permanentemente', FALSE),
(@questao_instalada_id, 'Renomeado automaticamente', FALSE),
(@questao_instalada_id, 'Enviado com sucesso', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “If the problem persists, contact technical support.” Em que condição deve-se procurar suporte?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Antes de ligar o equipamento', FALSE),
(@questao_instalada_id, 'Sempre que houver atualização', FALSE),
(@questao_instalada_id, 'Se o problema continuar', TRUE),
(@questao_instalada_id, 'Somente após trocar o computador', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual alternativa traduz “The application requires an internet connection”?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O aplicativo dispensa conexão com a internet.', FALSE),
(@questao_instalada_id, 'O aplicativo exige conexão com a internet.', TRUE),
(@questao_instalada_id, 'A conexão será removida pelo aplicativo.', FALSE),
(@questao_instalada_id, 'O aplicativo bloqueia toda conexão com a internet.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “Users must accept the terms before proceeding”, “must” expressa:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Obrigação', TRUE),
(@questao_instalada_id, 'Possibilidade remota', FALSE),
(@questao_instalada_id, 'Preferência', FALSE),
(@questao_instalada_id, 'Proibição', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Make sure the device is plugged in.” O usuário deve verificar se o dispositivo está:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desconectado da rede', FALSE),
(@questao_instalada_id, 'Com a tela bloqueada', FALSE),
(@questao_instalada_id, 'Com o volume reduzido', FALSE),
(@questao_instalada_id, 'Conectado à tomada', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'No contexto “The server is currently unavailable”, qual é a situação do servidor?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Está disponível para todos', FALSE),
(@questao_instalada_id, 'Foi instalado recentemente', FALSE),
(@questao_instalada_id, 'Está indisponível no momento', TRUE),
(@questao_instalada_id, 'Está realizando uma cópia concluída', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Back up your files before resetting the device.” Qual é a sequência recomendada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Redefinir o dispositivo antes de salvar arquivos', FALSE),
(@questao_instalada_id, 'Fazer backup antes de redefinir o dispositivo', TRUE),
(@questao_instalada_id, 'Apagar os arquivos e depois fazer backup', FALSE),
(@questao_instalada_id, 'Ignorar os arquivos antes de redefinir', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “This feature is enabled by default”, a funcionalidade está:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ativada por padrão', TRUE),
(@questao_instalada_id, 'Desativada permanentemente', FALSE),
(@questao_instalada_id, 'Disponível apenas mediante pagamento', FALSE),
(@questao_instalada_id, 'Oculta por falha', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual tradução preserva o sentido de “The password must contain at least eight characters”?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A senha deve conter exatamente oito números.', FALSE),
(@questao_instalada_id, 'A senha pode ter no máximo oito caracteres.', FALSE),
(@questao_instalada_id, 'A senha não pode conter letras.', FALSE),
(@questao_instalada_id, 'A senha deve conter pelo menos oito caracteres.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Although the download completed, the installation failed.” O que ocorreu?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A instalação terminou antes do download', FALSE),
(@questao_instalada_id, 'O download e a instalação falharam', FALSE),
(@questao_instalada_id, 'O download terminou, mas a instalação falhou', TRUE),
(@questao_instalada_id, 'A instalação foi concluída com sucesso', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em um tutorial, “Select the folder where you want to store the file” orienta a:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar a pasta que contém o arquivo', FALSE),
(@questao_instalada_id, 'Escolher a pasta de destino do arquivo', TRUE),
(@questao_instalada_id, 'Compactar todas as pastas', FALSE),
(@questao_instalada_id, 'Compartilhar a pasta com todos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The website collects data to improve user experience.” Para que o site coleta dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para melhorar a experiência do usuário', TRUE),
(@questao_instalada_id, 'Para impedir a navegação', FALSE),
(@questao_instalada_id, 'Para desligar o dispositivo', FALSE),
(@questao_instalada_id, 'Para remover todas as contas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “You should verify the sender before opening the link”, “should” indica:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Certeza de conclusão', FALSE),
(@questao_instalada_id, 'Ação já executada', FALSE),
(@questao_instalada_id, 'Impossibilidade', FALSE),
(@questao_instalada_id, 'Recomendação', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Unless you save your changes, they will be lost.” O que evita a perda das alterações?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fechar o programa sem salvar', FALSE),
(@questao_instalada_id, 'Reiniciar o computador imediatamente', FALSE),
(@questao_instalada_id, 'Salvar as alterações', TRUE),
(@questao_instalada_id, 'Desconectar o teclado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Em “The new version is more reliable than the previous one”, o comparativo indica:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Menor confiabilidade da nova versão', FALSE),
(@questao_instalada_id, 'Maior confiabilidade da nova versão', TRUE),
(@questao_instalada_id, 'Confiabilidade idêntica', FALSE),
(@questao_instalada_id, 'Ausência de versões anteriores', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “Access is restricted to authorized personnel.” Quem pode acessar?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente pessoas autorizadas', TRUE),
(@questao_instalada_id, 'Qualquer visitante', FALSE),
(@questao_instalada_id, 'Somente usuários desconectados', FALSE),
(@questao_instalada_id, 'Todos os usuários anônimos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Qual é a função de “however” em “The tool is free; however, registration is required”?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Indicar causa direta', FALSE),
(@questao_instalada_id, 'Enumerar etapas', FALSE),
(@questao_instalada_id, 'Concluir uma sequência temporal', FALSE),
(@questao_instalada_id, 'Introduzir contraste', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ingles_id, 'Leia: “The issue has been resolved.” Qual é o estado atual do problema?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Será analisado amanhã', FALSE),
(@questao_instalada_id, 'Ainda não foi identificado', FALSE),
(@questao_instalada_id, 'Foi resolvido', TRUE),
(@questao_instalada_id, 'Está sendo criado', FALSE);

-- Origem: seeds/modulo_1/questoes_programacao_algoritmos_dificil.sql

SET @quiz_pa_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação e Algoritmos'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a complexidade temporal, no pior caso, da busca linear em um vetor de n elementos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(n²).', FALSE),
(@questao_instalada_id, 'O(n).', TRUE),
(@questao_instalada_id, 'O(1).', FALSE),
(@questao_instalada_id, 'O(log n).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a complexidade temporal da busca binária em um vetor ordenado de n elementos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(log n).', TRUE),
(@questao_instalada_id, 'O(2ⁿ).', FALSE),
(@questao_instalada_id, 'O(n²).', FALSE),
(@questao_instalada_id, 'O(n).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado de f(4), se f(n) = 1 para n = 0 e f(n) = n * f(n - 1) para n > 0?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '16', FALSE),
(@questao_instalada_id, '24', TRUE),
(@questao_instalada_id, '120', FALSE),
(@questao_instalada_id, '12', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'No algoritmo de Euclides, qual é o máximo divisor comum de 48 e 18?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '2', FALSE),
(@questao_instalada_id, '12', FALSE),
(@questao_instalada_id, '6', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Quantas comparações faz a busca linear, no pior caso, em uma lista com 30 elementos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '15', FALSE),
(@questao_instalada_id, '29', FALSE),
(@questao_instalada_id, '31', FALSE),
(@questao_instalada_id, '30', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a complexidade temporal de dois laços aninhados que percorrem, cada um, n elementos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(n).', FALSE),
(@questao_instalada_id, 'O(n²).', TRUE),
(@questao_instalada_id, 'O(log n).', FALSE),
(@questao_instalada_id, 'O(1).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Considere x ← 1; PARA i DE 1 ATÉ 4 FAÇA x ← 2*x. Qual é o valor final de x?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '8', FALSE),
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '32', FALSE),
(@questao_instalada_id, '16', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Na ordenação por seleção (selection sort), qual é a complexidade temporal no pior caso?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(1).', FALSE),
(@questao_instalada_id, 'O(n).', FALSE),
(@questao_instalada_id, 'O(n²).', TRUE),
(@questao_instalada_id, 'O(log n).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado de 2³ + 3²?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '25', FALSE),
(@questao_instalada_id, '17', TRUE),
(@questao_instalada_id, '36', FALSE),
(@questao_instalada_id, '13', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Um algoritmo divide repetidamente uma lista ordenada ao meio para localizar um elemento. Qual técnica utiliza?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Busca binária.', TRUE),
(@questao_instalada_id, 'Ordenação por bolha.', FALSE),
(@questao_instalada_id, 'Busca linear.', FALSE),
(@questao_instalada_id, 'Percurso em profundidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em uma pilha (LIFO), após empilhar A, B e C, qual elemento sai primeiro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'C', TRUE),
(@questao_instalada_id, 'Nenhum', FALSE),
(@questao_instalada_id, 'B', FALSE),
(@questao_instalada_id, 'A', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em uma fila (FIFO), após enfileirar A, B e C, qual elemento sai primeiro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Nenhum', FALSE),
(@questao_instalada_id, 'C', FALSE),
(@questao_instalada_id, 'A', TRUE),
(@questao_instalada_id, 'B', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o valor de f(5) se f(0)=0, f(1)=1 e f(n)=f(n-1)+f(n-2) para n>=2?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '8', FALSE),
(@questao_instalada_id, '5', TRUE),
(@questao_instalada_id, '13', FALSE),
(@questao_instalada_id, '3', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a complexidade espacial adicional de um algoritmo que usa apenas três variáveis escalares, independentemente de n?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(n²).', FALSE),
(@questao_instalada_id, 'O(log n).', FALSE),
(@questao_instalada_id, 'O(n).', FALSE),
(@questao_instalada_id, 'O(1).', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Considere a lista [8, 3, 5, 1]. Após uma passagem completa do bubble sort crescente, da esquerda para a direita, qual é a lista?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '[8, 5, 3, 1]', FALSE),
(@questao_instalada_id, '[3, 8, 1, 5]', FALSE),
(@questao_instalada_id, '[1, 3, 5, 8]', FALSE),
(@questao_instalada_id, '[3, 5, 1, 8]', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a saída de soma ← 0; PARA i DE 1 ATÉ 5 FAÇA soma ← soma + i, com limites inclusivos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '20', FALSE),
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '15', TRUE),
(@questao_instalada_id, '25', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Para verificar se uma sequência de parênteses está corretamente balanceada, qual estrutura de dados é especialmente adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fila simples.', FALSE),
(@questao_instalada_id, 'Vetor ordenado por valor.', FALSE),
(@questao_instalada_id, 'Pilha.', TRUE),
(@questao_instalada_id, 'Tabela de dispersão obrigatória.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a condição essencial para que a busca binária produza resultados corretos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A coleção deve estar ordenada conforme o critério de comparação.', TRUE),
(@questao_instalada_id, 'O número de elementos deve ser par.', FALSE),
(@questao_instalada_id, 'Todos os elementos devem ser distintos.', FALSE),
(@questao_instalada_id, 'A coleção deve conter apenas números pares.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se um algoritmo executa n operações e depois n² operações, qual é sua complexidade temporal assintótica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O(log n).', FALSE),
(@questao_instalada_id, 'O(n²).', TRUE),
(@questao_instalada_id, 'O(n).', FALSE),
(@questao_instalada_id, 'O(1).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em uma função recursiva, qual é o papel do caso-base?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar todos os parâmetros da função.', FALSE),
(@questao_instalada_id, 'Reiniciar o programa indefinidamente.', FALSE),
(@questao_instalada_id, 'Garantir que nenhuma chamada retorne um valor.', FALSE),
(@questao_instalada_id, 'Interromper a recursão quando uma condição de parada é alcançada.', TRUE);

-- Origem: seeds/modulo_1/questoes_programacao_algoritmos_facil.sql

SET @quiz_pa_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação e Algoritmos'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'O que é um algoritmo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma sequência finita de passos para resolver um problema.', TRUE),
(@questao_instalada_id, 'Um arquivo que armazena imagens.', FALSE),
(@questao_instalada_id, 'Um componente físico do computador.', FALSE),
(@questao_instalada_id, 'Um tipo de conexão de rede.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual símbolo normalmente representa o início ou fim em um fluxograma?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Losango (decisão).', FALSE),
(@questao_instalada_id, 'Oval (terminal).', TRUE),
(@questao_instalada_id, 'Paralelogramo (entrada/saída).', FALSE),
(@questao_instalada_id, 'Retângulo (processo).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual estrutura executa comandos quando uma condição é verdadeira?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comentário de código.', FALSE),
(@questao_instalada_id, 'Estrutura condicional.', TRUE),
(@questao_instalada_id, 'Declaração de constante.', FALSE),
(@questao_instalada_id, 'Importação de biblioteca.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual operador representa a soma em muitas linguagens de programação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '+', TRUE),
(@questao_instalada_id, '%', FALSE),
(@questao_instalada_id, '/', FALSE),
(@questao_instalada_id, '*', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado de 7 + 5?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '13', FALSE),
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '12', TRUE),
(@questao_instalada_id, '11', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual tipo de dado representa valores verdadeiro ou falso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Inteiro.', FALSE),
(@questao_instalada_id, 'Caractere.', FALSE),
(@questao_instalada_id, 'Real.', FALSE),
(@questao_instalada_id, 'Booleano.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Para que serve uma variável em um programa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar automaticamente um banco de dados.', FALSE),
(@questao_instalada_id, 'Desligar o computador.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de instruções.', FALSE),
(@questao_instalada_id, 'Armazenar um valor que pode mudar durante a execução.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual comando conceitual permite receber um valor digitado pelo usuário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Saída de dados.', FALSE),
(@questao_instalada_id, 'Repetição.', FALSE),
(@questao_instalada_id, 'Entrada de dados.', TRUE),
(@questao_instalada_id, 'Comentário.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual comando conceitual exibe uma mensagem na tela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Declaração de variável.', FALSE),
(@questao_instalada_id, 'Comparação.', FALSE),
(@questao_instalada_id, 'Entrada de dados.', FALSE),
(@questao_instalada_id, 'Saída de dados.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em um fluxograma, o losango costuma indicar o quê?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma decisão baseada em condição.', TRUE),
(@questao_instalada_id, 'O início obrigatório do programa.', FALSE),
(@questao_instalada_id, 'Uma saída de impressão.', FALSE),
(@questao_instalada_id, 'Uma atribuição de valor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual operador é normalmente usado para multiplicação em pseudocódigo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '*', TRUE),
(@questao_instalada_id, '/', FALSE),
(@questao_instalada_id, '-', FALSE),
(@questao_instalada_id, '+', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'O que é pseudocódigo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um desenho de componentes eletrônicos.', FALSE),
(@questao_instalada_id, 'Um formato de arquivo de áudio.', FALSE),
(@questao_instalada_id, 'Uma descrição estruturada de um algoritmo sem depender de uma linguagem específica.', TRUE),
(@questao_instalada_id, 'Código de máquina executável diretamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'O que significa atribuir um valor a uma variável?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comparar dois valores sem armazená-los.', FALSE),
(@questao_instalada_id, 'Exibir automaticamente o valor na tela.', FALSE),
(@questao_instalada_id, 'Excluir a variável do programa.', FALSE),
(@questao_instalada_id, 'Guardar nela um valor para uso posterior.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual estrutura é adequada para repetir um bloco de instruções?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Laço de repetição.', TRUE),
(@questao_instalada_id, 'Operação de entrada isolada.', FALSE),
(@questao_instalada_id, 'Estrutura de comentário.', FALSE),
(@questao_instalada_id, 'Declaração de tipo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado de 18 / 3, considerando divisão aritmética comum?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '9', FALSE),
(@questao_instalada_id, '6', TRUE),
(@questao_instalada_id, '15', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado de 9 - 4?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '6', FALSE),
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '13', FALSE),
(@questao_instalada_id, '5', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual dos valores abaixo é um número inteiro?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '0,25', FALSE),
(@questao_instalada_id, '2,75', FALSE),
(@questao_instalada_id, '3,5', FALSE),
(@questao_instalada_id, '-8', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual operador lógico representa a conjunção de duas condições?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'NÃO (NOT).', FALSE),
(@questao_instalada_id, 'OU (OR).', FALSE),
(@questao_instalada_id, 'Módulo (%).', FALSE),
(@questao_instalada_id, 'E (AND).', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o propósito de um comentário no código?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar um cálculo adicional.', FALSE),
(@questao_instalada_id, 'Explicar trechos do programa sem executar essas explicações.', TRUE),
(@questao_instalada_id, 'Encerrar automaticamente um laço.', FALSE),
(@questao_instalada_id, 'Substituir todas as variáveis.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'O que ocorre quando uma condição de um comando SE é falsa e existe um SENÃO?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O programa necessariamente termina.', FALSE),
(@questao_instalada_id, 'Executa-se o bloco SENÃO.', TRUE),
(@questao_instalada_id, 'Executam-se sempre os dois blocos.', FALSE),
(@questao_instalada_id, 'A condição passa a ser verdadeira.', FALSE);

-- Origem: seeds/modulo_1/questoes_programacao_algoritmos_media.sql

SET @quiz_pa_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação e Algoritmos'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Após x ← 4 e x ← x + 3, qual é o valor final de x?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '7', TRUE),
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '12', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se a ← 8 e b ← 5, qual é o resultado de a > b?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verdadeiro.', TRUE),
(@questao_instalada_id, 'Falso.', FALSE),
(@questao_instalada_id, 'Nulo.', FALSE),
(@questao_instalada_id, 'Indefinido.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resultado da expressão 2 + 3 * 4, respeitando a precedência usual?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '20', FALSE),
(@questao_instalada_id, '11', FALSE),
(@questao_instalada_id, '14', TRUE),
(@questao_instalada_id, '24', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se idade = 17, qual bloco é executado em SE idade >= 18 ENTÃO "maior" SENÃO "menor"?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Bloco MAIOR.', FALSE),
(@questao_instalada_id, 'Bloco MENOR.', TRUE),
(@questao_instalada_id, 'Os dois blocos.', FALSE),
(@questao_instalada_id, 'Nenhum bloco.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Um laço PARA i DE 1 ATÉ 5, com passo 1 e limites inclusivos, executa quantas vezes?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '6', FALSE),
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '5', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o resto da divisão inteira de 17 por 5?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '1', FALSE),
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '2', TRUE),
(@questao_instalada_id, '5', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Quanto vale NÃO (verdadeiro E falso)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Falso.', FALSE),
(@questao_instalada_id, 'Verdadeiro.', TRUE),
(@questao_instalada_id, 'Indefinido.', FALSE),
(@questao_instalada_id, 'Erro de sintaxe.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se x = 6, qual é o resultado de (x > 3) E (x < 10)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verdadeiro.', TRUE),
(@questao_instalada_id, 'Falso.', FALSE),
(@questao_instalada_id, 'Nulo.', FALSE),
(@questao_instalada_id, 'Não é possível avaliar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Um vetor com índices de 0 a 4 possui quantos elementos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '6', FALSE),
(@questao_instalada_id, '5', TRUE),
(@questao_instalada_id, '3', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o valor de soma após soma ← 0; soma ← soma + 2; soma ← soma + 4?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '6', TRUE),
(@questao_instalada_id, '2', FALSE),
(@questao_instalada_id, '8', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual estrutura é mais adequada quando o número de repetições depende de uma condição avaliada a cada ciclo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma constante.', FALSE),
(@questao_instalada_id, 'Uma estrutura de seleção.', FALSE),
(@questao_instalada_id, 'Um comentário.', FALSE),
(@questao_instalada_id, 'Um laço condicional, como ENQUANTO.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se um vetor v = [4, 7, 9], com índice inicial 0, quanto vale v[1]?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '9', FALSE),
(@questao_instalada_id, '7', TRUE),
(@questao_instalada_id, '1', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é a média aritmética de 6, 8 e 10?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '8', TRUE),
(@questao_instalada_id, '6', FALSE),
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '24', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em uma função que recebe dois números e devolve sua soma, o que é o valor retornado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O nome da função.', FALSE),
(@questao_instalada_id, 'O resultado da soma dos dois números.', TRUE),
(@questao_instalada_id, 'A quantidade de parâmetros.', FALSE),
(@questao_instalada_id, 'O tipo de variável utilizada.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o valor final de contador após iniciar em 0 e incrementá-lo três vezes em 1?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '2', FALSE),
(@questao_instalada_id, '1', FALSE),
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '3', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Em uma busca sequencial, quando o elemento procurado está na primeira posição, quantas comparações são necessárias?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '1 comparação.', TRUE),
(@questao_instalada_id, '2 comparações.', FALSE),
(@questao_instalada_id, '3 comparações.', FALSE),
(@questao_instalada_id, 'Nenhuma comparação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual condição verifica se um inteiro n é par?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'n / 2 = 0', FALSE),
(@questao_instalada_id, 'n + 2 = 0', FALSE),
(@questao_instalada_id, 'n MOD 2 = 0', TRUE),
(@questao_instalada_id, 'n * 2 = 0', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Se uma função quadrado(n) retorna n * n, qual é quadrado(5)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '25', TRUE),
(@questao_instalada_id, '5', FALSE),
(@questao_instalada_id, '20', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Uma matriz com 3 linhas e 4 colunas possui quantos elementos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '7', FALSE),
(@questao_instalada_id, '9', FALSE),
(@questao_instalada_id, '3', FALSE),
(@questao_instalada_id, '12', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pa_id, 'Qual é o valor final de x após x ← 10; SE x > 5 ENTÃO x ← x - 4?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '6', TRUE),
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, '4', FALSE),
(@questao_instalada_id, '14', FALSE);

-- Origem: seeds/modulo_1/questoes_programacao_web1_dificil.sql

SET @quiz_web1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Por que usar elementos semânticos em vez de div para toda a estrutura?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eles impedem a leitura do código-fonte', FALSE),
(@questao_instalada_id, 'Eles expressam o papel do conteúdo e ajudam acessibilidade e manutenção', TRUE),
(@questao_instalada_id, 'Eles garantem que a página não tenha erros', FALSE),
(@questao_instalada_id, 'Eles dispensam qualquer CSS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Em uma tabela, como associar explicitamente cabeçalhos de coluna às células simples?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir th por div', FALSE),
(@questao_instalada_id, 'Usar href nas linhas', FALSE),
(@questao_instalada_id, 'Usar th com scope="col"', TRUE),
(@questao_instalada_id, 'Aplicar alt em cada td', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Como representar corretamente uma abreviação com expansão acessível?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<abbr title="HyperText Markup Language">HTML</abbr>', TRUE),
(@questao_instalada_id, '<span href="HyperText Markup Language">HTML</span>', FALSE),
(@questao_instalada_id, '<strong alt="HyperText Markup Language">HTML</strong>', FALSE),
(@questao_instalada_id, '<meta title="HTML">HyperText Markup Language</meta>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Para criar um campo que aceite vários textos longos, qual elemento é adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<input type="button">', FALSE),
(@questao_instalada_id, '<meter>', FALSE),
(@questao_instalada_id, '<select>', FALSE),
(@questao_instalada_id, '<textarea>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Como agrupar opções relacionadas dentro de um select?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<datalist>', FALSE),
(@questao_instalada_id, '<optgroup>', TRUE),
(@questao_instalada_id, '<tbody>', FALSE),
(@questao_instalada_id, '<fieldset>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual recurso nativo oferece sugestões para um input associado por list?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<summary>', FALSE),
(@questao_instalada_id, '<details>', FALSE),
(@questao_instalada_id, '<progress>', FALSE),
(@questao_instalada_id, '<datalist>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é o efeito de disabled em um controle de formulário HTML?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permite editar somente com JavaScript', FALSE),
(@questao_instalada_id, 'Desabilita a interação e normalmente exclui o valor do envio', TRUE),
(@questao_instalada_id, 'Envia o valor duas vezes', FALSE),
(@questao_instalada_id, 'Torna o campo obrigatório', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a diferença entre readonly e disabled em um input textual?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'readonly impede edição mas permite envio; disabled normalmente não envia o valor', TRUE),
(@questao_instalada_id, 'readonly apaga o valor; disabled converte em senha', FALSE),
(@questao_instalada_id, 'readonly só funciona em botões; disabled só em tabelas', FALSE),
(@questao_instalada_id, 'readonly oculta o campo; disabled o torna obrigatório', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é o uso apropriado de aria-label em um botão sem texto visível?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Trocar o idioma do documento', FALSE),
(@questao_instalada_id, 'Fornecer um nome acessível ao controle', TRUE),
(@questao_instalada_id, 'Definir a URL do formulário', FALSE),
(@questao_instalada_id, 'Criar automaticamente um atalho de teclado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Em um formulário com dois radio buttons de mesma pergunta, o que faz com que pertençam ao mesmo grupo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar o mesmo atributo id', FALSE),
(@questao_instalada_id, 'Usar valores diferentes no atributo type', FALSE),
(@questao_instalada_id, 'Compartilhar o mesmo atributo name', TRUE),
(@questao_instalada_id, 'Estar em elementos form diferentes', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo permite carregar uma imagem somente quando se aproxima da área visível, em navegadores compatíveis?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'src="lazy"', FALSE),
(@questao_instalada_id, 'alt="lazy"', FALSE),
(@questao_instalada_id, 'decoding="eager"', FALSE),
(@questao_instalada_id, 'loading="lazy"', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual marcação oferece versões de imagem conforme condições de mídia?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<nav> com <a> e <span>', FALSE),
(@questao_instalada_id, '<form> com <input> e <button>', FALSE),
(@questao_instalada_id, '<picture> com <source> e <img>', TRUE),
(@questao_instalada_id, '<table> com <tr> e <td>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Para informar largura e altura intrínsecas de uma imagem, qual combinação é válida?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'start e reversed no img', FALSE),
(@questao_instalada_id, 'width e height no img', TRUE),
(@questao_instalada_id, 'size e maxlength no img', FALSE),
(@questao_instalada_id, 'rows e cols no img', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Como relacionar uma mensagem de ajuda a um input para tecnologias assistivas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar href no input apontando para a mensagem', FALSE),
(@questao_instalada_id, 'Usar alt no form com o id da mensagem', FALSE),
(@questao_instalada_id, 'Usar action no input com o texto da mensagem', FALSE),
(@questao_instalada_id, 'Usar aria-describedby apontando para o id da mensagem', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a função de defer em um script externo clássico?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter JavaScript em HTML', FALSE),
(@questao_instalada_id, 'Adiar a execução até após a análise do HTML, preservando a ordem entre scripts defer', TRUE),
(@questao_instalada_id, 'Impedir o download do script', FALSE),
(@questao_instalada_id, 'Executar o script antes do início da análise do HTML', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é uma diferença importante entre async e defer em scripts externos clássicos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'async impede download paralelo; defer obriga download sequencial', FALSE),
(@questao_instalada_id, 'async funciona apenas com CSS; defer apenas com imagens', FALSE),
(@questao_instalada_id, 'async garante a ordem dos scripts; defer nunca executa', FALSE),
(@questao_instalada_id, 'async executa quando estiver pronto; defer aguarda a análise do HTML', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a vantagem de incluir width e height corretos em imagens HTML?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir que a imagem seja copiada', FALSE),
(@questao_instalada_id, 'Converter automaticamente a imagem para SVG', FALSE),
(@questao_instalada_id, 'Reduzir sempre o tamanho em bytes do arquivo', FALSE),
(@questao_instalada_id, 'Reservar espaço e reduzir mudanças inesperadas de layout', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Ao usar input type="email", qual afirmação é correta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O navegador confirma que a caixa postal existe', FALSE),
(@questao_instalada_id, 'O envio dispensa validação no servidor', FALSE),
(@questao_instalada_id, 'O navegador pode validar o formato, mas o servidor também precisa validar', TRUE),
(@questao_instalada_id, 'O campo fica criptografado automaticamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Por que evitar usar placeholder como único rótulo de um campo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque placeholder envia o formulário automaticamente', FALSE),
(@questao_instalada_id, 'Porque placeholder substitui o atributo name', FALSE),
(@questao_instalada_id, 'Porque placeholder é exclusivo de campos de senha', FALSE),
(@questao_instalada_id, 'Porque ele pode desaparecer durante a digitação e prejudicar a acessibilidade', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual estrutura HTML representa uma tabela com cabeçalho e corpo de forma semântica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'table com thead e tbody', TRUE),
(@questao_instalada_id, 'form com fieldset e legend', FALSE),
(@questao_instalada_id, 'div com span e br', FALSE),
(@questao_instalada_id, 'ul com li e nav', FALSE);

-- Origem: seeds/modulo_1/questoes_programacao_web1_facil.sql

SET @quiz_web1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'O que significa HTML?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sistema operacional para servidores', FALSE),
(@questao_instalada_id, 'Linguagem de Marcação de Hipertexto', TRUE),
(@questao_instalada_id, 'Protocolo de transferência de arquivos', FALSE),
(@questao_instalada_id, 'Linguagem de programação de banco de dados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a função principal do HTML?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir a velocidade da internet', FALSE),
(@questao_instalada_id, 'Estruturar o conteúdo de páginas web', TRUE),
(@questao_instalada_id, 'Gerenciar processos do computador', FALSE),
(@questao_instalada_id, 'Criptografar o tráfego da rede', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento HTML representa um parágrafo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<table>', FALSE),
(@questao_instalada_id, '<p>', TRUE),
(@questao_instalada_id, '<head>', FALSE),
(@questao_instalada_id, '<img>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento cria um título principal na página?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<h1>', TRUE),
(@questao_instalada_id, '<br>', FALSE),
(@questao_instalada_id, '<span>', FALSE),
(@questao_instalada_id, '<footer>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo informa o destino de um link HTML?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'href', TRUE),
(@questao_instalada_id, 'class', FALSE),
(@questao_instalada_id, 'alt', FALSE),
(@questao_instalada_id, 'src', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento é usado para inserir uma imagem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<form>', FALSE),
(@questao_instalada_id, '<img>', TRUE),
(@questao_instalada_id, '<ul>', FALSE),
(@questao_instalada_id, '<a>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo indica o endereço da imagem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'method', FALSE),
(@questao_instalada_id, 'target', FALSE),
(@questao_instalada_id, 'src', TRUE),
(@questao_instalada_id, 'href', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento representa uma lista não ordenada?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<ul>', TRUE),
(@questao_instalada_id, '<tr>', FALSE),
(@questao_instalada_id, '<dl>', FALSE),
(@questao_instalada_id, '<ol>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento representa um item de lista?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<nav>', FALSE),
(@questao_instalada_id, '<li>', TRUE),
(@questao_instalada_id, '<td>', FALSE),
(@questao_instalada_id, '<meta>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento insere uma quebra de linha?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<section>', FALSE),
(@questao_instalada_id, '<hr>', FALSE),
(@questao_instalada_id, '<strong>', FALSE),
(@questao_instalada_id, '<br>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento HTML identifica o conteúdo principal do documento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<aside>', FALSE),
(@questao_instalada_id, '<title>', FALSE),
(@questao_instalada_id, '<head>', FALSE),
(@questao_instalada_id, '<main>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento representa uma área de navegação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<time>', FALSE),
(@questao_instalada_id, '<small>', FALSE),
(@questao_instalada_id, '<mark>', FALSE),
(@questao_instalada_id, '<nav>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento define o título exibido na aba do navegador?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<title>', TRUE),
(@questao_instalada_id, '<h2>', FALSE),
(@questao_instalada_id, '<label>', FALSE),
(@questao_instalada_id, '<header>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Em qual seção ficam metadados e referências a estilos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<body>', FALSE),
(@questao_instalada_id, '<head>', TRUE),
(@questao_instalada_id, '<main>', FALSE),
(@questao_instalada_id, '<footer>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo fornece texto alternativo para imagens?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'height', FALSE),
(@questao_instalada_id, 'src', FALSE),
(@questao_instalada_id, 'width', FALSE),
(@questao_instalada_id, 'alt', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento HTML cria um formulário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<article>', FALSE),
(@questao_instalada_id, '<form>', TRUE),
(@questao_instalada_id, '<fieldset>', FALSE),
(@questao_instalada_id, '<figure>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento permite digitar texto em um formulário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<output>', FALSE),
(@questao_instalada_id, '<legend>', FALSE),
(@questao_instalada_id, '<progress>', FALSE),
(@questao_instalada_id, '<input>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento cria um botão clicável?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<address>', FALSE),
(@questao_instalada_id, '<button>', TRUE),
(@questao_instalada_id, '<summary>', FALSE),
(@questao_instalada_id, '<caption>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual declaração indica HTML5 no início do documento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<meta html="5">', FALSE),
(@questao_instalada_id, '<doctype version="html">', FALSE),
(@questao_instalada_id, '<html version="5">', FALSE),
(@questao_instalada_id, '<!DOCTYPE html>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento contém o conteúdo visível da página?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<head>', FALSE),
(@questao_instalada_id, '<body>', TRUE),
(@questao_instalada_id, '<link>', FALSE),
(@questao_instalada_id, '<meta>', FALSE);

-- Origem: seeds/modulo_1/questoes_programacao_web1_media.sql

SET @quiz_web1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web I'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Para associar um rótulo a um campo de formulário, qual combinação é adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'alt no label igual ao type do input', FALSE),
(@questao_instalada_id, 'class no label igual ao name do input', FALSE),
(@questao_instalada_id, 'for no label igual ao id do input', TRUE),
(@questao_instalada_id, 'href no label igual ao src do input', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a diferença entre id e class em HTML?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'id define o idioma; class define a codificação', FALSE),
(@questao_instalada_id, 'id é obrigatório em todos os elementos; class é proibido', FALSE),
(@questao_instalada_id, 'id só funciona em imagens; class só funciona em links', FALSE),
(@questao_instalada_id, 'id identifica um elemento de forma única no documento; class pode agrupar vários', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Para tornar um campo obrigatório antes do envio, qual atributo HTML pode ser usado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'hidden', FALSE),
(@questao_instalada_id, 'readonly', FALSE),
(@questao_instalada_id, 'multiple', FALSE),
(@questao_instalada_id, 'required', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo de input informa o tipo de dado esperado, como email?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'action', FALSE),
(@questao_instalada_id, 'scope', FALSE),
(@questao_instalada_id, 'for', FALSE),
(@questao_instalada_id, 'type', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual método de formulário coloca os parâmetros normalmente na URL da requisição?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PUT', FALSE),
(@questao_instalada_id, 'POST', FALSE),
(@questao_instalada_id, 'PATCH', FALSE),
(@questao_instalada_id, 'GET', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo do form indica para onde os dados serão enviados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'action', TRUE),
(@questao_instalada_id, 'alt', FALSE),
(@questao_instalada_id, 'rel', FALSE),
(@questao_instalada_id, 'download', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento agrupa campos relacionados de um formulário?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<fieldset>', TRUE),
(@questao_instalada_id, '<source>', FALSE),
(@questao_instalada_id, '<abbr>', FALSE),
(@questao_instalada_id, '<template>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento associa uma legenda a um fieldset?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<caption>', FALSE),
(@questao_instalada_id, '<legend>', TRUE),
(@questao_instalada_id, '<label>', FALSE),
(@questao_instalada_id, '<figcaption>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento é mais adequado para uma tabela de dados tabulares?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<div>', FALSE),
(@questao_instalada_id, '<nav>', FALSE),
(@questao_instalada_id, '<article>', FALSE),
(@questao_instalada_id, '<table>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento representa uma célula de cabeçalho de tabela?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<tbody>', FALSE),
(@questao_instalada_id, '<td>', FALSE),
(@questao_instalada_id, '<tr>', FALSE),
(@questao_instalada_id, '<th>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo permite a uma célula ocupar várias colunas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'rowspan', FALSE),
(@questao_instalada_id, 'scope', FALSE),
(@questao_instalada_id, 'headers', FALSE),
(@questao_instalada_id, 'colspan', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a finalidade do atributo lang no elemento html?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir a linguagem de programação do servidor', FALSE),
(@questao_instalada_id, 'Determinar a resolução da tela', FALSE),
(@questao_instalada_id, 'Escolher o navegador padrão', FALSE),
(@questao_instalada_id, 'Informar o idioma principal do documento', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual metatag é usada para definir a codificação UTF-8?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<meta name="html" content="UTF-8">', FALSE),
(@questao_instalada_id, '<meta lang="UTF-8">', FALSE),
(@questao_instalada_id, '<meta charset="UTF-8">', TRUE),
(@questao_instalada_id, '<meta encoding="ASCII">', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a função da metatag viewport em páginas responsivas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Carregar imagens em segundo plano', FALSE),
(@questao_instalada_id, 'Substituir a folha de estilos', FALSE),
(@questao_instalada_id, 'Orientar o dimensionamento da área de visualização em dispositivos', TRUE),
(@questao_instalada_id, 'Impedir o uso de dispositivos móveis', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento semântico representa conteúdo independente, como uma postagem?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<span>', FALSE),
(@questao_instalada_id, '<br>', FALSE),
(@questao_instalada_id, '<article>', TRUE),
(@questao_instalada_id, '<b>', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento semântico representa uma seção temática do documento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<em>', FALSE),
(@questao_instalada_id, '<input>', FALSE),
(@questao_instalada_id, '<img>', FALSE),
(@questao_instalada_id, '<section>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual elemento representa o rodapé de uma página ou seção?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '<label>', FALSE),
(@questao_instalada_id, '<main>', FALSE),
(@questao_instalada_id, '<figure>', FALSE),
(@questao_instalada_id, '<footer>', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual atributo em um link pode abrir o destino em nova aba ou janela?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'rel="open"', FALSE),
(@questao_instalada_id, 'src="_blank"', FALSE),
(@questao_instalada_id, 'method="new"', FALSE),
(@questao_instalada_id, 'target="_blank"', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a finalidade de rel="noopener" em um link com target="_blank"?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir que a página aberta acesse window.opener em navegadores compatíveis', TRUE),
(@questao_instalada_id, 'Obrigar a página a usar HTTPS', FALSE),
(@questao_instalada_id, 'Ocultar o endereço de destino', FALSE),
(@questao_instalada_id, 'Fazer o link funcionar sem internet', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web1_id, 'Qual é a diferença básica entre caminhos relativos e absolutos em URLs?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Relativos sempre usam HTTPS; absolutos usam HTTP', FALSE),
(@questao_instalada_id, 'Relativos são exclusivos de imagens; absolutos de textos', FALSE),
(@questao_instalada_id, 'Relativos não podem apontar para arquivos HTML', FALSE),
(@questao_instalada_id, 'Relativos dependem de uma base; absolutos incluem esquema e endereço completo', TRUE);

-- Origem: seeds/modulo_1/questoes_ptic_dificil.sql

SET @quiz_ptic_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Tecnologia de Informação e Comunicação'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Uma estação apresenta falhas apenas ao resolver nomes de sites, mas acessa um servidor pelo endereço IP. Qual serviço deve ser investigado primeiro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DNS.', TRUE),
(@questao_instalada_id, 'DHCP para concessão de energia.', FALSE),
(@questao_instalada_id, 'Bluetooth.', FALSE),
(@questao_instalada_id, 'Controlador de vídeo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um computador apresenta 100% de uso de disco por um processo de indexação. Qual é a primeira análise técnica mais apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir imediatamente a placa-mãe.', FALSE),
(@questao_instalada_id, 'Verificar no monitor de recursos o processo e sua atividade de E/S.', TRUE),
(@questao_instalada_id, 'Apagar todos os arquivos temporários sem avaliação.', FALSE),
(@questao_instalada_id, 'Desativar permanentemente as atualizações.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em uma rede com máscara 255.255.255.0, qual endereço pertence à mesma sub-rede de 192.168.10.25/24?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '192.168.11.20.', FALSE),
(@questao_instalada_id, '192.168.9.25.', FALSE),
(@questao_instalada_id, '192.168.10.200.', TRUE),
(@questao_instalada_id, '192.168.20.25.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual cenário demonstra autenticação multifator verdadeira?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Senha e pergunta secreta baseada em informação memorizada.', FALSE),
(@questao_instalada_id, 'Senha e PIN, ambos memorizados.', FALSE),
(@questao_instalada_id, 'Duas senhas diferentes.', FALSE),
(@questao_instalada_id, 'Senha e confirmação em aplicativo autenticador no celular.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Ao avaliar uma solução de backup, o que o objetivo RPO expressa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A perda máxima de dados aceitável medida em tempo.', TRUE),
(@questao_instalada_id, 'O tempo necessário para trocar um SSD.', FALSE),
(@questao_instalada_id, 'A taxa de transferência máxima da rede.', FALSE),
(@questao_instalada_id, 'O número de usuários simultâneos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a melhor justificativa para testar a restauração de um backup?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar o espaço livre no disco.', FALSE),
(@questao_instalada_id, 'Comprovar que a cópia pode recuperar os dados necessários.', TRUE),
(@questao_instalada_id, 'Substituir o controle de acesso.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de manter versões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um site mostra um certificado TLS expirado. Qual interpretação é correta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O site é necessariamente fraudulento.', FALSE),
(@questao_instalada_id, 'O conteúdo foi comprovadamente alterado.', FALSE),
(@questao_instalada_id, 'A validação de identidade e da conexão segura não pode ser considerada normal sem investigar o alerta.', TRUE),
(@questao_instalada_id, 'O problema se resolve informando a senha novamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual procedimento preserva melhor a rastreabilidade de mudanças em documentos de um projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sobrescrever versões sem registro.', FALSE),
(@questao_instalada_id, 'Enviar cópias com nomes aleatórios.', FALSE),
(@questao_instalada_id, 'Compartilhar uma única senha entre os integrantes.', FALSE),
(@questao_instalada_id, 'Usar controle de versões com histórico e identificação das alterações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Uma conta possui acesso administrativo sem necessidade operacional. Qual é o risco mais diretamente associado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumento do impacto potencial de uso indevido ou comprometimento.', TRUE),
(@questao_instalada_id, 'Redução automática do espaço em disco.', FALSE),
(@questao_instalada_id, 'Perda da conexão HDMI.', FALSE),
(@questao_instalada_id, 'Incompatibilidade inevitável com navegadores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em um laboratório, computadores obtêm IP automaticamente, mas um deles recebe 169.254.x.x. Qual hipótese inicial é plausível?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Falha no driver de áudio.', FALSE),
(@questao_instalada_id, 'Ausência de resposta do DHCP, levando à autoconfiguração de endereço local.', TRUE),
(@questao_instalada_id, 'Defeito obrigatório na CPU.', FALSE),
(@questao_instalada_id, 'Excesso de arquivos PDF.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual medida ajuda a garantir a integridade de um arquivo baixado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conferir apenas o nome do arquivo.', FALSE),
(@questao_instalada_id, 'Abrir o arquivo sem proteção.', FALSE),
(@questao_instalada_id, 'Comparar seu hash com um valor confiável publicado pelo fornecedor.', TRUE),
(@questao_instalada_id, 'Renomear a extensão antes de executar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um sistema informa espaço livre, mas falha ao salvar arquivos em uma pasta compartilhada. Qual verificação é prioritária?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Brilho da tela.', FALSE),
(@questao_instalada_id, 'Tipo de mouse conectado.', FALSE),
(@questao_instalada_id, 'Tema do sistema operacional.', FALSE),
(@questao_instalada_id, 'Permissões de escrita e eventuais cotas do usuário.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a diferença entre criptografia e hash criptográfico em uso típico?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criptografia permite recuperar o conteúdo com chave adequada; hash gera um resumo sem reversão direta.', TRUE),
(@questao_instalada_id, 'Ambos permitem recuperar o texto original sem chave.', FALSE),
(@questao_instalada_id, 'Hash substitui obrigatoriamente a autenticação.', FALSE),
(@questao_instalada_id, 'Criptografia impede qualquer alteração no hardware.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Ao escolher uma plataforma de colaboração para dados escolares, qual critério é essencial?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quantidade de temas visuais disponíveis.', FALSE),
(@questao_instalada_id, 'Controles de acesso, retenção e proteção dos dados pessoais.', TRUE),
(@questao_instalada_id, 'Número de emojis suportados.', FALSE),
(@questao_instalada_id, 'Possibilidade de compartilhar contas entre todos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em uma rede local, qual teste ajuda a distinguir falha de resolução DNS de falha geral de conectividade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Trocar o papel de parede.', FALSE),
(@questao_instalada_id, 'Reiniciar a impressora sem verificar a rede.', FALSE),
(@questao_instalada_id, 'Comparar acesso por IP com acesso por nome de domínio.', TRUE),
(@questao_instalada_id, 'Excluir o histórico de downloads.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual prática reduz o risco de uma alteração de configuração causar indisponibilidade prolongada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Modificar vários serviços sem registro.', FALSE),
(@questao_instalada_id, 'Aplicar mudanças diretamente sem avaliação.', FALSE),
(@questao_instalada_id, 'Ignorar dependências entre sistemas.', FALSE),
(@questao_instalada_id, 'Planejar janela de mudança, registrar configuração anterior e definir reversão.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Por que uma cópia de segurança conectada permanentemente ao computador pode ser insuficiente contra ransomware?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque o malware pode alcançar e cifrar também a cópia acessível.', TRUE),
(@questao_instalada_id, 'Porque backups só funcionam em mídias ópticas.', FALSE),
(@questao_instalada_id, 'Porque ransomware não afeta armazenamento externo.', FALSE),
(@questao_instalada_id, 'Porque arquivos copiados deixam de ter permissões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual mecanismo permite verificar se um pacote de software foi assinado por um fornecedor confiável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar manualmente o nome do executável.', FALSE),
(@questao_instalada_id, 'Validar a assinatura digital e a cadeia de confiança correspondente.', TRUE),
(@questao_instalada_id, 'Desativar o antivírus.', FALSE),
(@questao_instalada_id, 'Comparar apenas o tamanho visual do ícone.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um serviço apresenta falhas intermitentes após uma atualização. Qual abordagem facilita identificar a causa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reinstalar todos os aplicativos sem registrar evidências.', FALSE),
(@questao_instalada_id, 'Trocar imediatamente todos os cabos.', FALSE),
(@questao_instalada_id, 'Correlacionar horários dos erros nos logs com as mudanças implantadas.', TRUE),
(@questao_instalada_id, 'Apagar logs antigos antes da análise.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em um plano básico de continuidade, o que significa RTO?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quantidade de versões armazenadas.', FALSE),
(@questao_instalada_id, 'Nível de criptografia de um arquivo.', FALSE),
(@questao_instalada_id, 'Número de permissões administrativas.', FALSE),
(@questao_instalada_id, 'Tempo máximo desejado para restaurar um serviço após uma interrupção.', TRUE);

-- Origem: seeds/modulo_1/questoes_ptic_facil.sql

SET @quiz_ptic_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Tecnologia de Informação e Comunicação'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a principal função de um sistema operacional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Gerenciar os recursos do computador e executar programas.', TRUE),
(@questao_instalada_id, 'Criar apenas documentos de texto.', FALSE),
(@questao_instalada_id, 'Substituir os componentes físicos.', FALSE),
(@questao_instalada_id, 'Fornecer energia ao computador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual componente executa instruções e operações lógicas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Monitor.', FALSE),
(@questao_instalada_id, 'Processador (CPU).', TRUE),
(@questao_instalada_id, 'Teclado.', FALSE),
(@questao_instalada_id, 'Fonte de alimentação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que significa a sigla TIC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Tecnologia Integrada de Computadores.', FALSE),
(@questao_instalada_id, 'Técnicas de Internet Comercial.', FALSE),
(@questao_instalada_id, 'Tecnologia da Informação e Comunicação.', TRUE),
(@questao_instalada_id, 'Transferência Interna de Códigos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é um dispositivo de entrada de dados?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impressora.', FALSE),
(@questao_instalada_id, 'Projetor.', FALSE),
(@questao_instalada_id, 'Monitor.', FALSE),
(@questao_instalada_id, 'Teclado.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Para que serve um navegador web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Acessar e visualizar páginas e aplicações da web.', TRUE),
(@questao_instalada_id, 'Controlar a tensão da fonte.', FALSE),
(@questao_instalada_id, 'Formatar automaticamente discos.', FALSE),
(@questao_instalada_id, 'Substituir a memória RAM.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual dispositivo armazena arquivos mesmo após o desligamento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Memória cache.', FALSE),
(@questao_instalada_id, 'SSD.', TRUE),
(@questao_instalada_id, 'Registrador da CPU.', FALSE),
(@questao_instalada_id, 'Memória RAM volátil.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a função principal da memória RAM?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar dados permanentemente sem energia.', FALSE),
(@questao_instalada_id, 'Transmitir sinais de vídeo ao monitor.', FALSE),
(@questao_instalada_id, 'Manter temporariamente dados e programas em uso.', TRUE),
(@questao_instalada_id, 'Refrigerar o processador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual alternativa apresenta um exemplo de software aplicativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Placa-mãe.', FALSE),
(@questao_instalada_id, 'Memória RAM.', FALSE),
(@questao_instalada_id, 'Cabo HDMI.', FALSE),
(@questao_instalada_id, 'Editor de textos.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que é um arquivo digital?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma unidade de dados armazenada com nome e formato.', TRUE),
(@questao_instalada_id, 'Uma peça física do computador.', FALSE),
(@questao_instalada_id, 'Uma conexão elétrica da placa-mãe.', FALSE),
(@questao_instalada_id, 'Um equipamento de rede.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a finalidade de uma pasta no sistema de arquivos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a frequência da CPU.', FALSE),
(@questao_instalada_id, 'Organizar arquivos e outras pastas.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de backups.', FALSE),
(@questao_instalada_id, 'Transformar arquivos em hardware.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual tecnologia é usada para conectar dispositivos em uma rede local sem fio?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'USB.', FALSE),
(@questao_instalada_id, 'HDMI.', FALSE),
(@questao_instalada_id, 'Wi-Fi.', TRUE),
(@questao_instalada_id, 'SATA.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual periférico apresenta informações visuais ao usuário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Microfone.', FALSE),
(@questao_instalada_id, 'Scanner.', FALSE),
(@questao_instalada_id, 'Mouse.', FALSE),
(@questao_instalada_id, 'Monitor.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que é um backup?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma cópia de dados para possível recuperação.', TRUE),
(@questao_instalada_id, 'Um antivírus instalado automaticamente.', FALSE),
(@questao_instalada_id, 'Um tipo de processador.', FALSE),
(@questao_instalada_id, 'Uma senha temporária.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é um exemplo de sistema operacional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Google Chrome.', FALSE),
(@questao_instalada_id, 'Ubuntu.', TRUE),
(@questao_instalada_id, 'LibreOffice Writer.', FALSE),
(@questao_instalada_id, 'Adobe Acrobat Reader.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que caracteriza uma senha forte?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conter apenas o nome do usuário.', FALSE),
(@questao_instalada_id, 'Ser igual em todos os serviços.', FALSE),
(@questao_instalada_id, 'Ser longa e difícil de adivinhar.', TRUE),
(@questao_instalada_id, 'Conter somente quatro números sequenciais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual dispositivo permite apontar e clicar em elementos da interface?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impressora.', FALSE),
(@questao_instalada_id, 'Caixa de som.', FALSE),
(@questao_instalada_id, 'Projetor.', FALSE),
(@questao_instalada_id, 'Mouse.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que é hardware?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conjunto dos componentes físicos de um sistema computacional.', TRUE),
(@questao_instalada_id, 'Conjunto de aplicativos instalados.', FALSE),
(@questao_instalada_id, 'Lista de senhas salvas.', FALSE),
(@questao_instalada_id, 'Conteúdo de uma página web.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a função de um mecanismo de busca na web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Instalar automaticamente o sistema operacional.', FALSE),
(@questao_instalada_id, 'Localizar informações e páginas por consultas.', TRUE),
(@questao_instalada_id, 'Substituir a conexão com a internet.', FALSE),
(@questao_instalada_id, 'Aumentar a capacidade física do SSD.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que indica a extensão .pdf em um arquivo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Que o arquivo é necessariamente um vídeo.', FALSE),
(@questao_instalada_id, 'Que o arquivo é um executável do sistema.', FALSE),
(@questao_instalada_id, 'Que o arquivo usa um formato de documento portátil.', TRUE),
(@questao_instalada_id, 'Que o arquivo contém apenas áudio.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual atitude ajuda a proteger informações pessoais?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar senhas com colegas.', FALSE),
(@questao_instalada_id, 'Abrir qualquer anexo desconhecido.', FALSE),
(@questao_instalada_id, 'Desativar todas as atualizações.', FALSE),
(@questao_instalada_id, 'Usar autenticação em duas etapas quando disponível.', TRUE);

-- Origem: seeds/modulo_1/questoes_ptic_media.sql

SET @quiz_ptic_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Tecnologia de Informação e Comunicação'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a diferença central entre RAM e armazenamento em SSD?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A RAM é volátil; o SSD mantém os dados sem energia.', TRUE),
(@questao_instalada_id, 'O SSD executa instruções; a RAM fornece energia.', FALSE),
(@questao_instalada_id, 'Ambos perdem dados quando desligados.', FALSE),
(@questao_instalada_id, 'A RAM só armazena imagens; o SSD só textos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um computador está lento ao abrir muitos aplicativos e usa quase toda a RAM. Qual ação tende a aliviar a pressão imediata sobre a memória?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar o brilho do monitor.', FALSE),
(@questao_instalada_id, 'Fechar aplicativos desnecessários.', TRUE),
(@questao_instalada_id, 'Trocar o cabo de rede.', FALSE),
(@questao_instalada_id, 'Alterar o papel de parede.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em uma rede doméstica, qual é a função típica do roteador?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar documentos do usuário.', FALSE),
(@questao_instalada_id, 'Exibir páginas HTML.', FALSE),
(@questao_instalada_id, 'Encaminhar tráfego entre redes, como a rede local e a internet.', TRUE),
(@questao_instalada_id, 'Executar o sistema operacional dos notebooks.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que diferencia o endereço IP do endereço MAC em uma rede?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ambos identificam somente usuários.', FALSE),
(@questao_instalada_id, 'O MAC é sempre o endereço público na internet.', FALSE),
(@questao_instalada_id, 'O IP é o nome do computador; o MAC é a senha.', FALSE),
(@questao_instalada_id, 'O IP identifica logicamente uma interface na rede; o MAC identifica a interface no enlace.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Por que instalar atualizações de segurança do sistema operacional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para corrigir vulnerabilidades conhecidas e reduzir riscos.', TRUE),
(@questao_instalada_id, 'Para dispensar cópias de segurança.', FALSE),
(@questao_instalada_id, 'Para impedir todo e qualquer ataque.', FALSE),
(@questao_instalada_id, 'Para eliminar a necessidade de senhas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual prática reduz o risco de perda de dados em um projeto escolar?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter a única cópia em um pendrive.', FALSE),
(@questao_instalada_id, 'Fazer backups periódicos e verificar se podem ser restaurados.', TRUE),
(@questao_instalada_id, 'Salvar arquivos somente na área de trabalho.', FALSE),
(@questao_instalada_id, 'Desativar o histórico de versões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Ao receber um e-mail pedindo sua senha por um link inesperado, qual conduta é mais segura?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Responder com a senha para confirmar identidade.', FALSE),
(@questao_instalada_id, 'Abrir o link para conferir a aparência da página.', FALSE),
(@questao_instalada_id, 'Acessar o serviço pelo endereço oficial e verificar a solicitação.', TRUE),
(@questao_instalada_id, 'Encaminhar a mensagem a todos os contatos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a principal finalidade do DNS na navegação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criptografar fisicamente os cabos.', FALSE),
(@questao_instalada_id, 'Substituir o roteador.', FALSE),
(@questao_instalada_id, 'Aumentar a memória disponível.', FALSE),
(@questao_instalada_id, 'Traduzir nomes de domínio em endereços IP, entre outras consultas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um arquivo de 2 GB precisa ser copiado para um pendrive formatado em FAT32. Qual afirmação está correta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O arquivo está abaixo do limite aproximado de 4 GB por arquivo do FAT32.', TRUE),
(@questao_instalada_id, 'O FAT32 aceita somente arquivos menores que 1 MB.', FALSE),
(@questao_instalada_id, 'O FAT32 não permite arquivos de vídeo.', FALSE),
(@questao_instalada_id, 'O FAT32 só funciona com arquivos de texto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a diferença entre HTTP e HTTPS?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HTTP é exclusivo para redes locais.', FALSE),
(@questao_instalada_id, 'HTTPS utiliza TLS para proteger a comunicação em trânsito.', TRUE),
(@questao_instalada_id, 'HTTPS dispensa a verificação de certificados.', FALSE),
(@questao_instalada_id, 'HTTP garante sigilo por padrão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual recurso ajuda a localizar a origem de uma falha recorrente no sistema?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Mudar o nome da pasta.', FALSE),
(@questao_instalada_id, 'Diminuir a resolução da tela.', FALSE),
(@questao_instalada_id, 'Consultar logs e mensagens de erro.', TRUE),
(@questao_instalada_id, 'Excluir documentos antigos aleatoriamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Em uma planilha, para que serve uma fórmula como =SOMA(B2:B10)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Formatar as células como texto.', FALSE),
(@questao_instalada_id, 'Ordenar os registros alfabeticamente.', FALSE),
(@questao_instalada_id, 'Bloquear a edição da planilha.', FALSE),
(@questao_instalada_id, 'Calcular a soma dos valores no intervalo indicado.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é o benefício principal do armazenamento em nuvem para um grupo de trabalho?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir acesso e colaboração remotos conforme as permissões configuradas.', TRUE),
(@questao_instalada_id, 'Garantir acesso sem internet em qualquer circunstância.', FALSE),
(@questao_instalada_id, 'Eliminar todos os riscos de perda de dados.', FALSE),
(@questao_instalada_id, 'Tornar desnecessário controlar quem pode editar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual medida é adequada antes de instalar um aplicativo desconhecido?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desativar a proteção do sistema.', FALSE),
(@questao_instalada_id, 'Verificar a procedência, permissões e reputação do fornecedor.', TRUE),
(@questao_instalada_id, 'Conceder acesso irrestrito aos arquivos.', FALSE),
(@questao_instalada_id, 'Compartilhar a senha do administrador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'O que é virtualização de máquinas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Transformar programas em componentes físicos.', FALSE),
(@questao_instalada_id, 'Criar cópias de arquivos por e-mail.', FALSE),
(@questao_instalada_id, 'Executar ambientes computacionais virtuais sobre recursos físicos.', TRUE),
(@questao_instalada_id, 'Usar obrigatoriamente dois monitores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Um usuário apagou acidentalmente um arquivo compartilhado. Qual recurso pode facilitar a recuperação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a velocidade da internet.', FALSE),
(@questao_instalada_id, 'Trocar o teclado.', FALSE),
(@questao_instalada_id, 'Limpar o cache do navegador.', FALSE),
(@questao_instalada_id, 'Histórico de versões ou lixeira do serviço, quando disponíveis.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a finalidade do princípio do menor privilégio?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conceder apenas as permissões necessárias a cada usuário ou processo.', TRUE),
(@questao_instalada_id, 'Permitir que todos sejam administradores.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de autenticação.', FALSE),
(@questao_instalada_id, 'Bloquear o acesso de todos aos sistemas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Por que é útil padronizar nomes de arquivos em um projeto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque reduz o consumo de energia da CPU.', FALSE),
(@questao_instalada_id, 'Porque facilita busca, organização e identificação de versões.', TRUE),
(@questao_instalada_id, 'Porque substitui a necessidade de documentação.', FALSE),
(@questao_instalada_id, 'Porque impede automaticamente edições indevidas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Qual é a função de um firewall de rede ou de host?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar backups automaticamente.', FALSE),
(@questao_instalada_id, 'Converter arquivos PDF em texto.', FALSE),
(@questao_instalada_id, 'Filtrar conexões segundo regras de segurança.', TRUE),
(@questao_instalada_id, 'Corrigir falhas físicas da memória RAM.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ptic_id, 'Ao compartilhar um documento com colegas, qual permissão deve receber alguém que apenas precisa consultar o conteúdo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Administrador.', FALSE),
(@questao_instalada_id, 'Proprietário.', FALSE),
(@questao_instalada_id, 'Editor completo.', FALSE),
(@questao_instalada_id, 'Leitor ou visualizador.', TRUE);

-- Origem: seeds/modulo_1/questoes_sistemas_embarcados_iot_dificil.sql

SET @quiz_iot_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Sistemas Embarcados e IoT'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um ADC de 10 bits mede de 0 a 3,3 V e retorna valores de 0 a 1023. Qual tensão aproximada corresponde à leitura 512?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '0,82 V.', FALSE),
(@questao_instalada_id, '1,65 V.', TRUE),
(@questao_instalada_id, '2,50 V.', FALSE),
(@questao_instalada_id, '3,30 V.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um sensor envia 120 bytes de dados a cada 10 segundos, sem contar cabeçalhos. Quantos bytes de carga útil envia em uma hora?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '4.320 bytes.', FALSE),
(@questao_instalada_id, '12.000 bytes.', FALSE),
(@questao_instalada_id, '43.200 bytes.', TRUE),
(@questao_instalada_id, '72.000 bytes.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um LED é alimentado por 5 V, possui queda de 2 V e deve operar com 10 mA. Qual resistor em série é calculado pela Lei de Ohm?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '300 ohms.', TRUE),
(@questao_instalada_id, '100 ohms.', FALSE),
(@questao_instalada_id, '500 ohms.', FALSE),
(@questao_instalada_id, '30 ohms.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em MQTT, o que o nível de QoS 1 garante no protocolo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Entrega exatamente uma vez.', FALSE),
(@questao_instalada_id, 'Entrega pelo menos uma vez, podendo haver duplicações.', TRUE),
(@questao_instalada_id, 'Entrega sem confirmação de recebimento.', FALSE),
(@questao_instalada_id, 'Entrega somente quando o dispositivo está offline.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual mecanismo reduz o risco de interceptação de dados em trânsito entre dispositivo IoT e servidor?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desativar autenticação.', FALSE),
(@questao_instalada_id, 'Utilizar somente endereços IP fixos.', FALSE),
(@questao_instalada_id, 'Utilizar comunicação criptografada com TLS.', TRUE),
(@questao_instalada_id, 'Transmitir dados em texto puro.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em um sensor sujeito a ruído esporádico, qual medida pode suavizar variações aleatórias de leitura?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar uma média móvel às leituras.', TRUE),
(@questao_instalada_id, 'Aumentar o ruído artificialmente.', FALSE),
(@questao_instalada_id, 'Eliminar todas as medições.', FALSE),
(@questao_instalada_id, 'Desativar permanentemente o sensor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um nó IoT mede temperatura a cada 2 segundos, mas transmite a cada 60 segundos. Quantas amostras completas acumula entre transmissões, desconsiderando a medição inicial?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '10 amostras.', FALSE),
(@questao_instalada_id, '20 amostras.', FALSE),
(@questao_instalada_id, '60 amostras.', FALSE),
(@questao_instalada_id, '30 amostras.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que uma rotina de interrupção deve ser mantida curta em muitos microcontroladores?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para impedir que o microcontrolador execute outras tarefas.', FALSE),
(@questao_instalada_id, 'Para reduzir latência e evitar bloquear outras interrupções.', TRUE),
(@questao_instalada_id, 'Para aumentar o consumo de memória.', FALSE),
(@questao_instalada_id, 'Para substituir o programa principal.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual abordagem ajuda a impedir que comandos MQTT de dispositivos não autorizados acionem um atuador?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir acesso anônimo a todos os tópicos.', FALSE),
(@questao_instalada_id, 'Publicar comandos sem autenticação.', FALSE),
(@questao_instalada_id, 'Aplicar autenticação e autorização por tópicos.', TRUE),
(@questao_instalada_id, 'Desativar o controle de acesso do broker.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um dispositivo utiliza uma entrada de 3,3 V que não é tolerante a 5 V. Como conectar com segurança uma saída digital de 5 V?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar um conversor de nível lógico adequado.', TRUE),
(@questao_instalada_id, 'Conectar diretamente sem verificar a tensão.', FALSE),
(@questao_instalada_id, 'Aumentar a tensão para 12 V.', FALSE),
(@questao_instalada_id, 'Remover a referência de terra do circuito.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é uma consequência de gravar continuamente dados em memória flash sem controlar o número de escritas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumento ilimitado da capacidade.', FALSE),
(@questao_instalada_id, 'Eliminação do consumo elétrico.', FALSE),
(@questao_instalada_id, 'Melhoria automática da velocidade.', FALSE),
(@questao_instalada_id, 'Desgaste das células e redução da vida útil.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma atualização OTA de firmware, qual medida ajuda a evitar a instalação de código adulterado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aceitar qualquer firmware recebido.', FALSE),
(@questao_instalada_id, 'Verificar a assinatura digital do firmware.', TRUE),
(@questao_instalada_id, 'Desativar todas as verificações.', FALSE),
(@questao_instalada_id, 'Utilizar apenas o nome do arquivo como validação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma rede de sensores com conexão intermitente, qual estratégia reduz perda de medições durante quedas de internet?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descartar imediatamente todas as medições.', FALSE),
(@questao_instalada_id, 'Desligar permanentemente o dispositivo.', FALSE),
(@questao_instalada_id, 'Armazenar temporariamente os dados e reenviar depois.', TRUE),
(@questao_instalada_id, 'Transmitir somente valores aleatórios.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um motor exige 500 mA, mas o GPIO suporta apenas poucos miliampères. Qual solução é apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar um transistor ou driver adequado para acionar o motor.', TRUE),
(@questao_instalada_id, 'Ligar o motor diretamente ao GPIO.', FALSE),
(@questao_instalada_id, 'Aumentar a corrente máxima do GPIO por software.', FALSE),
(@questao_instalada_id, 'Eliminar a alimentação externa do motor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma leitura I2C com vários periféricos, qual problema ocorre se dois dispositivos usam o mesmo endereço e não oferecem mecanismo de seleção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A comunicação fica automaticamente mais rápida.', FALSE),
(@questao_instalada_id, 'Os dispositivos recebem novos endereços automaticamente.', FALSE),
(@questao_instalada_id, 'O barramento deixa de precisar de resistores pull-up.', FALSE),
(@questao_instalada_id, 'Pode ocorrer conflito de endereçamento e comunicação incorreta.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em um dispositivo que mede pressão, qual é a diferença entre calibração e resolução?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Calibração e resolução representam exatamente a mesma propriedade.', FALSE),
(@questao_instalada_id, 'Calibração ajusta a correspondência com a referência; resolução define o menor incremento distinguível.', TRUE),
(@questao_instalada_id, 'Resolução elimina qualquer erro de medição.', FALSE),
(@questao_instalada_id, 'Calibração determina apenas a velocidade da rede.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Um sensor consome 60 mA ativo por 1 segundo e 1 mA em repouso por 59 segundos. Qual é a corrente média aproximada no ciclo de 60 segundos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '60 mA.', FALSE),
(@questao_instalada_id, '30,5 mA.', FALSE),
(@questao_instalada_id, 'Aproximadamente 1,98 mA.', TRUE),
(@questao_instalada_id, '0,5 mA.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma automação de irrigação, qual lógica evita acionamentos repetidos quando a umidade oscila perto do limite?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar histerese com limites diferentes para ligar e desligar.', TRUE),
(@questao_instalada_id, 'Utilizar exatamente o mesmo limite sem filtragem.', FALSE),
(@questao_instalada_id, 'Ignorar permanentemente as medições.', FALSE),
(@questao_instalada_id, 'Acionar a bomba a cada leitura.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em sistemas embarcados com tarefas de prioridades distintas, o que é inversão de prioridade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quando todas as tarefas possuem a mesma prioridade.', FALSE),
(@questao_instalada_id, 'Quando uma tarefa de alta prioridade sempre executa primeiro.', FALSE),
(@questao_instalada_id, 'Quando não existem recursos compartilhados.', FALSE),
(@questao_instalada_id, 'Quando uma tarefa de alta prioridade espera por um recurso retido por uma tarefa de baixa prioridade.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Para garantir que um comando de abertura de porta não seja executado duas vezes após retransmissão, qual técnica é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar todos os comandos recebidos sem verificação.', FALSE),
(@questao_instalada_id, 'Utilizar identificadores únicos de comando e controle de idempotência.', TRUE),
(@questao_instalada_id, 'Desativar a confirmação de recebimento.', FALSE),
(@questao_instalada_id, 'Reenviar indefinidamente o comando sem identificação.', FALSE);

-- Origem: seeds/modulo_1/questoes_sistemas_embarcados_iot_facil.sql

SET @quiz_iot_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Sistemas Embarcados e IoT'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que caracteriza um sistema embarcado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'É sempre um computador de mesa.', FALSE),
(@questao_instalada_id, 'É um sistema computacional dedicado a funções específicas em um equipamento.', TRUE),
(@questao_instalada_id, 'É um programa que funciona apenas na nuvem.', FALSE),
(@questao_instalada_id, 'É qualquer site acessado pelo navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que significa a sigla IoT?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Internet das Coisas.', TRUE),
(@questao_instalada_id, 'Integração de Operadores Técnicos.', FALSE),
(@questao_instalada_id, 'Interface de Operações em Tempo Real.', FALSE),
(@questao_instalada_id, 'Internet de Transmissão Óptica.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual componente é usado para medir a temperatura ambiente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Relé eletromecânico.', FALSE),
(@questao_instalada_id, 'Motor de passo.', FALSE),
(@questao_instalada_id, 'LED indicador.', FALSE),
(@questao_instalada_id, 'Sensor de temperatura.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual componente executa ações físicas, como abrir uma válvula?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sensor de luminosidade.', FALSE),
(@questao_instalada_id, 'Resistor fixo.', FALSE),
(@questao_instalada_id, 'Atuador.', TRUE),
(@questao_instalada_id, 'Memória flash.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a função principal de um microcontrolador?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fornecer acesso à internet sem qualquer módulo.', FALSE),
(@questao_instalada_id, 'Executar um programa e controlar periféricos eletrônicos.', TRUE),
(@questao_instalada_id, 'Substituir a fonte de alimentação.', FALSE),
(@questao_instalada_id, 'Aumentar mecanicamente a velocidade de um motor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual placa é bastante utilizada no ensino de prototipagem com microcontroladores?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Arduino Uno.', TRUE),
(@questao_instalada_id, 'Placa de vídeo dedicada.', FALSE),
(@questao_instalada_id, 'Placa de rede PCIe.', FALSE),
(@questao_instalada_id, 'Placa de captura HDMI.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Para que serve um LED em um circuito de teste?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Medir diretamente a umidade do ar.', FALSE),
(@questao_instalada_id, 'Armazenar o programa do dispositivo.', FALSE),
(@questao_instalada_id, 'Converter Wi-Fi em Ethernet.', FALSE),
(@questao_instalada_id, 'Indicar visualmente um estado do circuito.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a unidade de medida de tensão elétrica?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ampere (A).', FALSE),
(@questao_instalada_id, 'Ohm (Ω).', FALSE),
(@questao_instalada_id, 'Volt (V).', TRUE),
(@questao_instalada_id, 'Watt-hora (Wh).', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a função de um resistor em série com um LED?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ampliar indefinidamente a tensão do circuito.', FALSE),
(@questao_instalada_id, 'Limitar a corrente elétrica que passa pelo LED.', TRUE),
(@questao_instalada_id, 'Armazenar os dados coletados pelo sensor.', FALSE),
(@questao_instalada_id, 'Transformar o LED em sensor de movimento.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que é um sensor em um projeto de IoT?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um dispositivo que detecta uma grandeza ou condição do ambiente.', TRUE),
(@questao_instalada_id, 'Um componente que sempre aciona um motor.', FALSE),
(@questao_instalada_id, 'Um aplicativo exclusivo para edição de imagens.', FALSE),
(@questao_instalada_id, 'Um equipamento que substitui o roteador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual tecnologia permite conexão sem fio a uma rede local e à internet?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HDMI.', FALSE),
(@questao_instalada_id, 'USB-A.', FALSE),
(@questao_instalada_id, 'SATA.', FALSE),
(@questao_instalada_id, 'Wi-Fi.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual componente pode detectar a presença de movimento em um ambiente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Buzzer passivo.', FALSE),
(@questao_instalada_id, 'Diodo retificador.', FALSE),
(@questao_instalada_id, 'Sensor PIR.', TRUE),
(@questao_instalada_id, 'Cristal oscilador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em um circuito digital, o que representa normalmente o nível lógico HIGH?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma tensão sempre igual a 220 V.', FALSE),
(@questao_instalada_id, 'Um nível elétrico interpretado como 1 lógico.', TRUE),
(@questao_instalada_id, 'Uma corrente elétrica necessariamente nula.', FALSE),
(@questao_instalada_id, 'Um erro obrigatório de comunicação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a função de uma protoboard?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir a montagem de circuitos experimentais sem solda.', TRUE),
(@questao_instalada_id, 'Gravar permanentemente um circuito impresso.', FALSE),
(@questao_instalada_id, 'Medir a velocidade de uma rede Wi-Fi.', FALSE),
(@questao_instalada_id, 'Programar um microcontrolador sem computador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual linguagem é comumente utilizada em projetos com Arduino?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SQL exclusivamente.', FALSE),
(@questao_instalada_id, 'HTML exclusivamente.', FALSE),
(@questao_instalada_id, 'CSS exclusivamente.', FALSE),
(@questao_instalada_id, 'C/C++.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que significa monitoramento remoto em IoT?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retirar todos os sensores do equipamento.', FALSE),
(@questao_instalada_id, 'Impedir que o dispositivo envie medições.', FALSE),
(@questao_instalada_id, 'Acompanhar dados de um dispositivo sem estar fisicamente ao lado dele.', TRUE),
(@questao_instalada_id, 'Controlar o equipamento apenas por botões locais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual componente pode produzir um aviso sonoro em um protótipo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'LDR.', FALSE),
(@questao_instalada_id, 'Buzzer.', TRUE),
(@questao_instalada_id, 'Potenciômetro.', FALSE),
(@questao_instalada_id, 'Capacitor cerâmico.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual sensor é usado para detectar intensidade luminosa em projetos simples?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'LDR.', TRUE),
(@questao_instalada_id, 'Relé.', FALSE),
(@questao_instalada_id, 'Servo motor.', FALSE),
(@questao_instalada_id, 'Conversor USB-serial.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que é firmware?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A estrutura metálica de um gabinete.', FALSE),
(@questao_instalada_id, 'Um tipo de cabo de alimentação.', FALSE),
(@questao_instalada_id, 'Um serviço obrigatório de armazenamento em nuvem.', FALSE),
(@questao_instalada_id, 'Software gravado para controlar o funcionamento de um dispositivo.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a finalidade de uma fonte de alimentação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Traduzir automaticamente protocolos de rede.', FALSE),
(@questao_instalada_id, 'Calcular a média das leituras do sensor.', FALSE),
(@questao_instalada_id, 'Fornecer energia elétrica adequada ao circuito.', TRUE),
(@questao_instalada_id, 'Armazenar registros em um banco de dados.', FALSE);

-- Origem: seeds/modulo_1/questoes_sistemas_embarcados_iot_medio.sql

SET @quiz_iot_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Sistemas Embarcados e IoT'
      AND d.modulo = 1
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma leitura analógica, qual é a função do conversor ADC?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter texto em sinal de rádio.', FALSE),
(@questao_instalada_id, 'Converter um sinal analógico em um valor digital.', TRUE),
(@questao_instalada_id, 'Aumentar a frequência do processador.', FALSE),
(@questao_instalada_id, 'Criptografar todos os dados do dispositivo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que é importante compartilhar o GND entre módulos ligados por sinais elétricos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para estabelecer uma referência elétrica comum aos sinais.', TRUE),
(@questao_instalada_id, 'Para dobrar automaticamente a tensão disponível.', FALSE),
(@questao_instalada_id, 'Para eliminar a necessidade de qualquer alimentação.', FALSE),
(@questao_instalada_id, 'Para aumentar a capacidade de memória flash.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a finalidade do PWM no controle de brilho de um LED?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Modificar fisicamente a resistência do LED.', FALSE),
(@questao_instalada_id, 'Transformar o pino digital em bateria.', FALSE),
(@questao_instalada_id, 'Impedir qualquer oscilação no sinal.', FALSE),
(@questao_instalada_id, 'Variar a razão entre tempo ligado e desligado do sinal.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a principal característica da comunicação I2C?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exigir um cabo Ethernet por sensor.', FALSE),
(@questao_instalada_id, 'Transmitir apenas por sinais infravermelhos.', FALSE),
(@questao_instalada_id, 'Usar linhas compartilhadas de dados e clock para comunicação entre dispositivos.', TRUE),
(@questao_instalada_id, 'Operar sem endereçamento de dispositivos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma conexão UART, como normalmente se ligam TX e RX entre dois dispositivos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'TX ao TX e RX ao RX obrigatoriamente.', FALSE),
(@questao_instalada_id, 'TX de um ao RX do outro, com referência elétrica compatível.', TRUE),
(@questao_instalada_id, 'Apenas os pinos de alimentação são necessários.', FALSE),
(@questao_instalada_id, 'Cada pino deve ser ligado diretamente à rede elétrica.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é uma vantagem típica do MQTT em aplicações IoT?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Troca leve de mensagens no modelo publicação/assinatura.', TRUE),
(@questao_instalada_id, 'Exigir uma conexão HDMI dedicada.', FALSE),
(@questao_instalada_id, 'Dispensar completamente qualquer infraestrutura de rede.', FALSE),
(@questao_instalada_id, 'Garantir por si só a identidade de todos os dispositivos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é o papel do broker em uma arquitetura MQTT?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter corrente alternada em contínua.', FALSE),
(@questao_instalada_id, 'Medir diretamente a temperatura de cada sensor.', FALSE),
(@questao_instalada_id, 'Executar apenas páginas HTML no navegador.', FALSE),
(@questao_instalada_id, 'Receber publicações e encaminhá-las aos assinantes dos tópicos.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que acontece quando um cliente MQTT assina um tópico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ele altera fisicamente a configuração do sensor.', FALSE),
(@questao_instalada_id, 'Ele impede outros clientes de publicar no tópico.', FALSE),
(@questao_instalada_id, 'Ele passa a receber mensagens publicadas nesse tópico enquanto a assinatura estiver ativa e a entrega ocorrer.', TRUE),
(@questao_instalada_id, 'Ele transforma o broker em um roteador Wi-Fi.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que utilizar debounce na leitura de um botão mecânico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para aumentar a tensão da fonte de alimentação.', FALSE),
(@questao_instalada_id, 'Para evitar múltiplos acionamentos causados pela trepidação dos contatos.', TRUE),
(@questao_instalada_id, 'Para converter o botão em sensor analógico de temperatura.', FALSE),
(@questao_instalada_id, 'Para acelerar o clock do microcontrolador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a vantagem de usar interrupções para detectar certos eventos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir reação a eventos sem depender apenas de consultas contínuas no laço principal.', TRUE),
(@questao_instalada_id, 'Eliminar todas as limitações de memória do dispositivo.', FALSE),
(@questao_instalada_id, 'Dispensar a configuração de pinos.', FALSE),
(@questao_instalada_id, 'Garantir que qualquer rotina de interrupção possa ser ilimitada.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que um relé pode ser útil em um sistema de automação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazena leituras de temperatura por anos.', FALSE),
(@questao_instalada_id, 'Substitui a necessidade de dimensionar a carga elétrica.', FALSE),
(@questao_instalada_id, 'Converte automaticamente qualquer sensor em atuador.', FALSE),
(@questao_instalada_id, 'Permite comandar uma carga por meio de um circuito de controle eletricamente separado, conforme o módulo.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a função de um resistor pull-up em uma entrada digital?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fazer o microcontrolador operar em frequência máxima.', FALSE),
(@questao_instalada_id, 'Criar uma conexão Bluetooth com o botão.', FALSE),
(@questao_instalada_id, 'Manter um nível lógico definido quando não há acionamento que leve o pino ao nível baixo.', TRUE),
(@questao_instalada_id, 'Forçar o pino a medir temperatura.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que se deve conferir a tensão lógica de um sensor antes de conectá-lo a um microcontrolador?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para aumentar a resolução da tela do computador.', FALSE),
(@questao_instalada_id, 'Para evitar níveis elétricos incompatíveis que possam causar falhas ou danos.', TRUE),
(@questao_instalada_id, 'Para reduzir a quantidade de código-fonte.', FALSE),
(@questao_instalada_id, 'Para dispensar a leitura do datasheet.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a finalidade de um watchdog timer?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Detectar ausência de atividade esperada e possibilitar recuperação, como reinicialização.', TRUE),
(@questao_instalada_id, 'Medir a umidade do solo.', FALSE),
(@questao_instalada_id, 'Converter uma porta serial em saída analógica.', FALSE),
(@questao_instalada_id, 'Ampliar a cobertura de um roteador sem antena.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Em uma aplicação com sensores, o que significa taxa de amostragem?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quantidade de bytes da senha do Wi-Fi.', FALSE),
(@questao_instalada_id, 'Número de atuadores instalados na rede.', FALSE),
(@questao_instalada_id, 'Tensão máxima suportada pela bateria.', FALSE),
(@questao_instalada_id, 'Quantidade de medições realizadas por unidade de tempo.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual prática ajuda a reduzir o consumo energético de um nó IoT alimentado por bateria?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter todos os LEDs ligados continuamente.', FALSE),
(@questao_instalada_id, 'Transmitir dados sem intervalos, independentemente da necessidade.', FALSE),
(@questao_instalada_id, 'Usar modos de baixo consumo entre medições, quando viável.', TRUE),
(@questao_instalada_id, 'Aumentar a frequência do processador ao máximo sempre.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a diferença entre um endereço IP e um endereço MAC?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O IP mede tensão e o MAC mede corrente.', FALSE),
(@questao_instalada_id, 'O IP identifica uma interface logicamente na rede; o MAC identifica a interface no enlace local.', TRUE),
(@questao_instalada_id, 'O IP só existe em sensores analógicos.', FALSE),
(@questao_instalada_id, 'O MAC é sempre o nome do usuário no aplicativo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Qual é a finalidade de enviar medições com carimbo de data e hora?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir identificar quando cada leitura foi obtida.', TRUE),
(@questao_instalada_id, 'Aumentar automaticamente a precisão física do sensor.', FALSE),
(@questao_instalada_id, 'Dispensar toda validação dos dados.', FALSE),
(@questao_instalada_id, 'Evitar a necessidade de energia elétrica.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'Por que validar leituras recebidas de sensores antes de acionar equipamentos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para impedir a manutenção preventiva.', FALSE),
(@questao_instalada_id, 'Para eliminar completamente a latência da rede.', FALSE),
(@questao_instalada_id, 'Para converter dados digitais em tensão de rede.', FALSE),
(@questao_instalada_id, 'Para reduzir decisões incorretas causadas por valores inválidos ou fora da faixa esperada.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_iot_id, 'O que representa o protocolo HTTP em um sistema IoT?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um tipo de sensor de temperatura.', FALSE),
(@questao_instalada_id, 'Um circuito que limita corrente em LEDs.', FALSE),
(@questao_instalada_id, 'Um protocolo de aplicação que pode transportar requisições e respostas entre dispositivos e serviços.', TRUE),
(@questao_instalada_id, 'Uma linguagem usada para soldar componentes.', FALSE);

-- Origem: seeds/modulo_2/questoes_analise_projeto_sistemas_dificil.sql

SET @quiz_aps_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Análise e Projeto de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Um requisito diz: ''Apenas professores podem publicar questões''. Qual teste verifica diretamente essa regra?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Testar a cor do botão de publicação', FALSE),
(@questao_instalada_id, 'Tentar publicar como aluno e como professor e comparar as permissões', TRUE),
(@questao_instalada_id, 'Verificar somente o tamanho do banco de dados', FALSE),
(@questao_instalada_id, 'Medir apenas o tempo de carregamento da página inicial', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em um sistema de pedidos, uma solicitação é cancelável somente antes do faturamento. Como modelar a regra?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir estados do pedido e permitir a transição de cancelamento apenas nos estados anteriores ao faturamento', TRUE),
(@questao_instalada_id, 'Usar apenas uma mensagem visual sem validação de regra', FALSE),
(@questao_instalada_id, 'Apagar a informação de faturamento ao cancelar', FALSE),
(@questao_instalada_id, 'Permitir cancelamento em qualquer estado sem registro', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma associação UML entre Pedido e ItemPedido tem multiplicidade 1 no lado Pedido e 1..* no lado ItemPedido. O que ela indica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todo pedido pode existir apenas sem itens', FALSE),
(@questao_instalada_id, 'Cada pedido pertence a vários itens sem vínculo', FALSE),
(@questao_instalada_id, 'Cada item pertence a um pedido, e cada pedido possui um ou mais itens', TRUE),
(@questao_instalada_id, 'Cada item pertence obrigatoriamente a vários pedidos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual medida ajuda a evitar que um requisito de segurança seja esquecido durante a implementação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Removê-lo da especificação para reduzir o escopo', FALSE),
(@questao_instalada_id, 'Considerá-lo atendido sem evidência', FALSE),
(@questao_instalada_id, 'Vinculá-lo a casos de teste e responsáveis por meio da rastreabilidade', TRUE),
(@questao_instalada_id, 'Registrá-lo somente em conversa informal', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que deve ser feito quando um requisito aprovado muda durante o projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Modificar o código sem informar a equipe', FALSE),
(@questao_instalada_id, 'Alterar somente o título do documento', FALSE),
(@questao_instalada_id, 'Avaliar impacto, registrar decisão e atualizar artefatos e testes relacionados', TRUE),
(@questao_instalada_id, 'Ignorar testes existentes', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a diferença entre uma regra de negócio e uma decisão de interface?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Nenhuma pode ser documentada antes da codificação', FALSE),
(@questao_instalada_id, 'Ambas são sempre escolhas de cores', FALSE),
(@questao_instalada_id, 'A regra só existe no banco e a interface só existe no servidor', FALSE),
(@questao_instalada_id, 'A regra define uma política do domínio; a interface define como a pessoa interage com a solução', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Um fluxo alternativo de login prevê senha inválida. Qual resultado é adequado ao cenário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Autenticar o usuário mesmo com senha incorreta', FALSE),
(@questao_instalada_id, 'Exibir a senha armazenada na mensagem de erro', FALSE),
(@questao_instalada_id, 'Remover o cadastro automaticamente após uma falha', FALSE),
(@questao_instalada_id, 'Manter a sessão não autenticada e informar falha sem expor a senha cadastrada', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Por que um diagrama de sequência pode revelar falhas de projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque evidencia ordem de chamadas, dependências e respostas entre participantes', TRUE),
(@questao_instalada_id, 'Porque garante desempenho sem medições', FALSE),
(@questao_instalada_id, 'Porque elimina a necessidade de testar integrações', FALSE),
(@questao_instalada_id, 'Porque representa apenas o layout das telas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a consequência de um requisito sem origem identificável em um projeto complexo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ele passa automaticamente a ser não funcional', FALSE),
(@questao_instalada_id, 'Ele não pode ser escrito em linguagem natural', FALSE),
(@questao_instalada_id, 'Ele se torna um requisito de hardware', FALSE),
(@questao_instalada_id, 'Fica mais difícil justificar sua necessidade e avaliar alterações', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Ao modelar um sistema com perfis de acesso, qual abordagem é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Deixar permissões implícitas no nome das telas', FALSE),
(@questao_instalada_id, 'Validar acesso somente por ocultação de botões', FALSE),
(@questao_instalada_id, 'Definir permissões por papel e especificar operações autorizadas para cada perfil', TRUE),
(@questao_instalada_id, 'Conceder a todos os perfis as mesmas permissões', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Um sistema precisa registrar o histórico de alterações de dados críticos. Que tipo de requisito está em destaque?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Auditabilidade e rastreabilidade das operações', TRUE),
(@questao_instalada_id, 'Somente aparência visual', FALSE),
(@questao_instalada_id, 'Apenas velocidade de digitação', FALSE),
(@questao_instalada_id, 'Exclusivamente compatibilidade de navegador', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma especificação diz ''O sistema deve suportar muitos usuários''. Qual refinamento é mais verificável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Funcionar rapidamente sem critérios de medição', FALSE),
(@questao_instalada_id, 'Suportar uma quantidade excelente de usuários', FALSE),
(@questao_instalada_id, 'Suportar 500 usuários simultâneos com 95% das operações concluídas em até 3 segundos no ambiente de teste definido', TRUE),
(@questao_instalada_id, 'Ter desempenho satisfatório em qualquer situação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual problema surge ao usar «include» para representar uma etapa opcional?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O diagrama deixa de admitir atores externos', FALSE),
(@questao_instalada_id, 'A relação passa a representar herança de classes', FALSE),
(@questao_instalada_id, 'A relação comunica incorretamente que o comportamento incluído é sempre executado', TRUE),
(@questao_instalada_id, 'O sistema é obrigado a usar orientação a objetos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma equipe possui requisitos R1, R2 e R3. R2 depende de R1 e R3 depende de R2. Qual ordem respeita as dependências?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'R3, R2, R1', FALSE),
(@questao_instalada_id, 'R1, R2, R3', TRUE),
(@questao_instalada_id, 'R2, R3, R1', FALSE),
(@questao_instalada_id, 'R3, R1, R2', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Durante uma entrevista, duas áreas descrevem o mesmo termo com significados diferentes. Qual medida é mais eficaz?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evitar documentar o termo', FALSE),
(@questao_instalada_id, 'Construir um glossário acordado e validar exemplos de uso do termo', TRUE),
(@questao_instalada_id, 'Escolher a definição da primeira pessoa entrevistada', FALSE),
(@questao_instalada_id, 'Criar duas funcionalidades sem verificar o conflito', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma funcionalidade foi implementada, mas falha em um critério de aceitação aprovado. Qual conclusão é apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A falha prova que todos os outros requisitos são inválidos', FALSE),
(@questao_instalada_id, 'A funcionalidade ainda não atende integralmente ao requisito validado', TRUE),
(@questao_instalada_id, 'A funcionalidade está concluída porque o código compila', FALSE),
(@questao_instalada_id, 'O critério deve ser ignorado sem negociação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em um sistema de agendamentos, duas pessoas tentam reservar o mesmo horário. O que a análise deve especificar?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A exclusão automática de todos os agendamentos', FALSE),
(@questao_instalada_id, 'Uma mensagem genérica sem tratar a concorrência', FALSE),
(@questao_instalada_id, 'Uma regra de negócio para impedir ou resolver reservas conflitantes', TRUE),
(@questao_instalada_id, 'Somente a cor do calendário', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é o risco de derivar casos de teste apenas do fluxo principal de um caso de uso?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Deixar de verificar exceções, erros e fluxos alternativos relevantes', TRUE),
(@questao_instalada_id, 'Eliminar todas as ambiguidades de requisitos', FALSE),
(@questao_instalada_id, 'Aumentar obrigatoriamente a cobertura de erros', FALSE),
(@questao_instalada_id, 'Garantir que as regras de negócio estejam completas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Um requisito de privacidade determina excluir dados após um prazo, salvo obrigação legal de retenção. O que precisa ser esclarecido na análise?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente o nome do servidor', FALSE),
(@questao_instalada_id, 'Exclusivamente a linguagem da interface', FALSE),
(@questao_instalada_id, 'Prazos, categorias de dados, exceções legais e comportamento de exclusão', TRUE),
(@questao_instalada_id, 'Apenas a cor do botão de exclusão', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma equipe propõe automatizar um processo sem conhecer suas exceções. Qual é o risco principal?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reduzir necessariamente a quantidade de requisitos', FALSE),
(@questao_instalada_id, 'Impedir a existência de qualquer integração', FALSE),
(@questao_instalada_id, 'Reproduzir ou ampliar falhas do processo por regras incompletas', TRUE),
(@questao_instalada_id, 'Eliminar automaticamente todos os erros humanos', FALSE);

-- Origem: seeds/modulo_2/questoes_analise_projeto_sistemas_facil.sql

SET @quiz_aps_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Análise e Projeto de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é o objetivo principal da análise de sistemas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Instalar equipamentos sem planejamento', FALSE),
(@questao_instalada_id, 'Escolher apenas as cores das telas', FALSE),
(@questao_instalada_id, 'Compreender necessidades e definir requisitos da solução', TRUE),
(@questao_instalada_id, 'Substituir testes por reuniões', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que é um requisito funcional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma característica exclusiva do servidor físico', FALSE),
(@questao_instalada_id, 'Uma estimativa de custo sem relação com funcionalidades', FALSE),
(@questao_instalada_id, 'Uma capacidade ou comportamento que o sistema deve oferecer', TRUE),
(@questao_instalada_id, 'Uma regra sobre a cor da parede da empresa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual exemplo representa um requisito não funcional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O usuário deve poder cadastrar clientes', FALSE),
(@questao_instalada_id, 'O aluno deve consultar suas notas', FALSE),
(@questao_instalada_id, 'O administrador deve excluir um pedido', FALSE),
(@questao_instalada_id, 'O sistema deve responder às consultas em até dois segundos', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Quem é uma parte interessada (stakeholder) em um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente quem escreve o código-fonte', FALSE),
(@questao_instalada_id, 'Pessoa ou organização afetada pelo sistema ou capaz de influenciá-lo', TRUE),
(@questao_instalada_id, 'Exclusivamente o gerente de infraestrutura', FALSE),
(@questao_instalada_id, 'Apenas o fornecedor de computadores', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Para que serve uma entrevista no levantamento de requisitos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compilar o código do sistema', FALSE),
(@questao_instalada_id, 'Executar testes automatizados no banco', FALSE),
(@questao_instalada_id, 'Coletar informações diretamente com pessoas envolvidas no processo', TRUE),
(@questao_instalada_id, 'Publicar a aplicação em produção', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que representa um caso de uso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um arquivo de configuração do navegador', FALSE),
(@questao_instalada_id, 'Uma cópia integral do código-fonte', FALSE),
(@questao_instalada_id, 'Uma lista de marcas de computadores', FALSE),
(@questao_instalada_id, 'Uma interação entre um ator e o sistema para alcançar um objetivo', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Na UML, o que representa um ator em um diagrama de casos de uso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma tabela do banco de dados', FALSE),
(@questao_instalada_id, 'Uma classe abstrata do código', FALSE),
(@questao_instalada_id, 'Um papel externo que interage com o sistema', TRUE),
(@questao_instalada_id, 'Obrigatoriamente um funcionário humano', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual diagrama UML é usado para representar classes e suas relações estruturais?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Diagrama de implantação', FALSE),
(@questao_instalada_id, 'Diagrama de sequência', FALSE),
(@questao_instalada_id, 'Diagrama de classes', TRUE),
(@questao_instalada_id, 'Diagrama de atividades', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a finalidade de um protótipo de interface?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar automaticamente o banco de dados', FALSE),
(@questao_instalada_id, 'Garantir ausência de qualquer defeito', FALSE),
(@questao_instalada_id, 'Substituir toda a documentação de requisitos', FALSE),
(@questao_instalada_id, 'Permitir visualizar e discutir uma proposta de interação antes da implementação completa', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que é uma regra de negócio?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma restrição ou política que orienta operações do domínio', TRUE),
(@questao_instalada_id, 'Um atalho de teclado do desenvolvedor', FALSE),
(@questao_instalada_id, 'Uma preferência pessoal sobre o editor de código', FALSE),
(@questao_instalada_id, 'Um componente obrigatório do hardware', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que significa validar requisitos com o cliente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar apenas o instalador do sistema', FALSE),
(@questao_instalada_id, 'Escolher a linguagem sem consultar ninguém', FALSE),
(@questao_instalada_id, 'Confirmar que os requisitos refletem suas necessidades e expectativas', TRUE),
(@questao_instalada_id, 'Apagar requisitos antigos sem análise', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual artefato descreve passos de uma atividade e suas decisões?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Diagrama de implantação', FALSE),
(@questao_instalada_id, 'Diagrama de componentes', FALSE),
(@questao_instalada_id, 'Diagrama de atividades', TRUE),
(@questao_instalada_id, 'Diagrama de pacotes', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que é escopo de um projeto de software?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Velocidade da conexão à internet', FALSE),
(@questao_instalada_id, 'Quantidade de linhas de código já escritas', FALSE),
(@questao_instalada_id, 'Lista exclusiva de senhas de acesso', FALSE),
(@questao_instalada_id, 'Delimitação do que será e do que não será entregue', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual característica torna um requisito mais verificável?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrever somente preferências pessoais', FALSE),
(@questao_instalada_id, 'Utilizar expressões vagas como bem rápido', FALSE),
(@questao_instalada_id, 'Definir uma condição observável e mensurável', TRUE),
(@questao_instalada_id, 'Evitar qualquer critério de aceitação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que é um fluxo alternativo em um caso de uso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma cópia obrigatória do banco de dados', FALSE),
(@questao_instalada_id, 'Uma mudança de linguagem de programação', FALSE),
(@questao_instalada_id, 'Um arquivo de log do servidor', FALSE),
(@questao_instalada_id, 'Um caminho diferente do fluxo principal sob determinada condição', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a função de um diagrama de sequência?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Listar somente os custos de licenciamento', FALSE),
(@questao_instalada_id, 'Representar apenas a disposição física de servidores', FALSE),
(@questao_instalada_id, 'Mostrar a troca de mensagens entre participantes ao longo do tempo', TRUE),
(@questao_instalada_id, 'Definir cores e fontes da interface', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que é um requisito de segurança?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma decisão sobre o logotipo da empresa', FALSE),
(@questao_instalada_id, 'Um prazo de reunião da equipe', FALSE),
(@questao_instalada_id, 'Uma condição que protege informações e operações do sistema', TRUE),
(@questao_instalada_id, 'Uma funcionalidade exclusiva de emissão de relatórios', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que caracteriza um processo de negócio?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente a execução de consultas SQL', FALSE),
(@questao_instalada_id, 'Exclusivamente a montagem de computadores', FALSE),
(@questao_instalada_id, 'Uma lista de bibliotecas de programação', FALSE),
(@questao_instalada_id, 'Conjunto de atividades relacionadas que produz um resultado para a organização', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Para que serve a documentação de requisitos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir todos os testes de aceitação', FALSE),
(@questao_instalada_id, 'Dispensar comunicação entre participantes', FALSE),
(@questao_instalada_id, 'Garantir que nenhuma mudança ocorrerá', FALSE),
(@questao_instalada_id, 'Registrar o comportamento esperado e apoiar entendimento, implementação e testes', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que significa priorizar requisitos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Organizar arquivos somente por tamanho', FALSE),
(@questao_instalada_id, 'Eliminar todos os requisitos não funcionais', FALSE),
(@questao_instalada_id, 'Ordenar desenvolvedores por idade', FALSE),
(@questao_instalada_id, 'Definir sua ordem de importância ou implementação segundo critérios do projeto', TRUE);

-- Origem: seeds/modulo_2/questoes_analise_projeto_sistemas_medio.sql

SET @quiz_aps_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Análise e Projeto de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em um sistema de biblioteca, ''emprestar livro'' é classificado como quê?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Requisito de disponibilidade', FALSE),
(@questao_instalada_id, 'Restrição de hardware', FALSE),
(@questao_instalada_id, 'Requisito funcional', TRUE),
(@questao_instalada_id, 'Métrica de desempenho', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual formulação é mais adequada para um requisito de desempenho?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O sistema deve ser muito veloz', FALSE),
(@questao_instalada_id, 'O sistema precisa ser moderno', FALSE),
(@questao_instalada_id, '95% das consultas devem responder em até 2 segundos sob a carga definida', TRUE),
(@questao_instalada_id, 'As consultas devem parecer rápidas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em UML, quando usar a relação «include» entre casos de uso?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quando dois atores têm nomes parecidos', FALSE),
(@questao_instalada_id, 'Quando um caso de uso incorpora obrigatoriamente o comportamento de outro', TRUE),
(@questao_instalada_id, 'Quando um caso de uso pode ocorrer apenas excepcionalmente', FALSE),
(@questao_instalada_id, 'Quando duas classes compartilham o mesmo atributo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em UML, o que indica «extend» entre casos de uso?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comportamento adicional inserido sob condições específicas em um ponto de extensão', TRUE),
(@questao_instalada_id, 'Comunicação física entre dois servidores', FALSE),
(@questao_instalada_id, 'Execução obrigatória e incondicional de outro caso de uso', FALSE),
(@questao_instalada_id, 'Herança entre tabelas de banco de dados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a finalidade de uma matriz de rastreabilidade?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter diagramas em hardware', FALSE),
(@questao_instalada_id, 'Substituir o controle de versões do código', FALSE),
(@questao_instalada_id, 'Gerar interfaces sem validação', FALSE),
(@questao_instalada_id, 'Relacionar requisitos às suas origens e aos artefatos que os atendem', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual técnica ajuda a descobrir exceções em um processo de atendimento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Considerar apenas o caminho de sucesso', FALSE),
(@questao_instalada_id, 'Eliminar perguntas sobre regras de negócio', FALSE),
(@questao_instalada_id, 'Entrevistar somente a equipe de infraestrutura', FALSE),
(@questao_instalada_id, 'Analisar cenários alternativos e situações de erro com os envolvidos', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em um diagrama de classes, o que representa a multiplicidade 1..*?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma ou mais instâncias relacionadas', TRUE),
(@questao_instalada_id, 'No máximo uma instância', FALSE),
(@questao_instalada_id, 'Exatamente zero instâncias', FALSE),
(@questao_instalada_id, 'Qualquer quantidade, inclusive zero', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual diferença há entre verificação e validação de requisitos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'São termos obrigatoriamente idênticos em todos os contextos', FALSE),
(@questao_instalada_id, 'Verificação ocorre apenas após implantação; validação apenas na codificação', FALSE),
(@questao_instalada_id, 'Verificação avalia qualidade e consistência da especificação; validação avalia aderência às necessidades', TRUE),
(@questao_instalada_id, 'Verificação mede somente custo; validação mede somente prazo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é o benefício de definir critérios de aceitação para uma história de usuário?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir a necessidade de compreender o usuário', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de testar comportamentos', FALSE),
(@questao_instalada_id, 'Impedir toda alteração futura no produto', FALSE),
(@questao_instalada_id, 'Estabelecer condições objetivas para considerar a funcionalidade atendida', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Uma restrição que obriga o uso de um SGBD específico é classificada como quê?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fluxo alternativo do usuário', FALSE),
(@questao_instalada_id, 'Restrição de projeto ou tecnologia', TRUE),
(@questao_instalada_id, 'Ator principal do sistema', FALSE),
(@questao_instalada_id, 'Caso de uso independente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a finalidade do diagrama de estados da UML?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Calcular automaticamente custos do projeto', FALSE),
(@questao_instalada_id, 'Representar a disposição dos botões na interface', FALSE),
(@questao_instalada_id, 'Modelar estados de um objeto e transições causadas por eventos', TRUE),
(@questao_instalada_id, 'Descrever somente a estrutura física de rede', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a melhor ação ao encontrar dois requisitos contraditórios?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Implementar os dois sem análise', FALSE),
(@questao_instalada_id, 'Registrar o conflito e negociá-lo com as partes interessadas antes de consolidar a especificação', TRUE),
(@questao_instalada_id, 'Excluir ambos sem comunicar ninguém', FALSE),
(@questao_instalada_id, 'Escolher aleatoriamente um deles', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em uma história de usuário, para que serve o trecho ''para que...'' ?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir obrigatoriamente a linguagem de programação', FALSE),
(@questao_instalada_id, 'Informar apenas o endereço do servidor', FALSE),
(@questao_instalada_id, 'Explicitar o benefício ou objetivo de negócio desejado', TRUE),
(@questao_instalada_id, 'Listar o número de linhas de código', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual é a principal utilidade de um diagrama de contexto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exibir a estrutura de diretórios do projeto', FALSE),
(@questao_instalada_id, 'Substituir o levantamento de requisitos', FALSE),
(@questao_instalada_id, 'Detalhar cada método privado de uma classe', FALSE),
(@questao_instalada_id, 'Delimitar o sistema e mostrar suas interações com entidades externas', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'O que representa uma pré-condição em um caso de uso?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um erro de compilação do código', FALSE),
(@questao_instalada_id, 'Um requisito que nunca pode ser testado', FALSE),
(@questao_instalada_id, 'Uma resposta exibida somente após concluir o cenário', FALSE),
(@questao_instalada_id, 'Uma situação que deve ser verdadeira antes de iniciar o cenário', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Como a análise de impacto auxilia no controle de mudanças?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dispensa aprovação de mudanças relevantes', FALSE),
(@questao_instalada_id, 'Identifica requisitos, componentes e testes potencialmente afetados pela alteração', TRUE),
(@questao_instalada_id, 'Garante que toda mudança seja gratuita', FALSE),
(@questao_instalada_id, 'Impede o surgimento de novas necessidades', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Em UML, qual relação expressa que uma classe especializada herda características de outra?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Agregação simples', FALSE),
(@questao_instalada_id, 'Generalização', TRUE),
(@questao_instalada_id, 'Associação unidirecional obrigatória', FALSE),
(@questao_instalada_id, 'Dependência de implantação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual evidência é mais adequada para validar um protótipo de cadastro?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apenas a opinião do programador responsável', FALSE),
(@questao_instalada_id, 'A velocidade do computador usado na apresentação', FALSE),
(@questao_instalada_id, 'Observação de usuários representativos executando tarefas e relatando dificuldades', TRUE),
(@questao_instalada_id, 'Somente a quantidade de arquivos HTML', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual alternativa descreve corretamente um requisito de disponibilidade?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O usuário deve alterar sua senha', FALSE),
(@questao_instalada_id, 'O serviço deve permanecer operacional por pelo menos 99,9% do período mensal definido', TRUE),
(@questao_instalada_id, 'O sistema deve cadastrar novos usuários', FALSE),
(@questao_instalada_id, 'O gestor deve exportar um relatório', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_aps_id, 'Qual prática reduz ambiguidades no levantamento de requisitos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evitar revisar termos com o cliente', FALSE),
(@questao_instalada_id, 'Usar exemplos concretos, glossário e critérios de aceitação', TRUE),
(@questao_instalada_id, 'Misturar regras de negócio com opiniões pessoais', FALSE),
(@questao_instalada_id, 'Adotar palavras vagas sem definições', FALSE);

-- Origem: seeds/modulo_2/questoes_banco_dados_2_dificil.sql

SET @quiz_bd2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma consulta utiliza WHERE, GROUP BY e HAVING. Qual é a ordem lógica dessas etapas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GROUP BY, WHERE e HAVING.', FALSE),
(@questao_instalada_id, 'WHERE, GROUP BY e HAVING.', TRUE),
(@questao_instalada_id, 'HAVING, WHERE e GROUP BY.', FALSE),
(@questao_instalada_id, 'WHERE, HAVING e GROUP BY.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma transação atualiza duas tabelas e falha antes do COMMIT. Qual ação preserva a atomicidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar COMMIT mesmo após a falha.', FALSE),
(@questao_instalada_id, 'Excluir manualmente as tabelas envolvidas.', FALSE),
(@questao_instalada_id, 'Executar ROLLBACK para desfazer as alterações não confirmadas.', TRUE),
(@questao_instalada_id, 'Executar GRANT para restaurar os dados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é o principal risco de criar índices em excesso em uma tabela com muitas operações INSERT e UPDATE?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar o custo de escrita e manutenção dos índices.', TRUE),
(@questao_instalada_id, 'Impedir automaticamente todas as consultas SELECT.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de espaço em disco.', FALSE),
(@questao_instalada_id, 'Desativar as restrições de chave estrangeira.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Em uma consulta com LEFT JOIN, o que acontece quando não existe correspondência na tabela da direita?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A linha da tabela esquerda é descartada.', FALSE),
(@questao_instalada_id, 'A consulta retorna um erro de sintaxe.', FALSE),
(@questao_instalada_id, 'A linha da direita é criada automaticamente.', FALSE),
(@questao_instalada_id, 'A linha da esquerda é mantida, com NULL nas colunas da direita.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma procedure precisa receber um identificador e devolver um total calculado. Quais modos de parâmetros são adequados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'OUT para receber o identificador e IN para devolver o total.', FALSE),
(@questao_instalada_id, 'IN para receber o identificador e OUT para devolver o total.', TRUE),
(@questao_instalada_id, 'Somente parâmetros IN em todos os casos.', FALSE),
(@questao_instalada_id, 'Somente parâmetros OUT em todos os casos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma trigger BEFORE INSERT precisa impedir o cadastro de um valor inválido. Qual abordagem é adequada no MySQL?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar COMMIT dentro da trigger.', FALSE),
(@questao_instalada_id, 'Excluir automaticamente todos os registros da tabela.', FALSE),
(@questao_instalada_id, 'Validar NEW e utilizar SIGNAL SQLSTATE para rejeitar valores inválidos.', TRUE),
(@questao_instalada_id, 'Executar DROP TABLE antes da inserção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Em uma transação, qual é a finalidade de executar ROLLBACK TO SAVEPOINT?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desfazer alterações realizadas após o savepoint, mantendo a transação ativa.', TRUE),
(@questao_instalada_id, 'Confirmar todas as alterações permanentemente.', FALSE),
(@questao_instalada_id, 'Excluir o banco de dados.', FALSE),
(@questao_instalada_id, 'Encerrar obrigatoriamente a conexão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual problema pode ocorrer quando duas transações bloqueiam recursos em ordem inversa e aguardam uma à outra?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma atualização automática de índices.', FALSE),
(@questao_instalada_id, 'Uma consulta sem cláusula WHERE.', FALSE),
(@questao_instalada_id, 'Uma violação obrigatória de chave primária.', FALSE),
(@questao_instalada_id, 'Um deadlock entre transações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma consulta utiliza COUNT(*) e COUNT(coluna). Quando os resultados podem ser diferentes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quando a tabela possui uma chave primária.', FALSE),
(@questao_instalada_id, 'Quando existem valores NULL na coluna analisada.', TRUE),
(@questao_instalada_id, 'Quando a consulta utiliza ORDER BY.', FALSE),
(@questao_instalada_id, 'Quando todos os registros possuem valores não nulos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Em uma subconsulta correlacionada, por que o resultado pode depender da linha analisada na consulta externa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque a subconsulta não pode utilizar WHERE.', FALSE),
(@questao_instalada_id, 'Porque toda subconsulta correlacionada cria uma tabela física.', FALSE),
(@questao_instalada_id, 'Porque ela referencia valores da linha corrente da consulta externa.', TRUE),
(@questao_instalada_id, 'Porque ela utiliza obrigatoriamente UNION ALL.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual propriedade ACID garante que uma transação confirmada permaneça registrada mesmo após uma falha?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Durabilidade.', TRUE),
(@questao_instalada_id, 'Atomicidade.', FALSE),
(@questao_instalada_id, 'Isolamento.', FALSE),
(@questao_instalada_id, 'Consistência.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma consulta usa INNER JOIN entre três tabelas e apresenta linhas duplicadas. Qual pode ser a causa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O uso de INNER JOIN impede qualquer duplicidade.', FALSE),
(@questao_instalada_id, 'O banco sempre duplica linhas quando há três tabelas.', FALSE),
(@questao_instalada_id, 'A presença de ORDER BY cria registros adicionais.', FALSE),
(@questao_instalada_id, 'Relacionamentos um-para-muitos podem multiplicar as combinações retornadas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é o efeito de uma condição sobre a tabela da direita no WHERE após um LEFT JOIN?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A condição sempre mantém todas as linhas da esquerda.', FALSE),
(@questao_instalada_id, 'Uma condição que rejeita NULL pode eliminar linhas sem correspondência, produzindo efeito semelhante a INNER JOIN.', TRUE),
(@questao_instalada_id, 'O LEFT JOIN é automaticamente convertido em CROSS JOIN.', FALSE),
(@questao_instalada_id, 'A cláusula WHERE cria registros na tabela direita.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Em uma consulta com GROUP BY, qual é a diferença entre COUNT(*) e COUNT(DISTINCT coluna)?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COUNT(*) conta somente valores distintos.', FALSE),
(@questao_instalada_id, 'COUNT(DISTINCT coluna) inclui valores NULL como linhas distintas.', FALSE),
(@questao_instalada_id, 'COUNT(*) conta linhas do grupo; COUNT(DISTINCT coluna) conta valores distintos não nulos.', TRUE),
(@questao_instalada_id, 'As duas expressões sempre retornam o mesmo resultado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a vantagem de utilizar uma transação ao registrar uma tentativa e suas respostas em tabelas relacionadas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que as operações relacionadas sejam confirmadas ou desfeitas em conjunto.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de chaves estrangeiras.', FALSE),
(@questao_instalada_id, 'Permitir que qualquer usuário altere os dados.', FALSE),
(@questao_instalada_id, 'Impedir permanentemente todas as consultas simultâneas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar um índice composto em duas colunas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir qualquer operação UPDATE.', FALSE),
(@questao_instalada_id, 'Substituir obrigatoriamente todas as chaves primárias.', FALSE),
(@questao_instalada_id, 'Garantir que qualquer consulta utilize o índice.', FALSE),
(@questao_instalada_id, 'Apoiar consultas que filtram ou ordenam por combinações adequadas das colunas indexadas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Uma consulta com ORDER BY e LIMIT apresenta resultados diferentes entre execuções. Qual pode ser a causa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A existência de uma chave estrangeira.', FALSE),
(@questao_instalada_id, 'A ordenação não determina uma ordem única para linhas empatadas.', TRUE),
(@questao_instalada_id, 'O uso obrigatório de GROUP BY.', FALSE),
(@questao_instalada_id, 'A ausência de uma cláusula HAVING.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Em uma procedure MySQL, qual é a finalidade de um HANDLER para SQLEXCEPTION?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar automaticamente todas as tabelas necessárias.', FALSE),
(@questao_instalada_id, 'Desativar permanentemente as restrições do banco.', FALSE),
(@questao_instalada_id, 'Tratar erros SQL, permitindo ações como ROLLBACK e propagação do erro.', TRUE),
(@questao_instalada_id, 'Executar COMMIT antes de qualquer instrução.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é o risco de construir consultas SQL concatenando diretamente dados fornecidos pelo usuário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SQL Injection, permitindo manipular indevidamente a consulta.', TRUE),
(@questao_instalada_id, 'Criação automática de índices.', FALSE),
(@questao_instalada_id, 'Normalização obrigatória das tabelas.', FALSE),
(@questao_instalada_id, 'Conversão automática de consultas em procedures.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Ao analisar EXPLAIN, o que pode indicar uma consulta que examina muitas linhas sem utilizar um índice adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A utilização de uma chave primária composta.', FALSE),
(@questao_instalada_id, 'A existência de uma transação confirmada.', FALSE),
(@questao_instalada_id, 'O uso de uma cláusula ORDER BY.', FALSE),
(@questao_instalada_id, 'Uma varredura extensa da tabela, como acesso do tipo ALL, com muitas linhas examinadas.', TRUE);

-- Origem: seeds/modulo_2/questoes_banco_dados_2_facil.sql

SET @quiz_bd2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando SQL modifica registros já existentes em uma tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UPDATE', TRUE),
(@questao_instalada_id, 'INSERT', FALSE),
(@questao_instalada_id, 'SELECT', FALSE),
(@questao_instalada_id, 'CREATE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando SQL remove registros de uma tabela conforme uma condição?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DROP', FALSE),
(@questao_instalada_id, 'DELETE', TRUE),
(@questao_instalada_id, 'TRUNCATE', FALSE),
(@questao_instalada_id, 'ALTER', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual cláusula filtra grupos produzidos por GROUP BY?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'WHERE', FALSE),
(@questao_instalada_id, 'ORDER BY', FALSE),
(@questao_instalada_id, 'HAVING', TRUE),
(@questao_instalada_id, 'LIMIT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual função SQL retorna a quantidade de linhas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SUM()', FALSE),
(@questao_instalada_id, 'AVG()', FALSE),
(@questao_instalada_id, 'MAX()', FALSE),
(@questao_instalada_id, 'COUNT()', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando SQL cria uma visualização virtual baseada em uma consulta?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'CREATE VIEW', TRUE),
(@questao_instalada_id, 'CREATE TABLE', FALSE),
(@questao_instalada_id, 'CREATE INDEX', FALSE),
(@questao_instalada_id, 'CREATE DATABASE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual cláusula organiza o resultado de uma consulta?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GROUP BY', FALSE),
(@questao_instalada_id, 'ORDER BY', TRUE),
(@questao_instalada_id, 'HAVING', FALSE),
(@questao_instalada_id, 'WHERE', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual operador SQL verifica se um valor pertence a uma lista?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'BETWEEN', FALSE),
(@questao_instalada_id, 'LIKE', FALSE),
(@questao_instalada_id, 'IN', TRUE),
(@questao_instalada_id, 'IS NULL', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando SQL adiciona uma nova coluna a uma tabela existente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UPDATE TABLE', FALSE),
(@questao_instalada_id, 'CREATE TABLE', FALSE),
(@questao_instalada_id, 'INSERT INTO', FALSE),
(@questao_instalada_id, 'ALTER TABLE', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual instrução SQL inicia explicitamente uma transação no MySQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'START TRANSACTION', TRUE),
(@questao_instalada_id, 'COMMIT', FALSE),
(@questao_instalada_id, 'ROLLBACK', FALSE),
(@questao_instalada_id, 'SAVEPOINT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando confirma as alterações de uma transação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'ROLLBACK', FALSE),
(@questao_instalada_id, 'COMMIT', TRUE),
(@questao_instalada_id, 'SAVEPOINT', FALSE),
(@questao_instalada_id, 'LOCK TABLES', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando desfaz alterações ainda não confirmadas em uma transação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'COMMIT', FALSE),
(@questao_instalada_id, 'SAVEPOINT', FALSE),
(@questao_instalada_id, 'ROLLBACK', TRUE),
(@questao_instalada_id, 'GRANT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual recurso pode acelerar pesquisas em colunas consultadas com frequência?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'VIEW', FALSE),
(@questao_instalada_id, 'TRIGGER', FALSE),
(@questao_instalada_id, 'PROCEDURE', FALSE),
(@questao_instalada_id, 'INDEX', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual cláusula reúne registros com valores comuns para agregação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GROUP BY', TRUE),
(@questao_instalada_id, 'ORDER BY', FALSE),
(@questao_instalada_id, 'LIMIT', FALSE),
(@questao_instalada_id, 'DISTINCT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual operador verifica a ausência de valor em uma coluna SQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '= NULL', FALSE),
(@questao_instalada_id, 'IS NULL', TRUE),
(@questao_instalada_id, 'LIKE NULL', FALSE),
(@questao_instalada_id, 'IN NULL', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual tipo de JOIN retorna apenas combinações com correspondência nas duas tabelas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'LEFT JOIN', FALSE),
(@questao_instalada_id, 'RIGHT JOIN', FALSE),
(@questao_instalada_id, 'INNER JOIN', TRUE),
(@questao_instalada_id, 'CROSS JOIN', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual recurso do MySQL executa automaticamente ações em resposta a eventos de uma tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'VIEW', FALSE),
(@questao_instalada_id, 'INDEX', FALSE),
(@questao_instalada_id, 'FUNCTION', FALSE),
(@questao_instalada_id, 'TRIGGER', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual comando SQL pode conceder privilégios a um usuário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GRANT', TRUE),
(@questao_instalada_id, 'REVOKE', FALSE),
(@questao_instalada_id, 'DENY', FALSE),
(@questao_instalada_id, 'ROLLBACK', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual instrução permite consultar o plano de execução de uma consulta MySQL?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DESCRIBE DATABASE', FALSE),
(@questao_instalada_id, 'EXPLAIN', TRUE),
(@questao_instalada_id, 'SHOW GRANTS', FALSE),
(@questao_instalada_id, 'SHOW TABLES', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual função SQL calcula a média dos valores numéricos não nulos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SUM()', FALSE),
(@questao_instalada_id, 'COUNT()', FALSE),
(@questao_instalada_id, 'AVG()', TRUE),
(@questao_instalada_id, 'MIN()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual restrição impede valores repetidos em uma coluna ou conjunto de colunas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DEFAULT', FALSE),
(@questao_instalada_id, 'CHECK', FALSE),
(@questao_instalada_id, 'NOT NULL', FALSE),
(@questao_instalada_id, 'UNIQUE', TRUE);

-- Origem: seeds/modulo_2/questoes_banco_dados_2_medio.sql

SET @quiz_bd2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Bancos de Dados II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a diferença entre WHERE e HAVING em uma consulta com agrupamento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'WHERE filtra grupos e HAVING filtra linhas individuais.', FALSE),
(@questao_instalada_id, 'WHERE filtra linhas antes do agrupamento; HAVING filtra grupos após o agrupamento.', TRUE),
(@questao_instalada_id, 'WHERE e HAVING possuem exatamente a mesma função.', FALSE),
(@questao_instalada_id, 'HAVING só pode ser utilizado sem GROUP BY.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar uma subconsulta dentro de outra consulta SQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar o resultado de uma consulta como parte de outra consulta.', TRUE),
(@questao_instalada_id, 'Criar automaticamente uma tabela física.', FALSE),
(@questao_instalada_id, 'Excluir registros duplicados permanentemente.', FALSE),
(@questao_instalada_id, 'Substituir todas as operações JOIN.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'O que acontece quando uma transação executa ROLLBACK antes do COMMIT?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todas as alterações são confirmadas.', FALSE),
(@questao_instalada_id, 'A transação é pausada temporariamente.', FALSE),
(@questao_instalada_id, 'As alterações não confirmadas da transação são desfeitas.', TRUE),
(@questao_instalada_id, 'O banco de dados é excluído.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a principal diferença entre INNER JOIN e LEFT JOIN?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'INNER JOIN retorna todas as linhas da esquerda.', FALSE),
(@questao_instalada_id, 'LEFT JOIN retorna somente registros correspondentes.', FALSE),
(@questao_instalada_id, 'Ambos sempre retornam a mesma quantidade de registros.', FALSE),
(@questao_instalada_id, 'INNER JOIN retorna correspondências; LEFT JOIN preserva todas as linhas da tabela esquerda.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Por que índices podem melhorar o desempenho de consultas SQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Podem reduzir a quantidade de registros examinados em determinadas buscas.', TRUE),
(@questao_instalada_id, 'Eliminam a necessidade de memória RAM.', FALSE),
(@questao_instalada_id, 'Impedem a utilização de chaves estrangeiras.', FALSE),
(@questao_instalada_id, 'Garantem que toda consulta será instantânea.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de uma stored procedure no MySQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar exclusivamente imagens no banco.', FALSE),
(@questao_instalada_id, 'Encapsular instruções SQL reutilizáveis que podem ser executadas mediante chamada.', TRUE),
(@questao_instalada_id, 'Substituir obrigatoriamente todas as tabelas.', FALSE),
(@questao_instalada_id, 'Executar somente comandos SELECT.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a função de uma trigger BEFORE INSERT?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar após a exclusão de um registro.', FALSE),
(@questao_instalada_id, 'Confirmar automaticamente todas as transações.', FALSE),
(@questao_instalada_id, 'Executar ações antes da inserção de cada registro afetado.', TRUE),
(@questao_instalada_id, 'Criar índices automaticamente após uma consulta.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a diferença entre DELETE e TRUNCATE TABLE no MySQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DELETE sempre remove a estrutura da tabela.', FALSE),
(@questao_instalada_id, 'TRUNCATE permite utilizar WHERE para escolher linhas.', FALSE),
(@questao_instalada_id, 'DELETE e TRUNCATE possuem comportamento idêntico.', FALSE),
(@questao_instalada_id, 'DELETE pode remover linhas com WHERE; TRUNCATE esvazia a tabela sem WHERE e é tratado como DDL no MySQL.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar GROUP BY com funções de agregação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Agrupar registros por valores comuns para calcular resultados agregados.', TRUE),
(@questao_instalada_id, 'Excluir automaticamente todos os registros repetidos.', FALSE),
(@questao_instalada_id, 'Criar uma chave primária composta.', FALSE),
(@questao_instalada_id, 'Alterar os tipos de dados das colunas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'O que significa garantir atomicidade em uma transação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir que apenas parte das operações seja confirmada.', FALSE),
(@questao_instalada_id, 'Garantir que as operações da transação sejam efetivadas em conjunto ou desfeitas.', TRUE),
(@questao_instalada_id, 'Executar todas as consultas simultaneamente.', FALSE),
(@questao_instalada_id, 'Impedir qualquer leitura durante uma transação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar uma VIEW no banco de dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar obrigatoriamente cópias físicas dos registros.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de tabelas no banco.', FALSE),
(@questao_instalada_id, 'Disponibilizar uma consulta armazenada como tabela virtual.', TRUE),
(@questao_instalada_id, 'Executar somente comandos de exclusão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a função da cláusula ON em uma operação JOIN?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir a ordenação final dos registros.', FALSE),
(@questao_instalada_id, 'Limitar a quantidade de linhas retornadas.', FALSE),
(@questao_instalada_id, 'Criar automaticamente uma chave estrangeira.', FALSE),
(@questao_instalada_id, 'Especificar a condição de associação entre tabelas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Por que utilizar parâmetros em uma stored procedure?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir a passagem de valores para a procedure e, conforme o tipo do parâmetro, retornar valores.', TRUE),
(@questao_instalada_id, 'Impedir a reutilização do código SQL.', FALSE),
(@questao_instalada_id, 'Substituir automaticamente todos os índices.', FALSE),
(@questao_instalada_id, 'Executar exclusivamente comandos de criação de tabelas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar SAVEPOINT em uma transação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar permanentemente todas as alterações.', FALSE),
(@questao_instalada_id, 'Criar um ponto para permitir desfazer parcialmente alterações da transação.', TRUE),
(@questao_instalada_id, 'Encerrar automaticamente a conexão com o banco.', FALSE),
(@questao_instalada_id, 'Excluir os registros temporários do servidor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'O que caracteriza uma consulta correlacionada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma consulta que não utiliza nenhuma tabela.', FALSE),
(@questao_instalada_id, 'Uma consulta executada apenas uma vez pelo servidor.', FALSE),
(@questao_instalada_id, 'Uma subconsulta que referencia colunas da consulta externa.', TRUE),
(@questao_instalada_id, 'Uma consulta que obrigatoriamente utiliza UNION.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a diferença entre UNION e UNION ALL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'UNION ALL elimina duplicidades e UNION mantém todas.', FALSE),
(@questao_instalada_id, 'Ambos eliminam obrigatoriamente todas as duplicidades.', FALSE),
(@questao_instalada_id, 'UNION é utilizado apenas com tabelas temporárias.', FALSE),
(@questao_instalada_id, 'UNION elimina linhas duplicadas; UNION ALL preserva duplicidades.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade da cláusula DISTINCT em uma consulta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar linhas duplicadas do resultado considerando as expressões selecionadas.', TRUE),
(@questao_instalada_id, 'Excluir definitivamente registros duplicados da tabela.', FALSE),
(@questao_instalada_id, 'Criar automaticamente um índice UNIQUE.', FALSE),
(@questao_instalada_id, 'Ordenar os resultados em ordem crescente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Como a cláusula LIMIT pode ser utilizada em consultas MySQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar o número de colunas de uma tabela.', FALSE),
(@questao_instalada_id, 'Restringir a quantidade de linhas retornadas por uma consulta.', TRUE),
(@questao_instalada_id, 'Impedir a execução de subconsultas.', FALSE),
(@questao_instalada_id, 'Excluir linhas permanentemente do banco.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Qual é a finalidade de utilizar EXPLAIN antes de otimizar uma consulta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar automaticamente todas as otimizações possíveis.', FALSE),
(@questao_instalada_id, 'Apagar os índices que não são utilizados.', FALSE),
(@questao_instalada_id, 'Analisar o plano de execução e identificar possíveis pontos de melhoria.', TRUE),
(@questao_instalada_id, 'Confirmar as alterações pendentes da transação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_bd2_id, 'Por que é importante controlar privilégios de usuários em um banco de dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir que todos os usuários alterem qualquer tabela.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de autenticação.', FALSE),
(@questao_instalada_id, 'Garantir que todas as consultas utilizem índices.', FALSE),
(@questao_instalada_id, 'Restringir operações conforme as permissões necessárias e reduzir riscos de acesso indevido.', TRUE);

-- Origem: seeds/modulo_2/questoes_desenvolvimento_sistemas_1_dificil.sql

SET @quiz_ds1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API com JWT, qual é a finalidade de validar a assinatura do token?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que o usuário tenha autorização para qualquer recurso.', FALSE),
(@questao_instalada_id, 'Criptografar automaticamente o corpo da requisição.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de verificar a expiração.', FALSE),
(@questao_instalada_id, 'Detectar se o token foi alterado ou não foi assinado por uma chave confiável.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Uma API recebe uma idade como string ''abc'' e precisa armazená-la como inteiro. Qual conduta é correta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Rejeitar a entrada com erro de validação antes da persistência.', TRUE),
(@questao_instalada_id, 'Converter o valor silenciosamente para zero e prosseguir.', FALSE),
(@questao_instalada_id, 'Remover a coluna idade da tabela de destino.', FALSE),
(@questao_instalada_id, 'Retornar status 201 sem efetuar validação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma aplicação Express, o que pode acontecer se um middleware não enviar resposta nem chamar next()?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O navegador recebe obrigatoriamente uma página de login.', FALSE),
(@questao_instalada_id, 'A requisição pode ficar sem conclusão até ocorrer timeout ou encerramento da conexão.', TRUE),
(@questao_instalada_id, 'O Express responde automaticamente com 201.', FALSE),
(@questao_instalada_id, 'O banco de dados é recriado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a diferença entre autenticação e autorização?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ambas significam apenas criptografar senhas.', FALSE),
(@questao_instalada_id, 'Autorização substitui completamente a autenticação em qualquer sistema.', FALSE),
(@questao_instalada_id, 'Autenticação confirma a identidade; autorização verifica permissões de acesso.', TRUE),
(@questao_instalada_id, 'Autenticação define permissões; autorização sempre cria usuários.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API, por que evitar devolver detalhes internos de exceções SQL ao cliente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque erros SQL nunca devem ser registrados no servidor.', FALSE),
(@questao_instalada_id, 'Porque toda exceção SQL é necessariamente erro do navegador.', FALSE),
(@questao_instalada_id, 'Porque a API deve sempre responder com código 200.', FALSE),
(@questao_instalada_id, 'Porque podem revelar estrutura do banco e outras informações úteis a ataques.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é o efeito de uma restrição UNIQUE sobre a coluna email em MySQL?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impede a repetição de valores não nulos iguais na coluna, conforme a collation aplicada.', TRUE),
(@questao_instalada_id, 'Obriga todos os emails a terminarem em um domínio específico.', FALSE),
(@questao_instalada_id, 'Criptografa automaticamente os emails cadastrados.', FALSE),
(@questao_instalada_id, 'Impede que a tabela tenha outras colunas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Ao criar um endpoint que retorna dados privados, qual medida deve ser aplicada além da autenticação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retornar todos os dados e ocultá-los somente no front-end.', FALSE),
(@questao_instalada_id, 'Verificar se o usuário tem autorização para acessar aquele recurso específico.', TRUE),
(@questao_instalada_id, 'Usar sempre o método GET, independentemente da operação.', FALSE),
(@questao_instalada_id, 'Colocar o identificador do usuário apenas na URL e confiar nele.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Por que um pool de conexões costuma ser usado no acesso ao MySQL?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para transformar consultas SQL em HTML.', FALSE),
(@questao_instalada_id, 'Para impedir que transações sejam executadas.', FALSE),
(@questao_instalada_id, 'Para reutilizar conexões e administrar a concorrência de acesso ao banco.', TRUE),
(@questao_instalada_id, 'Para dispensar credenciais de conexão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em JavaScript, o que ocorre com Promise.all quando uma das Promises fornecidas rejeita?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todas as demais operações são canceladas automaticamente.', FALSE),
(@questao_instalada_id, 'A Promise resultante sempre resolve com os resultados parciais.', FALSE),
(@questao_instalada_id, 'A rejeição é convertida automaticamente em valor null.', FALSE),
(@questao_instalada_id, 'A Promise resultante rejeita com o motivo dessa rejeição, sem cancelar automaticamente as demais operações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em um cadastro de usuários, qual é a resposta mais apropriada quando o email já existe e viola uma regra de unicidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '409 Conflict, com mensagem que não exponha dados sensíveis.', TRUE),
(@questao_instalada_id, '201 Created, indicando novo cadastro concluído.', FALSE),
(@questao_instalada_id, '204 No Content, mesmo sem realizar cadastro.', FALSE),
(@questao_instalada_id, '500 Internal Server Error, com a senha armazenada no corpo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Uma transferência entre contas exige debitar uma conta e creditar outra. Qual abordagem preserva atomicidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ignorar erros após a primeira atualização.', FALSE),
(@questao_instalada_id, 'Executar ambas as operações na mesma transação e confirmar somente se todas tiverem sucesso.', TRUE),
(@questao_instalada_id, 'Executar cada operação em conexão isolada com commit imediato.', FALSE),
(@questao_instalada_id, 'Executar apenas o débito e deixar o crédito para o navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Uma API recebe o identificador de um pedido pela URL. Como evitar que um usuário veja pedidos de terceiros?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ocultar o botão de consulta na interface.', FALSE),
(@questao_instalada_id, 'Permitir o acesso desde que o identificador seja numérico.', FALSE),
(@questao_instalada_id, 'Conferir, no servidor, a permissão do usuário autenticado sobre o pedido solicitado.', TRUE),
(@questao_instalada_id, 'Confiar no identificador enviado pelo navegador sem consulta.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é o risco de implementar paginação com LIMIT e OFFSET sem uma ordenação determinística?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O banco sempre retorna erro de sintaxe.', FALSE),
(@questao_instalada_id, 'O servidor passa a aceitar apenas requisições POST.', FALSE),
(@questao_instalada_id, 'A consulta automaticamente duplica as tabelas.', FALSE),
(@questao_instalada_id, 'Registros podem aparecer em páginas diferentes ou ser omitidos quando a ordem varia.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Um serviço externo está temporariamente indisponível. Qual estratégia é apropriada para uma chamada idempotente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar timeout e tentativas limitadas com espera progressiva, quando pertinente.', TRUE),
(@questao_instalada_id, 'Repetir sem limite e sem intervalo.', FALSE),
(@questao_instalada_id, 'Desabilitar permanentemente o tratamento de erros.', FALSE),
(@questao_instalada_id, 'Ignorar o resultado e sempre informar sucesso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a diferença entre um teste unitário e um teste de integração no back-end?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O teste de integração substitui a necessidade de testar regras de negócio.', FALSE),
(@questao_instalada_id, 'O unitário verifica uma unidade isolada; o de integração verifica a interação entre componentes.', TRUE),
(@questao_instalada_id, 'O unitário exige sempre internet; o de integração nunca usa dependências.', FALSE),
(@questao_instalada_id, 'Ambos testam somente a aparência da interface.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Uma aplicação utiliza JWT assinado, mas precisa invalidar imediatamente tokens de um usuário. Qual alternativa atende a esse requisito?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confiar exclusivamente na assinatura até o token expirar.', FALSE),
(@questao_instalada_id, 'Remover o campo exp do token.', FALSE),
(@questao_instalada_id, 'Implementar controle de revogação ou sessões no servidor e verificá-lo nas requisições.', TRUE),
(@questao_instalada_id, 'Apenas aumentar o prazo de validade dos tokens.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual problema pode surgir ao fazer SELECT, verificar saldo e depois UPDATE sem controle de concorrência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O SQL deixa de aceitar cláusulas WHERE.', FALSE),
(@questao_instalada_id, 'A tabela passa automaticamente a ser somente leitura.', FALSE),
(@questao_instalada_id, 'Toda requisição retorna status 404.', FALSE),
(@questao_instalada_id, 'Duas operações simultâneas podem usar o mesmo saldo inicial e produzir atualização incorreta.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma operação com transação, por que usar a mesma conexão para todas as instruções?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque o estado transacional está associado à conexão que iniciou a transação.', TRUE),
(@questao_instalada_id, 'Porque cada instrução precisa criar um banco diferente.', FALSE),
(@questao_instalada_id, 'Porque transações SQL não permitem mais de uma instrução.', FALSE),
(@questao_instalada_id, 'Porque conexões de pool nunca suportam transações.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a principal finalidade de um identificador de correlação nos logs de uma API?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que requisições nunca apresentem falhas.', FALSE),
(@questao_instalada_id, 'Relacionar eventos e mensagens de uma mesma requisição durante o diagnóstico.', TRUE),
(@questao_instalada_id, 'Substituir a autenticação do usuário.', FALSE),
(@questao_instalada_id, 'Criptografar automaticamente o banco de dados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API pública, por que aplicar limitação de taxa de requisições?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para substituir validação de entrada e autenticação.', FALSE),
(@questao_instalada_id, 'Para eliminar o custo de armazenamento de dados.', FALSE),
(@questao_instalada_id, 'Para reduzir abuso e consumo excessivo de recursos por clientes.', TRUE),
(@questao_instalada_id, 'Para garantir que toda chamada receba status 200.', FALSE);

-- Origem: seeds/modulo_2/questoes_desenvolvimento_sistemas_1_facil.sql

SET @quiz_ds1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que é back-end em uma aplicação web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A parte que define apenas as cores da interface.', FALSE),
(@questao_instalada_id, 'O arquivo que contém somente imagens do site.', FALSE),
(@questao_instalada_id, 'O programa usado exclusivamente para desenhar telas.', FALSE),
(@questao_instalada_id, 'A parte responsável pelo processamento no servidor e pelas regras de negócio.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual protocolo é normalmente usado para comunicação entre navegador e servidor web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HTTP.', TRUE),
(@questao_instalada_id, 'SMTP.', FALSE),
(@questao_instalada_id, 'FTP.', FALSE),
(@questao_instalada_id, 'SSH.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API REST, qual método HTTP é geralmente usado para consultar um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PATCH.', FALSE),
(@questao_instalada_id, 'GET.', TRUE),
(@questao_instalada_id, 'POST.', FALSE),
(@questao_instalada_id, 'DELETE.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual formato é muito utilizado para trocar dados entre uma API e seu cliente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'MP3.', FALSE),
(@questao_instalada_id, 'PDF.', FALSE),
(@questao_instalada_id, 'JSON.', TRUE),
(@questao_instalada_id, 'PNG.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a função de uma rota no servidor web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir a resolução física do monitor.', FALSE),
(@questao_instalada_id, 'Criar automaticamente a interface visual do navegador.', FALSE),
(@questao_instalada_id, 'Alterar a velocidade da conexão de internet.', FALSE),
(@questao_instalada_id, 'Associar uma URL e um método HTTP a um tratamento de requisição.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que significa a sigla API?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Interface de Programação de Aplicações.', TRUE),
(@questao_instalada_id, 'Acesso Privado à Internet.', FALSE),
(@questao_instalada_id, 'Aplicação de Processamento Interno.', FALSE),
(@questao_instalada_id, 'Arquivo de Programação Integrada.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual código HTTP indica que uma requisição foi atendida com sucesso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '401.', FALSE),
(@questao_instalada_id, '200.', TRUE),
(@questao_instalada_id, '404.', FALSE),
(@questao_instalada_id, '500.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual código HTTP indica que o recurso solicitado não foi encontrado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '200.', FALSE),
(@questao_instalada_id, '204.', FALSE),
(@questao_instalada_id, '404.', TRUE),
(@questao_instalada_id, '201.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Para que serve um banco de dados em uma aplicação back-end?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o sistema operacional do servidor.', FALSE),
(@questao_instalada_id, 'Exibir animações diretamente no navegador.', FALSE),
(@questao_instalada_id, 'Controlar a luminosidade do monitor.', FALSE),
(@questao_instalada_id, 'Armazenar e recuperar informações de forma organizada.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a finalidade de uma variável em um programa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar um valor que pode ser utilizado pelo código.', TRUE),
(@questao_instalada_id, 'Executar automaticamente todas as funções.', FALSE),
(@questao_instalada_id, 'Garantir que o servidor nunca falhe.', FALSE),
(@questao_instalada_id, 'Substituir a necessidade de algoritmos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual comando SQL recupera registros de uma tabela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DELETE.', FALSE),
(@questao_instalada_id, 'SELECT.', TRUE),
(@questao_instalada_id, 'INSERT.', FALSE),
(@questao_instalada_id, 'UPDATE.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual método HTTP é normalmente usado para enviar dados de criação de um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HEAD.', FALSE),
(@questao_instalada_id, 'OPTIONS.', FALSE),
(@questao_instalada_id, 'POST.', TRUE),
(@questao_instalada_id, 'GET.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que é uma função em programação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um arquivo que necessariamente contém imagens.', FALSE),
(@questao_instalada_id, 'Uma conexão física entre computadores.', FALSE),
(@questao_instalada_id, 'Um tipo exclusivo de banco de dados.', FALSE),
(@questao_instalada_id, 'Um bloco reutilizável de instruções que pode receber argumentos.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a principal função de um servidor de aplicações?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Receber requisições e executar a lógica necessária para produzir respostas.', TRUE),
(@questao_instalada_id, 'Converter toda página em um arquivo de vídeo.', FALSE),
(@questao_instalada_id, 'Ajustar automaticamente o brilho do navegador.', FALSE),
(@questao_instalada_id, 'Substituir todos os computadores clientes.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual tecnologia permite executar JavaScript no servidor?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SVG.', FALSE),
(@questao_instalada_id, 'Node.js.', TRUE),
(@questao_instalada_id, 'CSS.', FALSE),
(@questao_instalada_id, 'HTML.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que é uma requisição HTTP?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma instrução de montagem de hardware.', FALSE),
(@questao_instalada_id, 'Um arquivo de áudio transmitido pelo monitor.', FALSE),
(@questao_instalada_id, 'Uma mensagem enviada por um cliente a um servidor para solicitar uma operação.', TRUE),
(@questao_instalada_id, 'Uma cópia obrigatória de todo o banco de dados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a função de um parâmetro em uma função?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar o código-fonte depois da execução.', FALSE),
(@questao_instalada_id, 'Criar uma tabela sem conexão com o programa.', FALSE),
(@questao_instalada_id, 'Determinar a cor do navegador.', FALSE),
(@questao_instalada_id, 'Receber um valor fornecido durante a chamada da função.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual código HTTP é comumente retornado após a criação bem-sucedida de um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '201.', TRUE),
(@questao_instalada_id, '404.', FALSE),
(@questao_instalada_id, '403.', FALSE),
(@questao_instalada_id, '503.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma aplicação, o que é autenticação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compactar os arquivos estáticos do site.', FALSE),
(@questao_instalada_id, 'Verificar a identidade de quem solicita acesso.', TRUE),
(@questao_instalada_id, 'Definir as cores do formulário de login.', FALSE),
(@questao_instalada_id, 'Ordenar resultados de uma consulta SQL.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que é uma exceção em programação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma propriedade visual obrigatória de um botão.', FALSE),
(@questao_instalada_id, 'Um sinônimo de variável global.', FALSE),
(@questao_instalada_id, 'Uma condição anormal que pode interromper o fluxo esperado da execução.', TRUE),
(@questao_instalada_id, 'Uma instrução que sempre retorna verdadeiro.', FALSE);

-- Origem: seeds/modulo_2/questoes_desenvolvimento_sistemas_1_medio.sql

SET @quiz_ds1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Ao receber JSON em uma API, por que validar os dados de entrada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para garantir que todo pedido tenha status 200.', FALSE),
(@questao_instalada_id, 'Para dispensar a autenticação dos usuários.', FALSE),
(@questao_instalada_id, 'Para transformar qualquer dado em senha segura.', FALSE),
(@questao_instalada_id, 'Para rejeitar valores inválidos antes de executar operações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a diferença entre os métodos PUT e PATCH na semântica usual de APIs HTTP?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PUT representa a substituição do estado do recurso; PATCH aplica modificações parciais.', TRUE),
(@questao_instalada_id, 'PUT apenas consulta recursos; PATCH sempre os exclui.', FALSE),
(@questao_instalada_id, 'PUT e PATCH são métodos exclusivos para arquivos HTML.', FALSE),
(@questao_instalada_id, 'PATCH é obrigatório para qualquer resposta de sucesso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual código HTTP é apropriado quando uma requisição exige autenticação e não apresenta credenciais válidas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '304.', FALSE),
(@questao_instalada_id, '401.', TRUE),
(@questao_instalada_id, '200.', FALSE),
(@questao_instalada_id, '201.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API, qual é a vantagem de separar rotas, controladores e modelos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir que o servidor utilize banco de dados.', FALSE),
(@questao_instalada_id, 'Garantir automaticamente que todo código seja seguro.', FALSE),
(@questao_instalada_id, 'Organizar responsabilidades e facilitar manutenção e testes.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de tratar erros.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Por que consultas SQL parametrizadas são recomendadas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque permitem executar qualquer SQL sem permissões.', FALSE),
(@questao_instalada_id, 'Porque substituem o uso de índices em tabelas.', FALSE),
(@questao_instalada_id, 'Porque tornam desnecessária a validação de tipos.', FALSE),
(@questao_instalada_id, 'Porque separam valores fornecidos pelo usuário da estrutura do comando SQL.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em JavaScript, o que a palavra-chave async indica ao declarar uma função?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Que a função retorna uma Promise e pode usar await.', TRUE),
(@questao_instalada_id, 'Que a função será executada somente uma vez.', FALSE),
(@questao_instalada_id, 'Que a função não pode lançar exceções.', FALSE),
(@questao_instalada_id, 'Que a função sempre executa em uma nova thread.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é o papel de um middleware no Express?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o protocolo HTTP por FTP.', FALSE),
(@questao_instalada_id, 'Executar processamento intermediário no fluxo de requisições e respostas.', TRUE),
(@questao_instalada_id, 'Criar automaticamente as tabelas do banco.', FALSE),
(@questao_instalada_id, 'Desenhar elementos visuais da página.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual resposta HTTP é adequada para uma operação DELETE bem-sucedida que não retorna corpo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '401 Unauthorized.', FALSE),
(@questao_instalada_id, '500 Internal Server Error.', FALSE),
(@questao_instalada_id, '204 No Content.', TRUE),
(@questao_instalada_id, '404 Not Found.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a finalidade de um arquivo de variáveis de ambiente em um projeto back-end?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar obrigatoriamente todos os registros dos usuários.', FALSE),
(@questao_instalada_id, 'Substituir o gerenciador de pacotes do projeto.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de configuração do servidor.', FALSE),
(@questao_instalada_id, 'Configurar valores que variam entre ambientes sem fixá-los no código-fonte.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual risco surge quando uma API retorna diretamente o hash da senha de um usuário?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exposição desnecessária de informação sensível.', TRUE),
(@questao_instalada_id, 'Aumento automático do tempo de expiração do token.', FALSE),
(@questao_instalada_id, 'Impossibilidade de serializar qualquer objeto JSON.', FALSE),
(@questao_instalada_id, 'Conversão do hash em texto puro pelo navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Ao usar await dentro de try/catch, qual é a finalidade do catch?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Transformar toda resposta em status 201.', FALSE),
(@questao_instalada_id, 'Tratar rejeições e erros lançados durante a operação aguardada.', TRUE),
(@questao_instalada_id, 'Garantir que a operação nunca falhe.', FALSE),
(@questao_instalada_id, 'Repetir a requisição indefinidamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é o benefício de usar uma chave estrangeira entre pedido e cliente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criptografar automaticamente os dados dos pedidos.', FALSE),
(@questao_instalada_id, 'Evitar a necessidade de realizar consultas JOIN.', FALSE),
(@questao_instalada_id, 'Impedir referências a clientes inexistentes, conforme as regras da restrição.', TRUE),
(@questao_instalada_id, 'Permitir pedidos sem qualquer identificador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'O que é paginação em um endpoint de listagem?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter a API em páginas HTML estáticas.', FALSE),
(@questao_instalada_id, 'Duplicar todos os registros antes de enviá-los.', FALSE),
(@questao_instalada_id, 'Executar uma requisição para cada campo de uma tabela.', FALSE),
(@questao_instalada_id, 'Dividir resultados em conjuntos menores, acessados por páginas ou cursores.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a função do comando npm install em um projeto Node.js?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Instalar dependências declaradas ou especificadas para o projeto.', TRUE),
(@questao_instalada_id, 'Inicializar obrigatoriamente um banco MySQL.', FALSE),
(@questao_instalada_id, 'Publicar automaticamente o servidor na internet.', FALSE),
(@questao_instalada_id, 'Executar testes de carga no navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual prática reduz o risco de armazenar senhas de maneira insegura?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar senhas completas nos logs do servidor.', FALSE),
(@questao_instalada_id, 'Usar algoritmo apropriado de hash de senhas com salt, como bcrypt ou Argon2.', TRUE),
(@questao_instalada_id, 'Salvar as senhas diretamente em texto puro.', FALSE),
(@questao_instalada_id, 'Codificar senhas em Base64 e tratá-las como criptografadas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Em uma API REST, o que significa uma operação idempotente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A operação necessariamente cria um novo recurso.', FALSE),
(@questao_instalada_id, 'A operação nunca depende de autenticação.', FALSE),
(@questao_instalada_id, 'Repetir a mesma requisição tem o mesmo efeito pretendido no estado do servidor que executá-la uma vez.', TRUE),
(@questao_instalada_id, 'A operação sempre retorna o mesmo horário.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Quando usar uma transação em uma operação que grava em duas tabelas relacionadas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quando se deseja ignorar erros de integridade.', FALSE),
(@questao_instalada_id, 'Quando a aplicação não utiliza conexão com banco.', FALSE),
(@questao_instalada_id, 'Quando cada gravação precisa ser confirmada independentemente.', FALSE),
(@questao_instalada_id, 'Quando as duas gravações devem ser confirmadas ou desfeitas como uma unidade.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual é a função de um índice em uma coluna consultada frequentemente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ajudar o banco a localizar registros com maior eficiência em consultas adequadas.', TRUE),
(@questao_instalada_id, 'Garantir que qualquer consulta seja instantânea.', FALSE),
(@questao_instalada_id, 'Substituir as restrições de chave estrangeira.', FALSE),
(@questao_instalada_id, 'Impedir alterações em todos os registros.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Qual cabeçalho HTTP costuma informar o tipo de mídia do corpo de uma requisição?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cache-Control.', FALSE),
(@questao_instalada_id, 'Content-Type.', TRUE),
(@questao_instalada_id, 'Accept-Language.', FALSE),
(@questao_instalada_id, 'User-Agent.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds1_id, 'Por que é importante diferenciar erros do cliente (4xx) de erros do servidor (5xx)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para ocultar qualquer problema de autenticação.', FALSE),
(@questao_instalada_id, 'Para impedir que a API produza mensagens JSON.', FALSE),
(@questao_instalada_id, 'Para comunicar se a falha está relacionada à requisição ou ao processamento do servidor.', TRUE),
(@questao_instalada_id, 'Para garantir que todos os erros sejam corrigidos pelo navegador.', FALSE);

-- Origem: seeds/modulo_2/questoes_planejamento_tcc_dificil.sql

SET @quiz_tcc_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Planejamento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Uma equipe tem seis semanas e funcionalidades demais. Qual abordagem reduz o risco de não entregar?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a fase de testes sem avaliação', FALSE),
(@questao_instalada_id, 'Prometer todas as funcionalidades sem estimativa', FALSE),
(@questao_instalada_id, 'Priorizar um conjunto mínimo de funcionalidades essenciais e validáveis', TRUE),
(@questao_instalada_id, 'Começar simultaneamente todas as funcionalidades', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a principal limitação de usar apenas entrevistas com um gestor no levantamento de requisitos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Entrevistas não podem gerar requisitos funcionais', FALSE),
(@questao_instalada_id, 'Um gestor nunca conhece processos internos', FALSE),
(@questao_instalada_id, 'A técnica dispensa validação posterior', FALSE),
(@questao_instalada_id, 'Outros perfis de usuários podem ter necessidades não identificadas', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Em um projeto com dependências, o atraso de uma tarefa crítica tende a causar qual efeito?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pode atrasar a conclusão se não houver folga ou recuperação', TRUE),
(@questao_instalada_id, 'Reduz automaticamente o esforço das demais tarefas', FALSE),
(@questao_instalada_id, 'Melhora a qualidade do produto por definição', FALSE),
(@questao_instalada_id, 'Elimina a necessidade de atualizar o cronograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Um objetivo diz: Desenvolver um sistema melhor. Qual revisão é metodologicamente superior?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Acrescentar mais adjetivos sem indicadores', FALSE),
(@questao_instalada_id, 'Especificar funcionalidades e critérios verificáveis de melhoria', TRUE),
(@questao_instalada_id, 'Trocar melhor por excelente sem definir métricas', FALSE),
(@questao_instalada_id, 'Remover o objetivo geral', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que não se deve confundir correlação com causalidade em uma pesquisa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A causalidade independe de qualquer evidência', FALSE),
(@questao_instalada_id, 'A correlação só existe em pesquisas qualitativas', FALSE),
(@questao_instalada_id, 'Duas variáveis associadas não demonstram, por si só, causa e efeito', TRUE),
(@questao_instalada_id, 'Toda correlação comprova uma causa única', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual medida fortalece a validade de uma conclusão sobre necessidades dos usuários?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar apenas a primeira resposta recebida', FALSE),
(@questao_instalada_id, 'Excluir dados que contradizem a hipótese', FALSE),
(@questao_instalada_id, 'Evitar registrar como os dados foram obtidos', FALSE),
(@questao_instalada_id, 'Triangular entrevistas, observações e documentos do processo', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Ao selecionar uma solução tecnológica, qual critério é mais defensável academicamente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comparar alternativas com requisitos, restrições e justificativas documentadas', TRUE),
(@questao_instalada_id, 'Escolher exclusivamente a ferramenta mais popular', FALSE),
(@questao_instalada_id, 'Adotar a primeira tecnologia conhecida sem análise', FALSE),
(@questao_instalada_id, 'Evitar apresentar os motivos da decisão', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Um cronograma apresenta tarefas com duração estimada, mas sem responsáveis. Qual risco isso cria?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garante execução paralela de todas as atividades', FALSE),
(@questao_instalada_id, 'Dificulta a atribuição de execução e o acompanhamento das entregas', TRUE),
(@questao_instalada_id, 'Impede matematicamente qualquer estimativa de prazo', FALSE),
(@questao_instalada_id, 'Elimina a necessidade de comunicação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual relação entre problema, objetivos e resultados torna o TCC coerente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O problema deve ser substituído pela conclusão sem registro', FALSE),
(@questao_instalada_id, 'Os objetivos devem ser escolhidos depois da avaliação final', FALSE),
(@questao_instalada_id, 'Os resultados devem ser analisados à luz do problema e dos objetivos estabelecidos', TRUE),
(@questao_instalada_id, 'Os resultados devem ignorar os objetivos após a implementação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Uma pesquisa de campo coleta nomes e contatos dos participantes. Qual prática é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Publicar todos os contatos para facilitar auditoria', FALSE),
(@questao_instalada_id, 'Compartilhar a planilha com qualquer interessado', FALSE),
(@questao_instalada_id, 'Manter dados indefinidamente sem justificativa', FALSE),
(@questao_instalada_id, 'Coletar apenas dados necessários e definir acesso e finalidade', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Como lidar com requisitos contraditórios informados por setores diferentes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Documentar o conflito e negociar uma decisão com as partes envolvidas', TRUE),
(@questao_instalada_id, 'Implementar ambos sem analisar incompatibilidades', FALSE),
(@questao_instalada_id, 'Escolher aleatoriamente uma das versões', FALSE),
(@questao_instalada_id, 'Ocultar o conflito na documentação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que torna um plano de testes coerente com o planejamento do TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir casos de teste sem conhecer funcionalidades', FALSE),
(@questao_instalada_id, 'Relacionar cenários de teste aos requisitos e critérios de aceitação', TRUE),
(@questao_instalada_id, 'Testar apenas a tela inicial porque é mais visível', FALSE),
(@questao_instalada_id, 'Executar testes sem registrar resultados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual evidência permite avaliar a eficácia de um sistema proposto para reduzir retrabalho?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Contar exclusivamente o número de arquivos criados', FALSE),
(@questao_instalada_id, 'Considerar a opinião dos desenvolvedores como prova suficiente', FALSE),
(@questao_instalada_id, 'Comparar indicadores definidos antes e depois da implantação, controlando limitações', TRUE),
(@questao_instalada_id, 'Relatar somente que a interface ficou bonita', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Quando uma hipótese não é confirmada pelos dados, qual atitude científica é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir as observações divergentes', FALSE),
(@questao_instalada_id, 'Alterar os dados para confirmar a hipótese', FALSE),
(@questao_instalada_id, 'Omitir a hipótese do relatório sem explicação', FALSE),
(@questao_instalada_id, 'Relatar o resultado e discutir suas possíveis explicações e limitações', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Uma equipe quer usar um questionário com perguntas tendenciosas. Qual problema metodológico isso pode causar?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Induzir respostas e comprometer a qualidade dos dados', TRUE),
(@questao_instalada_id, 'Aumentar necessariamente a representatividade da amostra', FALSE),
(@questao_instalada_id, 'Eliminar qualquer viés de seleção', FALSE),
(@questao_instalada_id, 'Transformar opiniões em medições objetivas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a vantagem de manter histórico de decisões de arquitetura no TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de diagramas e testes', FALSE),
(@questao_instalada_id, 'Permitir compreender alternativas, justificativas e consequências das escolhas', TRUE),
(@questao_instalada_id, 'Impedir qualquer evolução técnica futura', FALSE),
(@questao_instalada_id, 'Substituir o código-fonte do sistema', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Ao estimar esforço, por que considerar incertezas e dependências?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque dependências nunca afetam o caminho crítico', FALSE),
(@questao_instalada_id, 'Porque incertezas podem ser ignoradas após o planejamento', FALSE),
(@questao_instalada_id, 'Porque estimativas pontuais podem ocultar riscos relevantes para o prazo', TRUE),
(@questao_instalada_id, 'Porque toda tarefa tem duração fixa e conhecida', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual abordagem é adequada quando o cliente pede uma funcionalidade fora do objetivo do TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Implementá-la imediatamente, independentemente do prazo', FALSE),
(@questao_instalada_id, 'Excluir a funcionalidade do registro de solicitações', FALSE),
(@questao_instalada_id, 'Alterar o objetivo acadêmico sem consultar a equipe', FALSE),
(@questao_instalada_id, 'Registrar a demanda e avaliar sua prioridade e impacto no escopo', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Como avaliar se um requisito não funcional de desempenho foi atendido?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar medições sob condições definidas e compará-las ao limite especificado', TRUE),
(@questao_instalada_id, 'Perguntar apenas se o sistema parece rápido', FALSE),
(@questao_instalada_id, 'Verificar se o código contém comentários', FALSE),
(@questao_instalada_id, 'Contar quantas telas foram desenhadas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que uma análise de limitações é importante na conclusão do TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comprova que todas as hipóteses foram confirmadas', FALSE),
(@questao_instalada_id, 'Delimita o alcance dos resultados e indica cuidados na interpretação', TRUE),
(@questao_instalada_id, 'Invalida automaticamente todo o trabalho', FALSE),
(@questao_instalada_id, 'Substitui a apresentação dos resultados', FALSE);

-- Origem: seeds/modulo_2/questoes_planejamento_tcc_facil.sql

SET @quiz_tcc_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Planejamento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é o objetivo principal do planejamento de um TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que não haverá alterações no projeto', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de orientação', FALSE),
(@questao_instalada_id, 'Organizar as etapas necessárias para desenvolver o trabalho', TRUE),
(@questao_instalada_id, 'Substituir a pesquisa por opiniões pessoais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é o tema de um TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A lista de referências consultadas', FALSE),
(@questao_instalada_id, 'A conclusão definitiva da pesquisa', FALSE),
(@questao_instalada_id, 'O calendário de apresentações', FALSE),
(@questao_instalada_id, 'O assunto geral que será investigado', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual elemento expressa a questão que a pesquisa pretende responder?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Problema de pesquisa', TRUE),
(@questao_instalada_id, 'Lista de figuras', FALSE),
(@questao_instalada_id, 'Capa', FALSE),
(@questao_instalada_id, 'Sumário', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Para que serve a justificativa de um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Listar somente os integrantes da equipe', FALSE),
(@questao_instalada_id, 'Explicar a relevância e os motivos da pesquisa', TRUE),
(@questao_instalada_id, 'Apresentar os resultados já comprovados', FALSE),
(@questao_instalada_id, 'Substituir os objetivos específicos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que caracteriza um objetivo geral?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apresentar a bibliografia em ordem alfabética', FALSE),
(@questao_instalada_id, 'Registrar todas as reuniões realizadas', FALSE),
(@questao_instalada_id, 'Expressar o propósito central do trabalho', TRUE),
(@questao_instalada_id, 'Descrever cada tarefa diária da equipe', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a função dos objetivos específicos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Repetir o título do trabalho', FALSE),
(@questao_instalada_id, 'Informar apenas a data de entrega', FALSE),
(@questao_instalada_id, 'Substituir a análise dos resultados', FALSE),
(@questao_instalada_id, 'Detalhar etapas que contribuem para o objetivo geral', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é um cronograma de projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma distribuição de atividades ao longo do tempo', TRUE),
(@questao_instalada_id, 'Uma relação de custos sem datas', FALSE),
(@questao_instalada_id, 'Uma lista de equipamentos defeituosos', FALSE),
(@questao_instalada_id, 'Um resumo das conclusões', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a finalidade de uma pesquisa bibliográfica?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Testar a interface diretamente com clientes', FALSE),
(@questao_instalada_id, 'Consultar e analisar publicações pertinentes ao tema', TRUE),
(@questao_instalada_id, 'Entrevistar exclusivamente usuários do sistema', FALSE),
(@questao_instalada_id, 'Desenvolver o código-fonte sem planejamento', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que significa delimitar o tema?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retirar todas as restrições do projeto', FALSE),
(@questao_instalada_id, 'Decidir antecipadamente os resultados', FALSE),
(@questao_instalada_id, 'Definir um recorte viável e específico do assunto', TRUE),
(@questao_instalada_id, 'Escolher um tema cada vez mais abrangente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual documento descreve o planejamento inicial do TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manual de instalação do sistema', FALSE),
(@questao_instalada_id, 'Termo de encerramento do projeto', FALSE),
(@questao_instalada_id, 'Relatório de testes finais', FALSE),
(@questao_instalada_id, 'Pré-projeto de pesquisa', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Quem costuma acompanhar e orientar o desenvolvimento acadêmico do TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Professor orientador', TRUE),
(@questao_instalada_id, 'Somente o fornecedor de equipamentos', FALSE),
(@questao_instalada_id, 'Exclusivamente o usuário final', FALSE),
(@questao_instalada_id, 'Apenas o responsável financeiro', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a função de uma referência bibliográfica?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar senhas do projeto', FALSE),
(@questao_instalada_id, 'Identificar as fontes utilizadas no trabalho', TRUE),
(@questao_instalada_id, 'Substituir a autoria do texto', FALSE),
(@questao_instalada_id, 'Garantir que toda fonte esteja correta', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é uma metodologia de pesquisa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente a lista de anexos', FALSE),
(@questao_instalada_id, 'O resultado final do software', FALSE),
(@questao_instalada_id, 'Conjunto de procedimentos para conduzir a investigação', TRUE),
(@questao_instalada_id, 'Apenas a escolha da fonte tipográfica', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é um requisito funcional de um sistema?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma estimativa de preço do servidor', FALSE),
(@questao_instalada_id, 'Uma regra de formatação do relatório', FALSE),
(@questao_instalada_id, 'Um prazo para apresentação oral', FALSE),
(@questao_instalada_id, 'Uma funcionalidade que o sistema deve oferecer', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual exemplo representa um requisito não funcional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O sistema deve responder às consultas em até dois segundos', TRUE),
(@questao_instalada_id, 'O aluno pode cadastrar uma pergunta', FALSE),
(@questao_instalada_id, 'O professor pode criar um quiz', FALSE),
(@questao_instalada_id, 'O usuário pode recuperar sua senha', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que registrar as reuniões de levantamento de requisitos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para substituir o desenvolvimento do sistema', FALSE),
(@questao_instalada_id, 'Para preservar decisões e pendências discutidas', TRUE),
(@questao_instalada_id, 'Para dispensar validações posteriores', FALSE),
(@questao_instalada_id, 'Para impedir qualquer mudança no projeto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é um protótipo de interface?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um relatório de despesas da equipe', FALSE),
(@questao_instalada_id, 'Uma cópia integral do código de produção', FALSE),
(@questao_instalada_id, 'Uma representação preliminar das telas e interações', TRUE),
(@questao_instalada_id, 'Um banco de dados obrigatoriamente concluído', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a utilidade de um diagrama de casos de uso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Mostrar a temperatura do servidor', FALSE),
(@questao_instalada_id, 'Calcular o consumo de memória RAM', FALSE),
(@questao_instalada_id, 'Descrever exclusivamente o esquema de cores', FALSE),
(@questao_instalada_id, 'Representar interações entre atores e funcionalidades', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que é uma entrega ou marco do cronograma?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um ponto relevante de conclusão ou verificação', TRUE),
(@questao_instalada_id, 'Uma alteração aleatória sem registro', FALSE),
(@questao_instalada_id, 'Uma tarefa que nunca termina', FALSE),
(@questao_instalada_id, 'Uma despesa não planejada', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que é importante definir responsabilidades na equipe?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para garantir que todos façam a mesma tarefa', FALSE),
(@questao_instalada_id, 'Para deixar claro quem conduz cada atividade', TRUE),
(@questao_instalada_id, 'Para impedir a comunicação entre integrantes', FALSE),
(@questao_instalada_id, 'Para eliminar a necessidade de testes', FALSE);

-- Origem: seeds/modulo_2/questoes_planejamento_tcc_medio.sql

SET @quiz_tcc_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Planejamento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Como um problema de pesquisa bem formulado contribui para o TCC?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Determina obrigatoriamente uma solução única', FALSE),
(@questao_instalada_id, 'Substitui a fundamentação teórica', FALSE),
(@questao_instalada_id, 'Orienta a investigação e ajuda a definir objetivos coerentes', TRUE),
(@questao_instalada_id, 'Elimina a necessidade de coletar evidências', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual relação adequada deve existir entre objetivos e metodologia?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A metodologia deve ser escolhida sem considerar os objetivos', FALSE),
(@questao_instalada_id, 'Os objetivos devem ser ocultados até a entrega', FALSE),
(@questao_instalada_id, 'A metodologia deve reproduzir integralmente o cronograma', FALSE),
(@questao_instalada_id, 'Os procedimentos escolhidos devem permitir alcançar os objetivos', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Uma equipe quer estudar todos os sistemas empresariais existentes. Qual é a melhor ação inicial?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Restringir o escopo a um problema e contexto definidos', TRUE),
(@questao_instalada_id, 'Manter todos os setores e tecnologias no projeto', FALSE),
(@questao_instalada_id, 'Iniciar a codificação antes de conhecer o cliente', FALSE),
(@questao_instalada_id, 'Eliminar o prazo de conclusão', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Ao entrevistar um cliente para o TCC, qual prática favorece requisitos confiáveis?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descartar divergências entre usuários', FALSE),
(@questao_instalada_id, 'Registrar respostas e confirmar o entendimento com o entrevistado', TRUE),
(@questao_instalada_id, 'Presumir que necessidades implícitas são fatos', FALSE),
(@questao_instalada_id, 'Fazer somente perguntas que confirmem a solução escolhida', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual evidência é mais adequada para justificar um problema operacional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A preferência pessoal pela linguagem escolhida', FALSE),
(@questao_instalada_id, 'A quantidade de cores da interface', FALSE),
(@questao_instalada_id, 'Registros e relatos verificáveis sobre o processo atual', TRUE),
(@questao_instalada_id, 'Uma opinião isolada sem contexto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a diferença entre escopo e cronograma?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Escopo informa datas; cronograma define permissões', FALSE),
(@questao_instalada_id, 'Ambos representam somente o orçamento', FALSE),
(@questao_instalada_id, 'Ambos são listas de referências', FALSE),
(@questao_instalada_id, 'Escopo define o que será entregue; cronograma indica quando', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Uma tarefa depende da aprovação dos requisitos. Como representá-la no planejamento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar a dependência antes de programar a execução', TRUE),
(@questao_instalada_id, 'Ignorar a aprovação e marcar a tarefa como concluída', FALSE),
(@questao_instalada_id, 'Remover a tarefa do cronograma', FALSE),
(@questao_instalada_id, 'Trocar a aprovação por uma estimativa de custo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que manter um registro de riscos durante o planejamento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Transformar hipóteses em resultados', FALSE),
(@questao_instalada_id, 'Antecipar eventos que podem comprometer o projeto e planejar respostas', TRUE),
(@questao_instalada_id, 'Garantir que nenhum imprevisto ocorrerá', FALSE),
(@questao_instalada_id, 'Eliminar a participação do orientador', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual situação indica uma hipótese de pesquisa, e não um fato comprovado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O formulário possui cinco campos', FALSE),
(@questao_instalada_id, 'O banco contém sete tabelas', FALSE),
(@questao_instalada_id, 'A centralização dos registros poderá reduzir retrabalho', TRUE),
(@questao_instalada_id, 'A entrevista foi realizada na terça-feira', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Como distinguir fonte primária de fonte secundária em uma pesquisa de campo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A primária é sempre digital; a secundária é sempre impressa', FALSE),
(@questao_instalada_id, 'A primária dispensa autoria; a secundária exige software', FALSE),
(@questao_instalada_id, 'A primária contém apenas imagens; a secundária contém código', FALSE),
(@questao_instalada_id, 'A primária fornece dados obtidos diretamente; a secundária analisa dados já publicados', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que a rastreabilidade de requisitos é útil?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permite relacionar necessidades, funcionalidades e testes', TRUE),
(@questao_instalada_id, 'Substitui o contato com o cliente', FALSE),
(@questao_instalada_id, 'Impede toda alteração de escopo', FALSE),
(@questao_instalada_id, 'Elimina o controle de versões', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Em um TCC de software, qual é o benefício de validar um protótipo com usuários?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir testes de integração', FALSE),
(@questao_instalada_id, 'Identificar problemas de entendimento antes de implementar tudo', TRUE),
(@questao_instalada_id, 'Garantir ausência de defeitos no produto final', FALSE),
(@questao_instalada_id, 'Dispensar os requisitos não funcionais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual estratégia torna um objetivo específico mais verificável?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrever intenções sem qualquer critério', FALSE),
(@questao_instalada_id, 'Misturar vários objetivos incompatíveis', FALSE),
(@questao_instalada_id, 'Empregar verbo de ação e indicar um resultado observável', TRUE),
(@questao_instalada_id, 'Utilizar expressões vagas como melhorar tudo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'O que caracteriza uma restrição de projeto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma funcionalidade opcional já implementada', FALSE),
(@questao_instalada_id, 'Uma opinião sem relação com o trabalho', FALSE),
(@questao_instalada_id, 'Uma conclusão obtida após a entrega', FALSE),
(@questao_instalada_id, 'Uma condição que limita escolhas, como prazo ou orçamento', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que o planejamento deve prever momentos de revisão?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para corrigir desvios com base em evidências de progresso', TRUE),
(@questao_instalada_id, 'Para alterar os objetivos diariamente sem justificativa', FALSE),
(@questao_instalada_id, 'Para evitar qualquer documentação', FALSE),
(@questao_instalada_id, 'Para garantir que todas as tarefas durem o mesmo tempo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual é a função de um critério de aceitação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Estabelecer o nome da equipe', FALSE),
(@questao_instalada_id, 'Definir condições observáveis para considerar uma entrega adequada', TRUE),
(@questao_instalada_id, 'Descrever exclusivamente a aparência da capa', FALSE),
(@questao_instalada_id, 'Registrar o histórico escolar dos autores', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Qual exemplo apresenta um indicador mensurável para o projeto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Interface muito moderna', FALSE),
(@questao_instalada_id, 'Sistema intuitivo para todos sem teste', FALSE),
(@questao_instalada_id, 'Percentual de requisitos validados pelo cliente', TRUE),
(@questao_instalada_id, 'Qualidade excelente sem definição', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Em pesquisa aplicada, o que se busca prioritariamente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de métodos científicos', FALSE),
(@questao_instalada_id, 'Repetir conclusões sem investigar o contexto', FALSE),
(@questao_instalada_id, 'Priorizar apenas teorias sem relação com o problema', FALSE),
(@questao_instalada_id, 'Produzir conhecimento orientado à solução de um problema prático', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Como deve ser tratada uma alteração solicitada pelo cliente após a definição do escopo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Avaliar impacto em prazo, esforço e requisitos antes de aprovar', TRUE),
(@questao_instalada_id, 'Aceitar automaticamente sem registrar a mudança', FALSE),
(@questao_instalada_id, 'Ignorar a solicitação sem análise', FALSE),
(@questao_instalada_id, 'Excluir as decisões anteriores do histórico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc_id, 'Por que um TCC de desenvolvimento deve considerar aspectos éticos na coleta de dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para substituir as medidas de segurança por anonimato informal', FALSE),
(@questao_instalada_id, 'Para proteger participantes e tratar informações de forma responsável', TRUE),
(@questao_instalada_id, 'Para permitir divulgação irrestrita de dados pessoais', FALSE),
(@questao_instalada_id, 'Para dispensar consentimento quando conveniente', FALSE);

-- Origem: seeds/modulo_2/questoes_programacao_aplicativos_mobile_1_dificil.sql

SET @quiz_mobile1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em Flutter, por que verificar mounted após uma operação assíncrona antes de usar setState?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para acelerar a velocidade do Wi-Fi.', FALSE),
(@questao_instalada_id, 'Para evitar atualizar um State que já foi removido da árvore.', TRUE),
(@questao_instalada_id, 'Para impedir a criação de Futures.', FALSE),
(@questao_instalada_id, 'Para desativar a navegação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Uma tela chama uma API e recebe dados depois que o usuário saiu dela. Qual abordagem é segura?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verificar se o State continua montado antes de atualizá-lo.', TRUE),
(@questao_instalada_id, 'Chamar setState independentemente do ciclo de vida.', FALSE),
(@questao_instalada_id, 'Recriar o banco de dados ao receber a resposta.', FALSE),
(@questao_instalada_id, 'Forçar o retorno à tela anterior sem avaliar o contexto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual risco existe ao colocar uma chave secreta de API diretamente no código do aplicativo distribuído?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ela se torna automaticamente inacessível a qualquer pessoa.', FALSE),
(@questao_instalada_id, 'Ela impede todas as requisições HTTP.', FALSE),
(@questao_instalada_id, 'Ela substitui a autenticação do servidor.', FALSE),
(@questao_instalada_id, 'Ela pode ser extraída do pacote e utilizada indevidamente.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual estratégia é adequada para guardar um token sensível no dispositivo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Salvar em texto puro em um arquivo público.', FALSE),
(@questao_instalada_id, 'Exibir o token na interface para facilitar suporte.', FALSE),
(@questao_instalada_id, 'Usar armazenamento seguro apropriado à plataforma, conforme o modelo de ameaça.', TRUE),
(@questao_instalada_id, 'Colocar o token no nome do aplicativo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Uma lista remota pode retornar milhares de itens. Qual solução reduz tráfego e custo de renderização?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Transferir toda a base a cada toque.', FALSE),
(@questao_instalada_id, 'Usar paginação ou carregamento incremental.', TRUE),
(@questao_instalada_id, 'Duplicar cada item na interface.', FALSE),
(@questao_instalada_id, 'Desabilitar qualquer indicador de carregamento.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Como evitar que um botão envie várias requisições idênticas enquanto a primeira está pendente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Controlar o estado da operação e desabilitar temporariamente o envio.', TRUE),
(@questao_instalada_id, 'Aumentar a frequência de toques.', FALSE),
(@questao_instalada_id, 'Criar uma requisição para cada reconstrução da tela.', FALSE),
(@questao_instalada_id, 'Remover qualquer feedback visual.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em um formulário, qual prática previne inconsistências entre validação local e servidor?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confiar somente no teclado do celular.', FALSE),
(@questao_instalada_id, 'Dispensar a validação no servidor se houver máscara.', FALSE),
(@questao_instalada_id, 'Aceitar qualquer valor quando houver internet.', FALSE),
(@questao_instalada_id, 'Validar na interface para orientar e validar novamente no servidor para garantir as regras.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Por que usar chaves estáveis em itens de uma lista de widgets com estado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para criptografar automaticamente cada item.', FALSE),
(@questao_instalada_id, 'Para eliminar todas as reconstruções da tela.', FALSE),
(@questao_instalada_id, 'Para ajudar o framework a preservar a identidade correta quando itens mudam de posição.', TRUE),
(@questao_instalada_id, 'Para tornar os elementos invisíveis.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em uma arquitetura com camadas, onde normalmente concentrar o acesso a dados remotos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dentro de cada componente visual duplicando requisições.', FALSE),
(@questao_instalada_id, 'Em serviços ou repositórios separados da apresentação.', TRUE),
(@questao_instalada_id, 'Exclusivamente no arquivo de ícones.', FALSE),
(@questao_instalada_id, 'No tema de cores da aplicação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Um aplicativo precisa funcionar temporariamente sem internet. Qual estratégia é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter dados locais relevantes e definir sincronização quando a conexão voltar.', TRUE),
(@questao_instalada_id, 'Exigir conexão contínua para visualizar qualquer dado já disponível.', FALSE),
(@questao_instalada_id, 'Excluir o cache a cada falha de rede.', FALSE),
(@questao_instalada_id, 'Armazenar somente o último erro de HTTP.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual problema surge quando duas alterações offline do mesmo registro são sincronizadas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma garantia de que ambas terão sempre o mesmo valor.', FALSE),
(@questao_instalada_id, 'Uma atualização automática do sistema operacional.', FALSE),
(@questao_instalada_id, 'A impossibilidade de utilizar banco local.', FALSE),
(@questao_instalada_id, 'Um conflito que exige regra explícita de resolução.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual prática evita expor dados pessoais em logs de produção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar senhas para facilitar depuração.', FALSE),
(@questao_instalada_id, 'Incluir tokens completos em mensagens de erro.', FALSE),
(@questao_instalada_id, 'Redigir ou omitir informações sensíveis e limitar o registro ao necessário.', TRUE),
(@questao_instalada_id, 'Publicar logs em um repositório aberto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a vantagem de testes de widget no Flutter?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que qualquer servidor externo esteja sempre disponível.', FALSE),
(@questao_instalada_id, 'Verificar comportamento e renderização de componentes em ambiente de teste.', TRUE),
(@questao_instalada_id, 'Substituir toda validação de segurança.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de testes em dispositivos reais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Um aplicativo usa vários tamanhos de tela e fontes ampliadas. Qual decisão favorece acessibilidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir adaptação do layout e respeitar escalonamento de texto.', TRUE),
(@questao_instalada_id, 'Fixar alturas mínimas para cortar textos maiores.', FALSE),
(@questao_instalada_id, 'Desabilitar leitores de tela.', FALSE),
(@questao_instalada_id, 'Converter todo texto em imagem sem descrição.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é o risco de executar trabalho computacional pesado na thread principal da interface?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Melhorar obrigatoriamente a taxa de quadros.', FALSE),
(@questao_instalada_id, 'Garantir menor uso de bateria em todos os casos.', FALSE),
(@questao_instalada_id, 'Impedir qualquer consumo de memória.', FALSE),
(@questao_instalada_id, 'Provocar travamentos e perda de fluidez durante a interação.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Como reduzir bloqueios da interface causados por processamento intenso em Flutter?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar laços pesados dentro de build.', FALSE),
(@questao_instalada_id, 'Aumentar a quantidade de setState por segundo.', FALSE),
(@questao_instalada_id, 'Transferir trabalho adequado para um isolate ou estratégia equivalente fora da execução da UI.', TRUE),
(@questao_instalada_id, 'Recriar todos os widgets continuamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em navegação mobile, qual cuidado é importante ao retornar de uma tela de edição com alterações não salvas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descartar sempre as alterações sem aviso.', FALSE),
(@questao_instalada_id, 'Avaliar se deve avisar sobre possível perda de dados antes de sair.', TRUE),
(@questao_instalada_id, 'Enviar os dados sem consentimento.', FALSE),
(@questao_instalada_id, 'Desativar permanentemente a navegação de retorno.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a melhor abordagem para tratar estados de uma consulta assíncrona na interface?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Representar explicitamente carregamento, sucesso, vazio e erro conforme o caso.', TRUE),
(@questao_instalada_id, 'Exibir a mesma mensagem de sucesso para qualquer resposta.', FALSE),
(@questao_instalada_id, 'Ocultar falhas e manter carregamento infinito.', FALSE),
(@questao_instalada_id, 'Tratar uma lista vazia como exceção obrigatória.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual medida contribui para proteger a comunicação entre aplicativo e API?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Enviar credenciais em HTTP sem criptografia.', FALSE),
(@questao_instalada_id, 'Desativar verificações de certificados em produção.', FALSE),
(@questao_instalada_id, 'Colocar senhas na URL da requisição.', FALSE),
(@questao_instalada_id, 'Usar HTTPS com validação adequada de certificados.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Um aplicativo permite excluir uma conta e seus dados. Qual é a boa prática de UX e segurança?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir dados de qualquer usuário apenas pelo ID informado.', FALSE),
(@questao_instalada_id, 'Ocultar as consequências da ação.', FALSE),
(@questao_instalada_id, 'Solicitar confirmação clara para ação destrutiva e executar exclusão autorizada no servidor.', TRUE),
(@questao_instalada_id, 'Considerar a exclusão concluída antes da resposta do servidor.', FALSE);

-- Origem: seeds/modulo_2/questoes_programacao_aplicativos_mobile_1_facil.sql

SET @quiz_mobile1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a finalidade principal de um aplicativo mobile?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o hardware do smartphone.', FALSE),
(@questao_instalada_id, 'Executar funcionalidades em dispositivos móveis.', TRUE),
(@questao_instalada_id, 'Impedir o uso de conexões sem fio.', FALSE),
(@questao_instalada_id, 'Funcionar exclusivamente em computadores de mesa.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em Flutter, qual linguagem é usada para escrever a aplicação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dart.', TRUE),
(@questao_instalada_id, 'JavaScript obrigatoriamente.', FALSE),
(@questao_instalada_id, 'SQL.', FALSE),
(@questao_instalada_id, 'HTML exclusivamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que é uma interface de usuário (UI)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O endereço físico do servidor.', FALSE),
(@questao_instalada_id, 'O sistema de arquivos interno do processador.', FALSE),
(@questao_instalada_id, 'O protocolo de comunicação do roteador.', FALSE),
(@questao_instalada_id, 'O conjunto de elementos com que a pessoa interage.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual componente de um celular permite detectar toques na tela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alto-falante.', FALSE),
(@questao_instalada_id, 'Bateria.', FALSE),
(@questao_instalada_id, 'Tela sensível ao toque.', TRUE),
(@questao_instalada_id, 'Antena de rádio FM.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Para que serve um botão em uma interface mobile?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar permanentemente todos os dados.', FALSE),
(@questao_instalada_id, 'Acionar uma ação definida pela aplicação.', TRUE),
(@questao_instalada_id, 'Compilar o aplicativo automaticamente.', FALSE),
(@questao_instalada_id, 'Substituir o sistema operacional.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a função de um campo de texto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Receber dados digitados pelo usuário.', TRUE),
(@questao_instalada_id, 'Exibir apenas vídeos.', FALSE),
(@questao_instalada_id, 'Conectar o aparelho à rede elétrica.', FALSE),
(@questao_instalada_id, 'Instalar dependências do projeto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que significa responsividade em interfaces?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a velocidade do processador.', FALSE),
(@questao_instalada_id, 'Impedir mudanças na orientação do dispositivo.', FALSE),
(@questao_instalada_id, 'Executar apenas sem internet.', FALSE),
(@questao_instalada_id, 'Adaptar a apresentação a diferentes tamanhos de tela.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual plataforma é um sistema operacional mobile?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'MySQL.', FALSE),
(@questao_instalada_id, 'Git.', FALSE),
(@questao_instalada_id, 'Android.', TRUE),
(@questao_instalada_id, 'Nginx.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é o papel de um emulador durante o desenvolvimento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Publicar automaticamente na loja.', FALSE),
(@questao_instalada_id, 'Simular um dispositivo para executar e testar o aplicativo.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de testes.', FALSE),
(@questao_instalada_id, 'Criar contas de usuários reais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em Flutter, o que é um widget?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um elemento usado para compor a interface e seu comportamento.', TRUE),
(@questao_instalada_id, 'Uma tabela obrigatória do banco de dados.', FALSE),
(@questao_instalada_id, 'Um protocolo de rede sem fio.', FALSE),
(@questao_instalada_id, 'Um arquivo de instalação do Android.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Para que serve a navegação entre telas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar a frequência do processador.', FALSE),
(@questao_instalada_id, 'Trocar o sistema operacional do aparelho.', FALSE),
(@questao_instalada_id, 'Impedir o uso de formulários.', FALSE),
(@questao_instalada_id, 'Permitir a passagem entre diferentes partes do aplicativo.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que é um aplicativo nativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um site que nunca utiliza internet.', FALSE),
(@questao_instalada_id, 'Um programa que só funciona em servidores.', FALSE),
(@questao_instalada_id, 'Um aplicativo desenvolvido para uma plataforma específica com suas tecnologias.', TRUE),
(@questao_instalada_id, 'Um aplicativo sem interface gráfica.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual recurso é apropriado para mostrar uma imagem no aplicativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma instrução SQL DELETE.', FALSE),
(@questao_instalada_id, 'Um componente de imagem.', TRUE),
(@questao_instalada_id, 'Um arquivo de log.', FALSE),
(@questao_instalada_id, 'Uma chave estrangeira.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a função de um ícone de navegação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Representar visualmente uma ação ou destino.', TRUE),
(@questao_instalada_id, 'Garantir criptografia dos dados por si só.', FALSE),
(@questao_instalada_id, 'Aumentar o armazenamento do aparelho.', FALSE),
(@questao_instalada_id, 'Substituir os textos de acessibilidade obrigatoriamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que é um formulário mobile?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um tipo de bateria recarregável.', FALSE),
(@questao_instalada_id, 'Uma versão do sistema operacional.', FALSE),
(@questao_instalada_id, 'Uma linguagem de consulta de dados.', FALSE),
(@questao_instalada_id, 'Um conjunto de campos para coletar informações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Por que testar um aplicativo em telas diferentes?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para garantir que todos os celulares tenham a mesma resolução.', FALSE),
(@questao_instalada_id, 'Para dispensar validação de entradas.', FALSE),
(@questao_instalada_id, 'Para verificar legibilidade e funcionamento em diferentes dimensões.', TRUE),
(@questao_instalada_id, 'Para remover a necessidade de atualização.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual recurso do smartphone informa a posição geográfica, quando autorizado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Microfone exclusivamente.', FALSE),
(@questao_instalada_id, 'Serviço de localização.', TRUE),
(@questao_instalada_id, 'Controle de brilho.', FALSE),
(@questao_instalada_id, 'Vibração.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a finalidade de uma mensagem de erro clara?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Explicar o problema e orientar a correção.', TRUE),
(@questao_instalada_id, 'Ocultar a falha do usuário.', FALSE),
(@questao_instalada_id, 'Apagar automaticamente os dados.', FALSE),
(@questao_instalada_id, 'Encerrar obrigatoriamente o aplicativo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que significa instalar uma dependência no projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desinstalar o compilador.', FALSE),
(@questao_instalada_id, 'Excluir o código-fonte.', FALSE),
(@questao_instalada_id, 'Bloquear o acesso ao repositório.', FALSE),
(@questao_instalada_id, 'Adicionar uma biblioteca ou pacote necessário.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual prática melhora a acessibilidade de um botão?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Depender apenas de cor para explicar sua função.', FALSE),
(@questao_instalada_id, 'Tornar o texto ilegível.', FALSE),
(@questao_instalada_id, 'Usar rótulo compreensível e área de toque adequada.', TRUE),
(@questao_instalada_id, 'Diminuir a área de toque ao mínimo.', FALSE);

-- Origem: seeds/modulo_2/questoes_programacao_aplicativos_mobile_1_medio.sql

SET @quiz_mobile1_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile I'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Ao criar uma tela Flutter, qual é a finalidade do método build?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Gerar diretamente uma tabela MySQL.', FALSE),
(@questao_instalada_id, 'Descrever a árvore de widgets exibida pela interface.', TRUE),
(@questao_instalada_id, 'Assinar o aplicativo na loja.', FALSE),
(@questao_instalada_id, 'Alterar o firmware do dispositivo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a diferença fundamental entre StatelessWidget e StatefulWidget?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'StatefulWidget mantém estado mutável associado à sua instância; StatelessWidget não.', TRUE),
(@questao_instalada_id, 'StatelessWidget acessa somente a internet; StatefulWidget nunca acessa.', FALSE),
(@questao_instalada_id, 'StatelessWidget é exclusivo do Android; StatefulWidget é exclusivo do iOS.', FALSE),
(@questao_instalada_id, 'Ambos são bancos de dados embarcados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em Flutter, quando setState é chamado corretamente em um State ativo, o que acontece?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O aplicativo é publicado automaticamente.', FALSE),
(@questao_instalada_id, 'Todos os dados são enviados a um servidor.', FALSE),
(@questao_instalada_id, 'A memória do dispositivo é formatada.', FALSE),
(@questao_instalada_id, 'O framework agenda a reconstrução da interface associada ao estado.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual widget organiza filhos verticalmente no Flutter?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Row.', FALSE),
(@questao_instalada_id, 'Stack obrigatoriamente.', FALSE),
(@questao_instalada_id, 'Column.', TRUE),
(@questao_instalada_id, 'IconButton.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual widget organiza filhos horizontalmente no Flutter?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Column.', FALSE),
(@questao_instalada_id, 'Row.', TRUE),
(@questao_instalada_id, 'TextField.', FALSE),
(@questao_instalada_id, 'Scaffold obrigatoriamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Em uma lista extensa de itens, qual abordagem tende a ser mais eficiente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Construir itens sob demanda com ListView.builder.', TRUE),
(@questao_instalada_id, 'Criar todas as telas em um único Text.', FALSE),
(@questao_instalada_id, 'Usar um botão por pixel.', FALSE),
(@questao_instalada_id, 'Renderizar todos os itens como uma única imagem estática.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é o papel do Navigator no Flutter?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar consultas SQL automaticamente.', FALSE),
(@questao_instalada_id, 'Gerenciar exclusivamente permissões do Android.', FALSE),
(@questao_instalada_id, 'Compilar pacotes Dart em arquivos de áudio.', FALSE),
(@questao_instalada_id, 'Gerenciar a pilha de rotas e transições entre telas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Para validar um campo obrigatório antes de enviar um formulário, o que fazer?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aceitar sempre uma string vazia.', FALSE),
(@questao_instalada_id, 'Salvar primeiro e ignorar erros.', FALSE),
(@questao_instalada_id, 'Verificar se o valor atende às regras e informar erros ao usuário.', TRUE),
(@questao_instalada_id, 'Remover o campo da interface.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Por que separar widgets em componentes reutilizáveis?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para eliminar a necessidade de nomes de variáveis.', FALSE),
(@questao_instalada_id, 'Para reduzir duplicação e facilitar manutenção e testes.', TRUE),
(@questao_instalada_id, 'Para tornar impossível a navegação.', FALSE),
(@questao_instalada_id, 'Para impedir atualizações de layout.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a finalidade de um controller associado a um TextField?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ler e controlar o texto do campo.', TRUE),
(@questao_instalada_id, 'Conectar automaticamente ao banco remoto.', FALSE),
(@questao_instalada_id, 'Alterar permissões do sistema operacional.', FALSE),
(@questao_instalada_id, 'Criar um emulador Android.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Quando um widget StatefulWidget é removido permanentemente da árvore, onde liberar recursos de seu State?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'No método build obrigatoriamente.', FALSE),
(@questao_instalada_id, 'Em uma variável global sem controle.', FALSE),
(@questao_instalada_id, 'Na configuração do roteador.', FALSE),
(@questao_instalada_id, 'No método dispose.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a função de um Future em Dart?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Representar somente um inteiro constante.', FALSE),
(@questao_instalada_id, 'Descrever exclusivamente uma cor.', FALSE),
(@questao_instalada_id, 'Representar o resultado ou erro de uma operação assíncrona.', TRUE),
(@questao_instalada_id, 'Substituir todos os widgets de layout.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Por que usar async e await ao buscar dados remotos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para garantir que a rede nunca falhe.', FALSE),
(@questao_instalada_id, 'Para escrever o fluxo assíncrono de forma legível sem bloquear a espera como uma operação síncrona.', TRUE),
(@questao_instalada_id, 'Para dispensar tratamento de exceções.', FALSE),
(@questao_instalada_id, 'Para transformar HTTP em SQL.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que significa estado de carregamento em uma tela?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A interface informa que uma operação ainda está em andamento.', TRUE),
(@questao_instalada_id, 'O aplicativo foi necessariamente encerrado.', FALSE),
(@questao_instalada_id, 'A resposta do servidor sempre falhou.', FALSE),
(@questao_instalada_id, 'O dispositivo perdeu permanentemente a conexão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Ao consumir uma API HTTP, qual formato é frequentemente usado para troca de dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PNG exclusivamente.', FALSE),
(@questao_instalada_id, 'MP3 obrigatoriamente.', FALSE),
(@questao_instalada_id, 'PDF como único formato possível.', FALSE),
(@questao_instalada_id, 'JSON.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'O que um código HTTP 404 normalmente indica?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A requisição foi concluída com sucesso.', FALSE),
(@questao_instalada_id, 'O servidor exige sempre reinicialização.', FALSE),
(@questao_instalada_id, 'O recurso solicitado não foi encontrado.', TRUE),
(@questao_instalada_id, 'O aplicativo foi instalado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a principal razão para solicitar permissões apenas quando necessárias?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir a pessoa de revogar permissões.', FALSE),
(@questao_instalada_id, 'Respeitar a privacidade e reduzir acesso desnecessário a recursos.', TRUE),
(@questao_instalada_id, 'Garantir que o app nunca precise de rede.', FALSE),
(@questao_instalada_id, 'Evitar qualquer atualização de sistema.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Como lidar adequadamente com uma requisição que falhou por falta de conexão?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exibir feedback e oferecer nova tentativa quando apropriado.', TRUE),
(@questao_instalada_id, 'Mostrar sucesso sem dados.', FALSE),
(@questao_instalada_id, 'Repetir infinitamente sem informar o usuário.', FALSE),
(@questao_instalada_id, 'Apagar todos os registros locais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é a finalidade do pubspec.yaml em um projeto Flutter?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar exclusivamente registros de acesso dos usuários.', FALSE),
(@questao_instalada_id, 'Substituir o código Dart da aplicação.', FALSE),
(@questao_instalada_id, 'Definir tabelas SQL obrigatórias.', FALSE),
(@questao_instalada_id, 'Declarar dependências, recursos e metadados do projeto.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile1_id, 'Qual é o benefício de usar Git durante o desenvolvimento mobile?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir ausência absoluta de defeitos.', FALSE),
(@questao_instalada_id, 'Executar o aplicativo sem compilação.', FALSE),
(@questao_instalada_id, 'Registrar versões e facilitar colaboração e recuperação de mudanças.', TRUE),
(@questao_instalada_id, 'Substituir todos os testes de interface.', FALSE);

-- Origem: seeds/modulo_2/questoes_programacao_web2_dificil.sql

SET @quiz_web2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em um formulário, qual risco surge ao inserir diretamente texto não confiável com innerHTML?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Perda do atributo lang da página', FALSE),
(@questao_instalada_id, 'Execução de HTML ou scripts maliciosos (XSS)', TRUE),
(@questao_instalada_id, 'Bloqueio obrigatório de todos os cookies', FALSE),
(@questao_instalada_id, 'Conversão automática do texto em número', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual abordagem evita que uma busca antiga sobrescreva o resultado de uma busca mais recente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cancelar ou identificar requisições obsoletas antes de atualizar a interface', TRUE),
(@questao_instalada_id, 'Desabilitar todas as Promises', FALSE),
(@questao_instalada_id, 'Remover o atributo id do campo de busca', FALSE),
(@questao_instalada_id, 'Executar as buscas somente com POST', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em JavaScript, qual será o valor de typeof null?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '"boolean"', FALSE),
(@questao_instalada_id, '"null"', FALSE),
(@questao_instalada_id, '"object"', TRUE),
(@questao_instalada_id, '"undefined"', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual será a saída de [1, 2, 3].reduce((acc, n) => acc + n, 0)?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '123', FALSE),
(@questao_instalada_id, '0', FALSE),
(@questao_instalada_id, '6', TRUE),
(@questao_instalada_id, '3', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é o resultado de [...new Set([1, 1, 2, 3, 3])]?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '[1, 1, 2, 3, 3]', FALSE),
(@questao_instalada_id, '[1, 3]', FALSE),
(@questao_instalada_id, '[1, 2, 3]', TRUE),
(@questao_instalada_id, '[2, 3]', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em uma função de evento, o que representa event.currentTarget?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O documento HTML completo', FALSE),
(@questao_instalada_id, 'Sempre o elemento mais interno clicado', FALSE),
(@questao_instalada_id, 'O elemento que receberá foco após o evento', FALSE),
(@questao_instalada_id, 'O elemento em que o ouvinte atual foi registrado', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual problema pode ocorrer quando se adiciona o mesmo ouvinte repetidamente com funções anônimas diferentes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O JavaScript passa a ignorar todos os cliques', FALSE),
(@questao_instalada_id, 'O CSS deixa de ser aplicado', FALSE),
(@questao_instalada_id, 'O navegador remove automaticamente o elemento', FALSE),
(@questao_instalada_id, 'A mesma ação pode ser executada várias vezes por evento', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é o resultado de Boolean([]) em JavaScript?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'true', TRUE),
(@questao_instalada_id, 'undefined', FALSE),
(@questao_instalada_id, 'false', FALSE),
(@questao_instalada_id, 'null', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual será a saída de console.log(0 ?? 10)?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '10', FALSE),
(@questao_instalada_id, 'null', FALSE),
(@questao_instalada_id, 'undefined', FALSE),
(@questao_instalada_id, '0', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual será a saída de console.log(0 || 10)?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'false', FALSE),
(@questao_instalada_id, 'null', FALSE),
(@questao_instalada_id, '10', TRUE),
(@questao_instalada_id, '0', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual prática é apropriada ao renderizar texto recebido de uma API em um elemento HTML?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Atribuir o texto a textContent', TRUE),
(@questao_instalada_id, 'Concatenar o texto em innerHTML sem sanitização', FALSE),
(@questao_instalada_id, 'Inserir o texto como código JavaScript', FALSE),
(@questao_instalada_id, 'Executar o texto com eval()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é a consequência de usar await fetch(url) sem verificar response.ok?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O navegador bloqueia qualquer redirecionamento', FALSE),
(@questao_instalada_id, 'Todas as respostas 404 se tornam 200', FALSE),
(@questao_instalada_id, 'Respostas HTTP como 404 podem não gerar rejeição automática', TRUE),
(@questao_instalada_id, 'O corpo da resposta é convertido automaticamente em JSON', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'O que ocorre ao executar const copia = {...original} em um objeto com objetos aninhados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O objeto original é apagado', FALSE),
(@questao_instalada_id, 'Todos os objetos internos são clonados profundamente', FALSE),
(@questao_instalada_id, 'É criada uma cópia superficial; objetos internos continuam compartilhados', TRUE),
(@questao_instalada_id, 'A cópia torna-se imutável automaticamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual valor resulta de [10, 20, 30].slice(1, 2)?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '[10, 20]', FALSE),
(@questao_instalada_id, '[20]', TRUE),
(@questao_instalada_id, '[20, 30]', FALSE),
(@questao_instalada_id, '[30]', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual será o resultado de ''5'' + 2 em JavaScript?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'NaN', FALSE),
(@questao_instalada_id, '"52"', TRUE),
(@questao_instalada_id, '7', FALSE),
(@questao_instalada_id, 'undefined', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual será o resultado de Number(''5'') + 2?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'undefined', FALSE),
(@questao_instalada_id, '7', TRUE),
(@questao_instalada_id, '"52"', FALSE),
(@questao_instalada_id, 'NaN', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual recurso permite interromper uma requisição fetch em andamento?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'ResizeObserver', FALSE),
(@questao_instalada_id, 'IntersectionObserver', FALSE),
(@questao_instalada_id, 'AbortController', TRUE),
(@questao_instalada_id, 'MutationObserver', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é a vantagem de usar debounce em uma busca disparada pela digitação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reduz chamadas ao esperar uma pausa curta na digitação', TRUE),
(@questao_instalada_id, 'Converte automaticamente GET em POST', FALSE),
(@questao_instalada_id, 'Garante que todas as teclas gerem uma requisição imediata', FALSE),
(@questao_instalada_id, 'Elimina a necessidade de tratar erros de rede', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em CSS, qual seletor tem maior especificidade entre os apresentados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'section', FALSE),
(@questao_instalada_id, '*', FALSE),
(@questao_instalada_id, '#painel', TRUE),
(@questao_instalada_id, '.painel', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual prática ajuda a prevenir falhas de acessibilidade em botões que exibem apenas um ícone?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover a possibilidade de foco por teclado', FALSE),
(@questao_instalada_id, 'Usar uma div sem papel semântico', FALSE),
(@questao_instalada_id, 'Fornecer um nome acessível, como aria-label', TRUE),
(@questao_instalada_id, 'Esconder o botão de leitores de tela', FALSE);

-- Origem: seeds/modulo_2/questoes_programacao_web2_facil.sql

SET @quiz_web2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual linguagem é utilizada para adicionar interatividade a uma página web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SQL', FALSE),
(@questao_instalada_id, 'HTML', FALSE),
(@questao_instalada_id, 'JavaScript', TRUE),
(@questao_instalada_id, 'CSS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual objeto representa o documento HTML no navegador?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'localStorage', FALSE),
(@questao_instalada_id, 'navigator', FALSE),
(@questao_instalada_id, 'document', TRUE),
(@questao_instalada_id, 'console', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método seleciona um elemento pelo seu identificador (id)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'document.getElementsByClassName()', FALSE),
(@questao_instalada_id, 'document.querySelectorAll(''p'')', FALSE),
(@questao_instalada_id, 'document.createElement()', FALSE),
(@questao_instalada_id, 'document.getElementById()', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual evento é disparado quando o usuário clica em um botão?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'load', FALSE),
(@questao_instalada_id, 'click', TRUE),
(@questao_instalada_id, 'scroll', FALSE),
(@questao_instalada_id, 'resize', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual propriedade altera o conteúdo textual de um elemento sem interpretar HTML?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'style', FALSE),
(@questao_instalada_id, 'innerHTML', FALSE),
(@questao_instalada_id, 'textContent', TRUE),
(@questao_instalada_id, 'className', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual palavra-chave declara uma variável que pode receber outro valor?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'return', FALSE),
(@questao_instalada_id, 'import', FALSE),
(@questao_instalada_id, 'const', FALSE),
(@questao_instalada_id, 'let', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual operador compara valor e tipo em JavaScript?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '=', FALSE),
(@questao_instalada_id, '!=', FALSE),
(@questao_instalada_id, '===', TRUE),
(@questao_instalada_id, '==', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método exibe uma mensagem no console do navegador?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'alert()', FALSE),
(@questao_instalada_id, 'prompt()', FALSE),
(@questao_instalada_id, 'console.log()', TRUE),
(@questao_instalada_id, 'document.write()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual tipo de dado representa verdadeiro ou falso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'undefined', FALSE),
(@questao_instalada_id, 'string', FALSE),
(@questao_instalada_id, 'number', FALSE),
(@questao_instalada_id, 'boolean', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual estrutura executa um bloco apenas quando uma condição é verdadeira?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'if', TRUE),
(@questao_instalada_id, 'import', FALSE),
(@questao_instalada_id, 'for', FALSE),
(@questao_instalada_id, 'function', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método transforma uma string JSON válida em objeto JavaScript?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'JSON.stringify()', FALSE),
(@questao_instalada_id, 'Object.keys()', FALSE),
(@questao_instalada_id, 'JSON.parse()', TRUE),
(@questao_instalada_id, 'Array.from()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método transforma um objeto JavaScript em texto JSON?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'encodeURI()', FALSE),
(@questao_instalada_id, 'JSON.parse()', FALSE),
(@questao_instalada_id, 'JSON.stringify()', TRUE),
(@questao_instalada_id, 'parseInt()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual API do navegador permite armazenar pares chave-valor que persistem após fechar a aba?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'console', FALSE),
(@questao_instalada_id, 'history', FALSE),
(@questao_instalada_id, 'sessionStorage', FALSE),
(@questao_instalada_id, 'localStorage', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual propriedade CSS permite organizar elementos em linhas e colunas com Grid?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'position: static', FALSE),
(@questao_instalada_id, 'display: inline', FALSE),
(@questao_instalada_id, 'display: grid', TRUE),
(@questao_instalada_id, 'visibility: hidden', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual unidade CSS é relativa ao tamanho da fonte do elemento raiz?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'px', FALSE),
(@questao_instalada_id, 'cm', FALSE),
(@questao_instalada_id, 'vh', FALSE),
(@questao_instalada_id, 'rem', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual atributo de um campo de formulário indica que seu preenchimento é obrigatório?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'hidden', FALSE),
(@questao_instalada_id, 'readonly', FALSE),
(@questao_instalada_id, 'required', TRUE),
(@questao_instalada_id, 'disabled', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método registra um ouvinte de eventos em um elemento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'setAttribute()', FALSE),
(@questao_instalada_id, 'remove()', FALSE),
(@questao_instalada_id, 'addEventListener()', TRUE),
(@questao_instalada_id, 'appendChild()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual função nativa realiza uma requisição HTTP e retorna uma Promise?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'setTimeout()', FALSE),
(@questao_instalada_id, 'parseFloat()', FALSE),
(@questao_instalada_id, 'confirm()', FALSE),
(@questao_instalada_id, 'fetch()', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método de array cria um novo array a partir da transformação de cada item?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'shift()', FALSE),
(@questao_instalada_id, 'push()', FALSE),
(@questao_instalada_id, 'pop()', FALSE),
(@questao_instalada_id, 'map()', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual elemento HTML associa uma legenda a um campo por meio do atributo for?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'span', FALSE),
(@questao_instalada_id, 'div', FALSE),
(@questao_instalada_id, 'strong', FALSE),
(@questao_instalada_id, 'label', TRUE);

-- Origem: seeds/modulo_2/questoes_programacao_web2_medio.sql

SET @quiz_web2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web II'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é o efeito de event.preventDefault() no envio de um formulário?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apaga todos os campos do formulário', FALSE),
(@questao_instalada_id, 'Envia a requisição duas vezes', FALSE),
(@questao_instalada_id, 'Impede a ação padrão do navegador', TRUE),
(@questao_instalada_id, 'Remove os ouvintes de eventos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual seletor CSS identifica um elemento com id igual a menu?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '.menu', FALSE),
(@questao_instalada_id, 'menu', FALSE),
(@questao_instalada_id, '#menu', TRUE),
(@questao_instalada_id, '*menu', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é o resultado de [1, 2, 3].filter(n => n > 1)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '[true, true]', FALSE),
(@questao_instalada_id, '[2, 3]', TRUE),
(@questao_instalada_id, '[1, 2, 3]', FALSE),
(@questao_instalada_id, '[1]', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método adiciona um novo elemento ao final de um nó pai no DOM?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'appendChild()', TRUE),
(@questao_instalada_id, 'cloneNode(false)', FALSE),
(@questao_instalada_id, 'removeChild()', FALSE),
(@questao_instalada_id, 'getAttribute()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Para que serve o atributo alt em uma imagem HTML?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar o formato do arquivo', FALSE),
(@questao_instalada_id, 'Definir a largura obrigatória da imagem', FALSE),
(@questao_instalada_id, 'Carregar JavaScript ao clicar', FALSE),
(@questao_instalada_id, 'Fornecer texto alternativo à imagem', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em uma função async, qual expressão espera a resolução de uma Promise?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'yield', FALSE),
(@questao_instalada_id, 'break', FALSE),
(@questao_instalada_id, 'typeof', FALSE),
(@questao_instalada_id, 'await', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'O que significa o status HTTP 404 em uma resposta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Recurso solicitado não encontrado', TRUE),
(@questao_instalada_id, 'Servidor criou um novo recurso', FALSE),
(@questao_instalada_id, 'Requisição concluída com sucesso', FALSE),
(@questao_instalada_id, 'Usuário autenticado com sucesso', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual cabeçalho HTTP informa o tipo de mídia do corpo da resposta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cache-Control', FALSE),
(@questao_instalada_id, 'User-Agent', FALSE),
(@questao_instalada_id, 'Content-Type', TRUE),
(@questao_instalada_id, 'Accept-Language', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual abordagem ajuda a adaptar o layout a telas menores?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remoção do viewport', FALSE),
(@questao_instalada_id, 'Desativação de eventos', FALSE),
(@questao_instalada_id, 'Uso exclusivo de larguras fixas', FALSE),
(@questao_instalada_id, 'Media queries CSS', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é a principal diferença entre sessionStorage e localStorage?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'localStorage é apagado a cada recarregamento', FALSE),
(@questao_instalada_id, 'sessionStorage dura, em geral, até o fim da sessão da aba', TRUE),
(@questao_instalada_id, 'sessionStorage é compartilhado entre todos os domínios', FALSE),
(@questao_instalada_id, 'localStorage aceita somente números', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método de array retorna o primeiro elemento que satisfaz uma condição?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'reduce()', FALSE),
(@questao_instalada_id, 'filter()', FALSE),
(@questao_instalada_id, 'find()', TRUE),
(@questao_instalada_id, 'every()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual opção adiciona ou remove uma classe CSS sem substituir as demais classes?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'element.className = ''''', FALSE),
(@questao_instalada_id, 'element.classList.toggle()', TRUE),
(@questao_instalada_id, 'document.write()', FALSE),
(@questao_instalada_id, 'element.remove()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Por que é recomendado usar encodeURIComponent() em valores inseridos em parâmetros de URL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para criptografar o conteúdo da requisição', FALSE),
(@questao_instalada_id, 'Para converter a resposta em JSON', FALSE),
(@questao_instalada_id, 'Para codificar caracteres especiais de um componente da URL', TRUE),
(@questao_instalada_id, 'Para substituir autenticação por token', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método HTTP é normalmente utilizado para obter dados sem solicitar alteração do recurso?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PATCH', FALSE),
(@questao_instalada_id, 'DELETE', FALSE),
(@questao_instalada_id, 'POST', FALSE),
(@questao_instalada_id, 'GET', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Em fetch(), qual propriedade da Response indica se o status está na faixa de sucesso 200–299?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'redirected', FALSE),
(@questao_instalada_id, 'type', FALSE),
(@questao_instalada_id, 'bodyUsed', FALSE),
(@questao_instalada_id, 'ok', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual recurso CSS define variáveis reutilizáveis como --cor-primaria?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Keyframes', FALSE),
(@questao_instalada_id, 'Custom properties', TRUE),
(@questao_instalada_id, 'Pseudo-elementos', FALSE),
(@questao_instalada_id, 'Media types', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual sintaxe adiciona um atributo data-id="7" ao HTML para leitura via dataset?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'dataset-id="7"', FALSE),
(@questao_instalada_id, 'data-id="7"', TRUE),
(@questao_instalada_id, 'meta-id="7"', FALSE),
(@questao_instalada_id, 'id-data="7"', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual método converte uma NodeList em um array comum?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'JSON.parse()', FALSE),
(@questao_instalada_id, 'String.raw()', FALSE),
(@questao_instalada_id, 'Array.from()', TRUE),
(@questao_instalada_id, 'Object.freeze()', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual técnica evita repetir código ao responder a cliques de vários itens de uma lista?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Recarregar a página após cada clique', FALSE),
(@questao_instalada_id, 'Delegação de eventos no elemento pai', TRUE),
(@questao_instalada_id, 'Um setInterval por item', FALSE),
(@questao_instalada_id, 'Duplicar todo o HTML no JavaScript', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web2_id, 'Qual é o resultado de Promise.all() quando uma das Promises fornecidas é rejeitada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O navegador cancela todas as requisições automaticamente', FALSE),
(@questao_instalada_id, 'A Promise resultante é rejeitada', TRUE),
(@questao_instalada_id, 'A função retorna sempre um array vazio', FALSE),
(@questao_instalada_id, 'Todas as Promises passam a ser resolvidas', FALSE);

-- Origem: seeds/modulo_2/questoes_projetos_desenvolvimento_sistemas_dificil.sql

SET @quiz_pds_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma equipe concluiu 18 de 24 pontos planejados na sprint. Qual foi a proporção concluída?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '60%.', FALSE),
(@questao_instalada_id, '80%.', FALSE),
(@questao_instalada_id, '75%.', TRUE),
(@questao_instalada_id, '90%.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Um projeto possui caminho A→B→D com durações 2, 5 e 3 dias, e caminho A→C→D com 2, 4 e 3 dias. Qual é o caminho crítico?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A→B→D, com 10 dias.', TRUE),
(@questao_instalada_id, 'A→C→D, com 9 dias.', FALSE),
(@questao_instalada_id, 'A→B→D, com 7 dias.', FALSE),
(@questao_instalada_id, 'Ambos, com 12 dias.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Se uma mudança afeta a API consumida pelo front-end, qual estratégia reduz incompatibilidades?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar o endpoint sem avisar a equipe.', FALSE),
(@questao_instalada_id, 'Definir contrato de API, versionar mudanças e testar a integração.', TRUE),
(@questao_instalada_id, 'Excluir testes de contrato existentes.', FALSE),
(@questao_instalada_id, 'Publicar a alteração diretamente em produção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma funcionalidade passou nos testes unitários, mas falhou na comunicação entre serviços. Qual teste é mais indicado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Teste de integração.', TRUE),
(@questao_instalada_id, 'Teste de instalação de fontes.', FALSE),
(@questao_instalada_id, 'Teste de tipografia.', FALSE),
(@questao_instalada_id, 'Teste de contraste de cores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Ao estimar tarefas com alta incerteza, qual abordagem é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fixar uma data sem avaliar dependências.', FALSE),
(@questao_instalada_id, 'Ignorar riscos porque a equipe é experiente.', FALSE),
(@questao_instalada_id, 'Explicitar premissas, decompor trabalho e revisar estimativas com evidências.', TRUE),
(@questao_instalada_id, 'Somar sempre um dia a qualquer tarefa.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma equipe percebe que tarefas chegam a teste apenas no último dia da sprint. Qual melhoria tende a reduzir esse gargalo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar indefinidamente as tarefas iniciadas.', FALSE),
(@questao_instalada_id, 'Suspender revisões até a entrega final.', FALSE),
(@questao_instalada_id, 'Limitar trabalho em andamento e integrar/testar continuamente.', TRUE),
(@questao_instalada_id, 'Remover os critérios de aceitação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a principal vantagem de relacionar cada requisito a casos de teste?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir ausência de defeitos em produção.', FALSE),
(@questao_instalada_id, 'Identificar requisitos sem cobertura e avaliar impactos de mudanças.', TRUE),
(@questao_instalada_id, 'Substituir os testes por documentação.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de ambientes de teste.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Se o custo de corrigir uma falha cresce após a implantação, qual prática ajuda a detectá-la mais cedo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar validação de requisitos.', FALSE),
(@questao_instalada_id, 'Executar testes somente após a entrega ao cliente.', FALSE),
(@questao_instalada_id, 'Revisões e testes desde as etapas iniciais do desenvolvimento.', TRUE),
(@questao_instalada_id, 'Evitar feedback durante a implementação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma equipe adota trunk-based development. Qual prática é coerente com esse modelo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a execução de testes no merge.', FALSE),
(@questao_instalada_id, 'Manter branches isoladas por muitos meses sem integração.', FALSE),
(@questao_instalada_id, 'Integrar alterações pequenas e frequentes à linha principal com verificações automatizadas.', TRUE),
(@questao_instalada_id, 'Criar uma branch principal diferente por desenvolvedor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a função de um plano de rollback em uma implantação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir como retornar a um estado estável se a publicação falhar.', TRUE),
(@questao_instalada_id, 'Substituir o backup dos dados.', FALSE),
(@questao_instalada_id, 'Garantir que nunca haverá incidentes.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de monitoramento.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Em uma aplicação com dados pessoais, qual decisão deve ocorrer já no planejamento?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar senhas em texto simples.', FALSE),
(@questao_instalada_id, 'Publicar registros reais no repositório.', FALSE),
(@questao_instalada_id, 'Coletar todos os dados disponíveis por precaução.', FALSE),
(@questao_instalada_id, 'Definir finalidade, minimização, controle de acesso e proteção dos dados.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma dependência externa apresenta falhas frequentes. Qual ação é mais apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Assumir disponibilidade permanente.', FALSE),
(@questao_instalada_id, 'Ignorar o impacto nos requisitos.', FALSE),
(@questao_instalada_id, 'Remover o problema do relatório de riscos.', FALSE),
(@questao_instalada_id, 'Registrar o risco e planejar tratamento, como contingência e monitoramento.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Quando duas equipes implementam a mesma funcionalidade sem saber, qual falha de gestão está mais evidente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ausência de visibilidade e coordenação do trabalho.', TRUE),
(@questao_instalada_id, 'Excesso de critérios de aceitação.', FALSE),
(@questao_instalada_id, 'Uso obrigatório de banco relacional.', FALSE),
(@questao_instalada_id, 'Existência de testes automatizados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Como avaliar se uma melhoria de desempenho atingiu seu objetivo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Observar somente a aparência da interface.', FALSE),
(@questao_instalada_id, 'Comparar métricas medidas antes e depois sob condições equivalentes.', TRUE),
(@questao_instalada_id, 'Verificar quantos commits foram realizados.', FALSE),
(@questao_instalada_id, 'Contar apenas linhas de código alteradas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual situação caracteriza mudança de escopo não controlada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar uma decisão em ata.', FALSE),
(@questao_instalada_id, 'Atualizar uma dependência conforme procedimento aprovado.', FALSE),
(@questao_instalada_id, 'Corrigir um defeito previsto no plano.', FALSE),
(@questao_instalada_id, 'Adicionar funcionalidades sem análise de impacto ou aprovação pertinente.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma funcionalidade depende de autenticação e de uma API ainda não implementadas. O que deve orientar o planejamento?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ignorar a API até o teste de aceitação.', FALSE),
(@questao_instalada_id, 'Mapear dependências e sequenciar entregas ou definir contratos e simulações.', TRUE),
(@questao_instalada_id, 'Iniciar a publicação final imediatamente.', FALSE),
(@questao_instalada_id, 'Eliminar a autenticação para cumprir o prazo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Um requisito exige disponibilidade de 99,9% em 30 dias de 24 horas. Aproximadamente quanto tempo de indisponibilidade esse limite permite?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '7,2 horas.', FALSE),
(@questao_instalada_id, '43,2 minutos.', TRUE),
(@questao_instalada_id, '72 minutos.', FALSE),
(@questao_instalada_id, '4,32 minutos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Em uma revisão de segurança, identificou-se uma biblioteca vulnerável usada em produção. Qual resposta é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover os testes de segurança da pipeline.', FALSE),
(@questao_instalada_id, 'Avaliar exposição e criticidade, corrigir ou mitigar e validar a atualização.', TRUE),
(@questao_instalada_id, 'Aguardar indefinidamente sem registrar o risco.', FALSE),
(@questao_instalada_id, 'Desabilitar logs para ocultar alertas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Uma entrega tem critérios de aceitação satisfeitos, mas falha em uma verificação obrigatória de segurança. Ela está pronta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sim; falhas de segurança são sempre irrelevantes.', FALSE),
(@questao_instalada_id, 'Sim; critérios funcionais dispensam segurança.', FALSE),
(@questao_instalada_id, 'Não; o critério de conclusão deve incluir a verificação de segurança exigida.', TRUE),
(@questao_instalada_id, 'Sim; basta a aprovação de um desenvolvedor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual prática permite auditar a origem de uma alteração entregue?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar branches e commits antes da implantação.', FALSE),
(@questao_instalada_id, 'Renomear arquivos sem registrar mudanças.', FALSE),
(@questao_instalada_id, 'Compartilhar o código apenas por mensagens privadas.', FALSE),
(@questao_instalada_id, 'Relacionar issue, pull request, revisão, commit e versão publicada.', TRUE);

-- Origem: seeds/modulo_2/questoes_projetos_desenvolvimento_sistemas_facil.sql

SET @quiz_pds_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é o objetivo principal do planejamento de um projeto de software?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que nenhuma mudança ocorra.', FALSE),
(@questao_instalada_id, 'Substituir o levantamento de requisitos.', FALSE),
(@questao_instalada_id, 'Definir atividades, recursos, prazos e objetivos do projeto.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de testes.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que representa uma entrega em um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um erro encontrado no código.', FALSE),
(@questao_instalada_id, 'Uma reunião sem registro.', FALSE),
(@questao_instalada_id, 'Um resultado verificável produzido pelo trabalho.', TRUE),
(@questao_instalada_id, 'Uma senha de acesso ao repositório.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual ferramenta é usada para controlar versões de código?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Git.', TRUE),
(@questao_instalada_id, 'Navegador web.', FALSE),
(@questao_instalada_id, 'Figma.', FALSE),
(@questao_instalada_id, 'Postman.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Em um quadro Kanban, o que uma coluna geralmente representa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma permissão do sistema operacional.', FALSE),
(@questao_instalada_id, 'Um tipo de banco de dados.', FALSE),
(@questao_instalada_id, 'Uma etapa do fluxo de trabalho.', TRUE),
(@questao_instalada_id, 'Uma linguagem de programação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é um requisito funcional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A cor obrigatória do computador do desenvolvedor.', FALSE),
(@questao_instalada_id, 'O nome da pasta de instalação.', FALSE),
(@questao_instalada_id, 'O orçamento de marketing da empresa.', FALSE),
(@questao_instalada_id, 'Uma capacidade ou comportamento esperado do sistema.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a função de um cronograma?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar consultas SQL.', FALSE),
(@questao_instalada_id, 'Organizar atividades e seus períodos previstos.', TRUE),
(@questao_instalada_id, 'Desenhar automaticamente interfaces.', FALSE),
(@questao_instalada_id, 'Criptografar dados pessoais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que significa trabalhar de forma colaborativa em um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar responsabilidades e coordenar contribuições.', TRUE),
(@questao_instalada_id, 'Evitar revisões entre colegas.', FALSE),
(@questao_instalada_id, 'Editar sempre o mesmo arquivo sem comunicação.', FALSE),
(@questao_instalada_id, 'Manter as decisões apenas com uma pessoa.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é um protótipo de interface?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um serviço de hospedagem.', FALSE),
(@questao_instalada_id, 'Um relatório de desempenho do servidor.', FALSE),
(@questao_instalada_id, 'Uma representação preliminar da interação com o sistema.', TRUE),
(@questao_instalada_id, 'Uma cópia de segurança do banco.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a finalidade de uma reunião de acompanhamento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir tarefas ainda não iniciadas.', FALSE),
(@questao_instalada_id, 'Verificar progresso, impedimentos e próximos passos.', TRUE),
(@questao_instalada_id, 'Alterar senhas de todos os usuários.', FALSE),
(@questao_instalada_id, 'Substituir todos os testes automatizados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é um bug em um software?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um modelo de contrato.', FALSE),
(@questao_instalada_id, 'Uma funcionalidade obrigatória do cliente.', FALSE),
(@questao_instalada_id, 'Um defeito que provoca comportamento incorreto.', TRUE),
(@questao_instalada_id, 'Um tipo de licença de hardware.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual documento pode registrar o escopo de um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Histórico do navegador.', FALSE),
(@questao_instalada_id, 'Documento de requisitos e delimitação de entregas.', TRUE),
(@questao_instalada_id, 'Lista de fontes instaladas.', FALSE),
(@questao_instalada_id, 'Arquivo de cache do sistema.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que caracteriza uma tarefa concluída?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ter sido mencionada em uma conversa.', FALSE),
(@questao_instalada_id, 'Ter sido atribuída a alguém.', FALSE),
(@questao_instalada_id, 'Atender aos critérios de conclusão definidos pela equipe.', TRUE),
(@questao_instalada_id, 'Estar marcada como urgente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é o propósito de um repositório remoto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dispensar autenticação de usuários.', FALSE),
(@questao_instalada_id, 'Criar requisitos automaticamente.', FALSE),
(@questao_instalada_id, 'Compartilhar e armazenar versões do projeto entre colaboradores.', TRUE),
(@questao_instalada_id, 'Substituir o ambiente de execução.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a finalidade de um teste de software?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Escolher o nome do produto.', FALSE),
(@questao_instalada_id, 'Verificar comportamentos e identificar falhas.', TRUE),
(@questao_instalada_id, 'Definir salários da equipe.', FALSE),
(@questao_instalada_id, 'Garantir ausência absoluta de defeitos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que significa prazo de entrega?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quantidade de linhas de código.', FALSE),
(@questao_instalada_id, 'Número de usuários simultâneos.', FALSE),
(@questao_instalada_id, 'Data ou período acordado para concluir uma entrega.', TRUE),
(@questao_instalada_id, 'Versão do compilador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a função de um responsável por tarefa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir que colegas consultem a tarefa.', FALSE),
(@questao_instalada_id, 'Acompanhar e executar ou coordenar sua realização.', TRUE),
(@questao_instalada_id, 'Aprovar sozinho qualquer mudança de escopo.', FALSE),
(@questao_instalada_id, 'Eliminar o registro de progresso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é uma história de usuário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrição breve de uma necessidade sob a perspectiva do usuário.', TRUE),
(@questao_instalada_id, 'Um registro de acesso ao servidor.', FALSE),
(@questao_instalada_id, 'Uma sequência de comandos SQL.', FALSE),
(@questao_instalada_id, 'Uma lista de bibliotecas instaladas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é um exemplo de requisito não funcional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O administrador pode excluir uma conta.', FALSE),
(@questao_instalada_id, 'O usuário pode cadastrar um produto.', FALSE),
(@questao_instalada_id, 'O aluno pode responder a um quiz.', FALSE),
(@questao_instalada_id, 'O sistema deve responder em até dois segundos sob condições definidas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Por que documentar decisões técnicas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir futuras revisões.', FALSE),
(@questao_instalada_id, 'Facilitar entendimento, manutenção e rastreabilidade.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de comunicação.', FALSE),
(@questao_instalada_id, 'Substituir a implementação do sistema.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é uma dependência entre tarefas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma variável declarada em código.', FALSE),
(@questao_instalada_id, 'Uma relação em que uma atividade depende de outra.', TRUE),
(@questao_instalada_id, 'Uma conexão obrigatória com a internet.', FALSE),
(@questao_instalada_id, 'Uma cópia duplicada de um arquivo.', FALSE);

-- Origem: seeds/modulo_2/questoes_projetos_desenvolvimento_sistemas_medio.sql

SET @quiz_pds_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Projetos de Desenvolvimento de Sistemas'
      AND d.modulo = 2
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a diferença principal entre backlog do produto e backlog da sprint?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ambos são listas de erros exclusivamente.', FALSE),
(@questao_instalada_id, 'O primeiro registra testes; o segundo substitui requisitos.', FALSE),
(@questao_instalada_id, 'O primeiro guarda senhas; o segundo guarda códigos-fonte.', FALSE),
(@questao_instalada_id, 'O primeiro reúne demandas do produto; o segundo seleciona trabalho para a sprint.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Quando uma equipe utiliza branches por funcionalidade, qual é o benefício principal?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir commits sem histórico.', FALSE),
(@questao_instalada_id, 'Isolar alterações antes de integrá-las ao código compartilhado.', TRUE),
(@questao_instalada_id, 'Eliminar conflitos de mesclagem em todos os casos.', FALSE),
(@questao_instalada_id, 'Evitar qualquer necessidade de revisão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual prática reduz o risco de integrar código defeituoso?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar o histórico após cada entrega.', FALSE),
(@questao_instalada_id, 'Desabilitar validações no repositório.', FALSE),
(@questao_instalada_id, 'Mesclar mudanças diretamente sem verificação.', FALSE),
(@questao_instalada_id, 'Revisão de pull request acompanhada de testes.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é um critério de aceitação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Condição verificável para considerar uma funcionalidade atendida.', TRUE),
(@questao_instalada_id, 'Estimativa informal de salário.', FALSE),
(@questao_instalada_id, 'Nome escolhido para uma branch.', FALSE),
(@questao_instalada_id, 'Ferramenta que gera diagramas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Como uma matriz de riscos contribui para o projeto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substitui a implementação do produto.', FALSE),
(@questao_instalada_id, 'Determina automaticamente a linguagem ideal.', FALSE),
(@questao_instalada_id, 'Garante que nenhum risco ocorrerá.', FALSE),
(@questao_instalada_id, 'Ajuda a avaliar probabilidade, impacto e respostas aos riscos.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Em Scrum, qual é a finalidade da retrospectiva?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Publicar a versão final sem testes.', FALSE),
(@questao_instalada_id, 'Definir exclusivamente a arquitetura do banco.', FALSE),
(@questao_instalada_id, 'Apresentar somente novas funcionalidades ao cliente.', FALSE),
(@questao_instalada_id, 'Inspecionar a forma de trabalho e propor melhorias.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que caracteriza um MVP?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um software que não exige manutenção.', FALSE),
(@questao_instalada_id, 'Uma versão mínima capaz de validar hipóteses com usuários.', TRUE),
(@questao_instalada_id, 'Uma interface sem regras de negócio.', FALSE),
(@questao_instalada_id, 'Um produto com todas as funcionalidades previstas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Por que usar convenções de commits?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir desempenho máximo da aplicação.', FALSE),
(@questao_instalada_id, 'Impedir que o código seja executado.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de branches.', FALSE),
(@questao_instalada_id, 'Facilitar a compreensão do histórico e das alterações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a função de uma pipeline de integração contínua?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Automatizar verificações como build e testes após alterações.', TRUE),
(@questao_instalada_id, 'Garantir que requisitos nunca mudem.', FALSE),
(@questao_instalada_id, 'Substituir a definição do escopo.', FALSE),
(@questao_instalada_id, 'Dispensar controle de versões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Quando o cliente solicita uma nova funcionalidade, qual é a primeira medida adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Analisar impacto, prioridade e compatibilidade com o escopo.', TRUE),
(@questao_instalada_id, 'Alterar o cronograma sem comunicar a equipe.', FALSE),
(@questao_instalada_id, 'Implementar imediatamente sem registro.', FALSE),
(@questao_instalada_id, 'Excluir uma entrega existente sem consulta.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Como diferenciar esforço de duração em uma estimativa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Esforço é sempre igual ao prazo contratual.', FALSE),
(@questao_instalada_id, 'Esforço mede trabalho necessário; duração mede tempo decorrido.', TRUE),
(@questao_instalada_id, 'Duração indica exclusivamente custo financeiro.', FALSE),
(@questao_instalada_id, 'Ambos são sempre medidos em linhas de código.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é rastreabilidade de requisitos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Capacidade de relacionar requisitos a entregas, código e testes.', TRUE),
(@questao_instalada_id, 'Processo de remover versões antigas.', FALSE),
(@questao_instalada_id, 'Forma de distribuir senhas.', FALSE),
(@questao_instalada_id, 'Método de compressão de imagens.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é a utilidade de uma Definition of Done?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir somente o nome comercial do produto.', FALSE),
(@questao_instalada_id, 'Determinar o salário dos desenvolvedores.', FALSE),
(@questao_instalada_id, 'Estabelecer critérios compartilhados para considerar trabalho concluído.', TRUE),
(@questao_instalada_id, 'Substituir o backlog por mensagens.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é uma consequência comum de requisitos ambíguos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Implementações divergentes e retrabalho.', TRUE),
(@questao_instalada_id, 'Eliminação de defeitos.', FALSE),
(@questao_instalada_id, 'Redução garantida do custo do projeto.', FALSE),
(@questao_instalada_id, 'Melhoria automática do desempenho.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Em um planejamento incremental, como o produto evolui?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Somente por uma entrega única ao final.', FALSE),
(@questao_instalada_id, 'Por entregas sucessivas que adicionam valor e permitem feedback.', TRUE),
(@questao_instalada_id, 'Sem validação com interessados.', FALSE),
(@questao_instalada_id, 'Sem necessidade de priorizar requisitos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'O que é débito técnico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Valor de uma licença de software.', FALSE),
(@questao_instalada_id, 'Custo futuro decorrente de decisões técnicas que exigirão correção ou melhoria.', TRUE),
(@questao_instalada_id, 'Pagamento devido ao provedor de nuvem.', FALSE),
(@questao_instalada_id, 'Estimativa de receita do produto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual medida ajuda a evitar conflitos recorrentes entre integrantes?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir alterações simultâneas sem comunicação.', FALSE),
(@questao_instalada_id, 'Definir responsabilidades, interfaces e acordos de integração.', TRUE),
(@questao_instalada_id, 'Desabilitar notificações do projeto.', FALSE),
(@questao_instalada_id, 'Centralizar todas as tarefas sem registro.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Para que serve uma matriz RACI?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Esclarecer quem executa, responde, consulta e é informado.', TRUE),
(@questao_instalada_id, 'Substituir um sistema de versionamento.', FALSE),
(@questao_instalada_id, 'Classificar tabelas por tamanho.', FALSE),
(@questao_instalada_id, 'Registrar tempos de resposta de APIs.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Como priorizar um defeito crítico que impede o login?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Adiar automaticamente para a última entrega.', FALSE),
(@questao_instalada_id, 'Remover os testes de autenticação.', FALSE),
(@questao_instalada_id, 'Ignorar o defeito se a interface estiver pronta.', FALSE),
(@questao_instalada_id, 'Avaliar impacto e urgência e ajustar o backlog conforme o risco.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_pds_id, 'Qual é o benefício de validar protótipos com usuários antes da implementação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Identificar problemas de usabilidade e expectativas antecipadamente.', TRUE),
(@questao_instalada_id, 'Evitar qualquer mudança futura de requisitos.', FALSE),
(@questao_instalada_id, 'Eliminar toda necessidade de documentação.', FALSE),
(@questao_instalada_id, 'Garantir que o código nunca terá falhas.', FALSE);

-- Origem: seeds/modulo_3/questoes_conduta_dificil.sql

SET @quiz_conduta_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Conduta Profissional e Relações de Trabalho'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma equipe precisa usar dados reais em ambiente de testes. Qual abordagem reduz riscos de privacidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desativar controles de acesso para agilizar os testes.', FALSE),
(@questao_instalada_id, 'Manter identificadores pessoais visíveis em relatórios compartilhados.', FALSE),
(@questao_instalada_id, 'Usar dados sintéticos ou anonimizados adequadamente e controlar acessos.', TRUE),
(@questao_instalada_id, 'Copiar a base de produção integral para todos os desenvolvedores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma pessoa relata discriminação praticada por seu superior imediato. Qual procedimento é mais apropriado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desconsiderar o caso por envolver liderança.', FALSE),
(@questao_instalada_id, 'Orientar o uso de canal independente e preservar a confidencialidade do relato.', TRUE),
(@questao_instalada_id, 'Exigir que o relato seja feito apenas ao próprio superior denunciado.', FALSE),
(@questao_instalada_id, 'Divulgar a denúncia a toda a equipe antes de apuração.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma empresa mede produtividade somente pelo número de commits. Qual problema ético pode surgir?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O indicador pode estimular volume artificial e avaliações injustas de contribuições.', TRUE),
(@questao_instalada_id, 'O indicador mede diretamente a satisfação dos usuários.', FALSE),
(@questao_instalada_id, 'O indicador elimina a necessidade de avaliação contextual.', FALSE),
(@questao_instalada_id, 'O indicador demonstra sozinho a qualidade e o impacto do software.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um algoritmo de triagem de currículos apresenta resultados sistematicamente desfavoráveis a um grupo. Qual resposta é mais responsável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter o sistema por ser automatizado e, portanto, neutro.', FALSE),
(@questao_instalada_id, 'Auditar dados, critérios e resultados, corrigindo vieses identificados.', TRUE),
(@questao_instalada_id, 'Ocultar os resultados para evitar questionamentos.', FALSE),
(@questao_instalada_id, 'Excluir os registros do grupo afetado sem investigação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Durante um incidente, um gestor pede que você altere registros para esconder a hora real da falha. Qual decisão é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Modificar apenas os registros que o cliente poderá consultar.', FALSE),
(@questao_instalada_id, 'Apagar todos os logs para impedir interpretações equivocadas.', FALSE),
(@questao_instalada_id, 'Preservar registros íntegros e comunicar a solicitação pelos canais apropriados.', TRUE),
(@questao_instalada_id, 'Alterar os registros porque a ordem veio da liderança.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma empresa pretende monitorar empregados por software. Qual princípio deve orientar a decisão?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Divulgação pública de métricas individuais sensíveis.', FALSE),
(@questao_instalada_id, 'Coleta irrestrita de dados pessoais independentemente da finalidade.', FALSE),
(@questao_instalada_id, 'Monitoramento oculto como prática padrão sem avaliação.', FALSE),
(@questao_instalada_id, 'Necessidade, proporcionalidade, transparência e respeito à privacidade.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um desenvolvedor encontra código proprietário de outro cliente que resolveria rapidamente um problema. O que fazer?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar o repositório privado com toda a equipe.', FALSE),
(@questao_instalada_id, 'Copiar o código porque a finalidade é semelhante.', FALSE),
(@questao_instalada_id, 'Remover comentários de autoria antes de reutilizar.', FALSE),
(@questao_instalada_id, 'Respeitar direitos e contratos, buscando solução licenciada ou autorizada.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Ao apurar um possível assédio, qual medida ajuda a preservar a justiça do procedimento?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ignorar evidências que contrariem a hipótese inicial.', FALSE),
(@questao_instalada_id, 'Ouvir as partes, proteger envolvidos e analisar evidências com imparcialidade.', TRUE),
(@questao_instalada_id, 'Publicar depoimentos para pressionar os envolvidos.', FALSE),
(@questao_instalada_id, 'Considerar culpado quem receber a primeira denúncia.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um sistema automatizado negou um serviço importante com base em dados desatualizados. Qual prática é mais responsável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Presumir que decisões automatizadas nunca contêm erros.', FALSE),
(@questao_instalada_id, 'Prever revisão, correção de dados e contestação adequada da decisão.', TRUE),
(@questao_instalada_id, 'Apagar registros da decisão antes de investigar.', FALSE),
(@questao_instalada_id, 'Impedir qualquer contestação para preservar a automação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Em um projeto, a liderança exige uma data inviável e a equipe prevê falhas graves. Qual conduta demonstra integridade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar a data sabendo que os testes serão omitidos.', FALSE),
(@questao_instalada_id, 'Ocultar os riscos para evitar desgaste com a liderança.', FALSE),
(@questao_instalada_id, 'Transferir responsabilidades sem revisar o plano.', FALSE),
(@questao_instalada_id, 'Documentar riscos, apresentar estimativas fundamentadas e negociar alternativas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um fornecedor participa da definição dos critérios usados para avaliar sua própria proposta. Qual salvaguarda é recomendável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ocultar a participação do fornecedor na elaboração.', FALSE),
(@questao_instalada_id, 'Dispensar documentação para agilizar a seleção.', FALSE),
(@questao_instalada_id, 'Separar responsabilidades e submeter os critérios a revisão independente.', TRUE),
(@questao_instalada_id, 'Permitir que o fornecedor defina sozinho todos os pesos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma análise de desempenho considera apenas horas conectadas, ignorando entregas e condições de acessibilidade. Qual é o principal risco?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Produzir avaliações distorcidas e potencialmente discriminatórias.', TRUE),
(@questao_instalada_id, 'Garantir automaticamente igualdade de oportunidades.', FALSE),
(@questao_instalada_id, 'Medir com precisão a qualidade de todas as entregas.', FALSE),
(@questao_instalada_id, 'Eliminar vieses por usar um indicador numérico.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um colaborador recebe uma solicitação para exportar dados de clientes sem finalidade clara. Qual deve ser a primeira providência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar conta pessoal para facilitar a transferência.', FALSE),
(@questao_instalada_id, 'Verificar finalidade, autorização e necessidade antes de executar a exportação.', TRUE),
(@questao_instalada_id, 'Exportar os dados e pedir justificativa depois.', FALSE),
(@questao_instalada_id, 'Enviar apenas uma amostra contendo dados sensíveis sem autorização.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma equipe descobre vulnerabilidade crítica pouco antes de uma entrega. Qual resposta equilibra responsabilidade e gestão de projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Omitir a vulnerabilidade porque a entrega já foi anunciada.', FALSE),
(@questao_instalada_id, 'Aguardar um ataque real para justificar a correção.', FALSE),
(@questao_instalada_id, 'Comunicar o risco, avaliar impacto e priorizar mitigação antes da exposição.', TRUE),
(@questao_instalada_id, 'Liberar o sistema e remover o registro da falha.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma política interna conflita com obrigação legal aplicável. Qual orientação geral é correta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Solicitar a colegas que decidam por votação qual regra vale.', FALSE),
(@questao_instalada_id, 'Buscar orientação competente e cumprir a obrigação legal aplicável.', TRUE),
(@questao_instalada_id, 'Ignorar ambas as regras sem registrar a situação.', FALSE),
(@questao_instalada_id, 'Seguir a política interna mesmo que imponha conduta ilegal.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma equipe global trabalha com diferentes contextos culturais. Como construir regras de convivência eficazes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evitar qualquer norma para não criar divergências.', FALSE),
(@questao_instalada_id, 'Impor costumes de uma única pessoa sem discussão.', FALSE),
(@questao_instalada_id, 'Aplicar estereótipos culturais para distribuir responsabilidades.', FALSE),
(@questao_instalada_id, 'Definir acordos inclusivos, claros e revisáveis com participação da equipe.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um relatório técnico contém incertezas relevantes sobre uma solução. Qual é a forma ética de apresentá-lo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retirar ressalvas para tornar o relatório mais convincente.', FALSE),
(@questao_instalada_id, 'Explicitar hipóteses, limitações, evidências e riscos conhecidos.', TRUE),
(@questao_instalada_id, 'Selecionar apenas evidências favoráveis à proposta.', FALSE),
(@questao_instalada_id, 'Apresentar estimativas como resultados comprovados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Em uma investigação interna, dados pessoais de testemunhas foram coletados. Qual procedimento é mais adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter cópias indefinidamente em dispositivos pessoais.', FALSE),
(@questao_instalada_id, 'Restringir acesso e retenção ao necessário para a finalidade legítima.', TRUE),
(@questao_instalada_id, 'Compartilhar depoimentos com toda a organização.', FALSE),
(@questao_instalada_id, 'Utilizar os depoimentos em treinamentos públicos sem proteção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma ferramenta sugere priorizar clientes com base em atributos potencialmente discriminatórios. Qual resposta é apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar a regra apenas a clientes que não possam contestar.', FALSE),
(@questao_instalada_id, 'Adotar a recomendação sem análise por ser estatística.', FALSE),
(@questao_instalada_id, 'Ocultar os atributos utilizados dos responsáveis pela decisão.', FALSE),
(@questao_instalada_id, 'Revisar a finalidade, a legitimidade dos critérios e seus impactos antes do uso.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Após um incidente de vazamento, qual comunicação institucional tende a ser mais responsável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar registros de decisões para reduzir exposição institucional.', FALSE),
(@questao_instalada_id, 'Informar fatos confirmados, incertezas e medidas adotadas aos responsáveis e públicos pertinentes.', TRUE),
(@questao_instalada_id, 'Negar o incidente antes de concluir a apuração.', FALSE),
(@questao_instalada_id, 'Divulgar nomes e dados de pessoas afetadas indiscriminadamente.', FALSE);

-- Origem: seeds/modulo_3/questoes_conduta_facil.sql

SET @quiz_conduta_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Conduta Profissional e Relações de Trabalho'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que caracteriza uma conduta ética no ambiente de trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Agir com honestidade, respeito e responsabilidade.', TRUE),
(@questao_instalada_id, 'Ignorar regras quando não houver supervisão.', FALSE),
(@questao_instalada_id, 'Ocultar erros para preservar a própria imagem.', FALSE),
(@questao_instalada_id, 'Priorizar interesses pessoais em qualquer situação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual atitude demonstra respeito entre colegas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Interromper constantemente quem discorda.', FALSE),
(@questao_instalada_id, 'Ouvir opiniões diferentes sem ofensas.', TRUE),
(@questao_instalada_id, 'Divulgar comentários depreciativos sobre a equipe.', FALSE),
(@questao_instalada_id, 'Excluir colegas das conversas de trabalho.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Para que serve um código de conduta profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir todas as leis aplicáveis.', FALSE),
(@questao_instalada_id, 'Definir somente a remuneração dos funcionários.', FALSE),
(@questao_instalada_id, 'Orientar comportamentos e decisões no trabalho.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de comunicação interna.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que significa manter sigilo profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar senhas com colegas de confiança.', FALSE),
(@questao_instalada_id, 'Publicar documentos internos em redes sociais.', FALSE),
(@questao_instalada_id, 'Proteger informações confidenciais obtidas no trabalho.', TRUE),
(@questao_instalada_id, 'Enviar dados de clientes para uso pessoal.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual comportamento favorece o trabalho em equipe?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reter informações para obter vantagem individual.', FALSE),
(@questao_instalada_id, 'Desconsiderar as responsabilidades combinadas.', FALSE),
(@questao_instalada_id, 'Transferir erros próprios para outras pessoas.', FALSE),
(@questao_instalada_id, 'Colaborar e compartilhar informações necessárias.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que é assédio moral no trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exposição repetida a situações humilhantes e degradantes.', TRUE),
(@questao_instalada_id, 'Orientação respeitosa sobre uma tarefa.', FALSE),
(@questao_instalada_id, 'Discordância profissional expressa com educação.', FALSE),
(@questao_instalada_id, 'Avaliação objetiva de desempenho.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual é uma prática adequada ao receber uma crítica construtiva?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reagir com ofensas ao responsável.', FALSE),
(@questao_instalada_id, 'Ignorar qualquer orientação recebida.', FALSE),
(@questao_instalada_id, 'Ouvir, esclarecer dúvidas e avaliar melhorias.', TRUE),
(@questao_instalada_id, 'Expor o colega publicamente para retaliar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que caracteriza pontualidade profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cumprir os horários e compromissos assumidos.', TRUE),
(@questao_instalada_id, 'Chegar no horário apenas em dias de reunião.', FALSE),
(@questao_instalada_id, 'Priorizar compromissos pessoais durante o expediente.', FALSE),
(@questao_instalada_id, 'Alterar prazos sem avisar a equipe.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual atitude contribui para um ambiente inclusivo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Restringir tarefas com base em estereótipos.', FALSE),
(@questao_instalada_id, 'Fazer piadas sobre características pessoais.', FALSE),
(@questao_instalada_id, 'Tratar pessoas com respeito independentemente de suas diferenças.', TRUE),
(@questao_instalada_id, 'Desconsiderar pedidos de acessibilidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual é a finalidade principal da comunicação assertiva?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evitar qualquer conversa sobre problemas.', FALSE),
(@questao_instalada_id, 'Usar mensagens ambíguas para não assumir compromissos.', FALSE),
(@questao_instalada_id, 'Expressar ideias com clareza e respeito.', TRUE),
(@questao_instalada_id, 'Impor decisões por meio de ameaças.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que é responsabilidade profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar somente tarefas que tragam reconhecimento.', FALSE),
(@questao_instalada_id, 'Assumir as consequências das próprias ações e cumprir deveres.', TRUE),
(@questao_instalada_id, 'Delegar toda decisão difícil sem justificativa.', FALSE),
(@questao_instalada_id, 'Esconder falhas para evitar correções.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Como agir ao identificar um risco à segurança no trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Divulgar o risco apenas em redes sociais.', FALSE),
(@questao_instalada_id, 'Ignorar o problema se não afetar sua função.', FALSE),
(@questao_instalada_id, 'Aguardar que ocorra um acidente.', FALSE),
(@questao_instalada_id, 'Comunicar o risco pelos canais apropriados.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual exemplo representa discriminação no trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Negar oportunidade por preconceito contra uma característica pessoal.', TRUE),
(@questao_instalada_id, 'Oferecer capacitação para toda a equipe.', FALSE),
(@questao_instalada_id, 'Adaptar recursos para promover acessibilidade.', FALSE),
(@questao_instalada_id, 'Aplicar critérios técnicos iguais aos candidatos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual prática ajuda a resolver conflitos profissionais?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Espalhar rumores sobre os envolvidos.', FALSE),
(@questao_instalada_id, 'Aumentar o tom de voz para encerrar a discussão.', FALSE),
(@questao_instalada_id, 'Evitar registrar acordos importantes.', FALSE),
(@questao_instalada_id, 'Dialogar com respeito e buscar soluções objetivas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que significa agir com transparência no trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Divulgar dados sigilosos indiscriminadamente.', FALSE),
(@questao_instalada_id, 'Comunicar informações relevantes de maneira clara e verdadeira.', TRUE),
(@questao_instalada_id, 'Omitir dificuldades que afetam as entregas.', FALSE),
(@questao_instalada_id, 'Alterar registros para melhorar indicadores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual conduta é apropriada no uso de recursos da empresa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Emprestá-los sem autorização a terceiros.', FALSE),
(@questao_instalada_id, 'Utilizá-los conforme as políticas e finalidades autorizadas.', TRUE),
(@questao_instalada_id, 'Utilizar contas corporativas para atividades ilícitas.', FALSE),
(@questao_instalada_id, 'Instalar qualquer software sem avaliação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Por que é importante respeitar a diversidade na equipe?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque conflitos deixam de existir automaticamente.', FALSE),
(@questao_instalada_id, 'Porque diferentes experiências merecem respeito e podem enriquecer a colaboração.', TRUE),
(@questao_instalada_id, 'Porque as regras profissionais deixam de valer.', FALSE),
(@questao_instalada_id, 'Porque todos devem ter as mesmas opiniões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual atitude demonstra compromisso com a qualidade?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Revisar entregas e corrigir falhas identificadas.', TRUE),
(@questao_instalada_id, 'Entregar trabalhos sem verificar requisitos.', FALSE),
(@questao_instalada_id, 'Apagar evidências de erros encontrados.', FALSE),
(@questao_instalada_id, 'Ignorar comentários de usuários.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que fazer ao cometer um erro que afeta a equipe?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar registros sem comunicar ninguém.', FALSE),
(@questao_instalada_id, 'Aguardar indefinidamente que alguém descubra.', FALSE),
(@questao_instalada_id, 'Atribuir a falha a outra pessoa.', FALSE),
(@questao_instalada_id, 'Informar o ocorrido e colaborar na correção.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual é uma boa prática de convivência em reuniões?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Respeitar a fala dos participantes e manter o foco na pauta.', TRUE),
(@questao_instalada_id, 'Interromper participantes para impor opiniões.', FALSE),
(@questao_instalada_id, 'Desconsiderar decisões registradas.', FALSE),
(@questao_instalada_id, 'Expor dados pessoais sem necessidade.', FALSE);

-- Origem: seeds/modulo_3/questoes_conduta_medio.sql

SET @quiz_conduta_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Conduta Profissional e Relações de Trabalho'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um colega solicita sua senha corporativa para concluir uma tarefa urgente. Qual é a melhor resposta?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Compartilhar a senha apenas por mensagem privada.', FALSE),
(@questao_instalada_id, 'Enviar a senha e alterá-la somente no mês seguinte.', FALSE),
(@questao_instalada_id, 'Permitir o acesso usando sua conta sem registrar a ação.', FALSE),
(@questao_instalada_id, 'Não compartilhar a senha e buscar um acesso autorizado para ele.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Você percebe que uma entrega ficará atrasada. Qual postura é mais profissional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Esperar o prazo vencer para informar a equipe.', FALSE),
(@questao_instalada_id, 'Registrar a entrega como concluída mesmo incompleta.', FALSE),
(@questao_instalada_id, 'Informar apenas depois que o cliente reclamar.', FALSE),
(@questao_instalada_id, 'Avisar antecipadamente, explicar o impacto e propor um novo plano.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma pessoa da equipe recebe comentários ofensivos recorrentes. Qual ação é mais adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pedir à pessoa que aceite a situação para evitar conflitos.', FALSE),
(@questao_instalada_id, 'Tratar os comentários como brincadeiras inevitáveis.', FALSE),
(@questao_instalada_id, 'Compartilhar os comentários para obter mais opiniões.', FALSE),
(@questao_instalada_id, 'Acolher a pessoa e encaminhar o caso pelos canais institucionais.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Durante uma seleção, qual critério tende a ser mais justo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir pessoas por características sem relação com a vaga.', FALSE),
(@questao_instalada_id, 'Avaliar competências relacionadas à função por critérios definidos.', TRUE),
(@questao_instalada_id, 'Alterar critérios depois de conhecer os candidatos.', FALSE),
(@questao_instalada_id, 'Escolher candidatos por afinidade pessoal apenas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Ao receber dados pessoais de clientes para uma atividade, qual prática é adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Copiar todos os dados para um dispositivo pessoal.', FALSE),
(@questao_instalada_id, 'Compartilhar a lista integral com qualquer colega.', FALSE),
(@questao_instalada_id, 'Usar apenas os dados necessários à finalidade autorizada.', TRUE),
(@questao_instalada_id, 'Reutilizar os dados em campanhas não autorizadas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma equipe diverge sobre a prioridade de tarefas. Como decidir de forma profissional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comparar impacto, urgência e objetivos do projeto em diálogo.', TRUE),
(@questao_instalada_id, 'Ignorar prazos previamente acordados.', FALSE),
(@questao_instalada_id, 'Atribuir a decisão a quem falar mais alto.', FALSE),
(@questao_instalada_id, 'Escolher sempre a preferência do membro mais antigo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um fornecedor oferece benefício pessoal para influenciar sua decisão. O que fazer?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pedir que o benefício seja entregue fora do expediente.', FALSE),
(@questao_instalada_id, 'Recusar o benefício e comunicar o potencial conflito de interesses.', TRUE),
(@questao_instalada_id, 'Aceitar o benefício se o valor for baixo, sem informar.', FALSE),
(@questao_instalada_id, 'Escolher o fornecedor antes de analisar propostas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual situação representa um conflito de interesses?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comunicar previamente um vínculo relevante.', FALSE),
(@questao_instalada_id, 'Registrar critérios objetivos para contratação.', FALSE),
(@questao_instalada_id, 'Solicitar uma avaliação técnica independente.', FALSE),
(@questao_instalada_id, 'Participar da escolha de empresa pertencente a familiar sem declarar o vínculo.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Em um projeto colaborativo, como reconhecer adequadamente a autoria?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Assinar sozinho uma entrega construída pela equipe.', FALSE),
(@questao_instalada_id, 'Omitir a participação de colaboradores.', FALSE),
(@questao_instalada_id, 'Creditar contribuições reais de colegas e fontes utilizadas.', TRUE),
(@questao_instalada_id, 'Copiar materiais externos sem atribuição.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual é uma resposta adequada a uma solicitação fora do escopo combinado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Esclarecer o escopo e negociar formalmente impactos e prioridades.', TRUE),
(@questao_instalada_id, 'Ignorar a solicitação sem resposta.', FALSE),
(@questao_instalada_id, 'Alterar o planejamento sem comunicar a equipe.', FALSE),
(@questao_instalada_id, 'Aceitar sem avaliar prazo, custo ou recursos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um colega faz uma pergunta básica durante uma reunião técnica. Qual postura favorece a aprendizagem?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Afirmar que perguntas não são permitidas.', FALSE),
(@questao_instalada_id, 'Ridicularizar a dúvida diante da equipe.', FALSE),
(@questao_instalada_id, 'Responder com respeito e indicar referências úteis.', TRUE),
(@questao_instalada_id, 'Encerrar a reunião para evitar explicações.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Ao trabalhar remotamente, qual prática reforça a responsabilidade profissional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cumprir acordos de disponibilidade e comunicar o andamento das tarefas.', TRUE),
(@questao_instalada_id, 'Compartilhar credenciais para facilitar substituições.', FALSE),
(@questao_instalada_id, 'Manter o status de disponível sem executar atividades.', FALSE),
(@questao_instalada_id, 'Deixar informações importantes somente em conversas informais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Como lidar com informação confidencial recebida por engano?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Encaminhar a colegas para perguntar se é relevante.', FALSE),
(@questao_instalada_id, 'Publicar um trecho para alertar outras pessoas.', FALSE),
(@questao_instalada_id, 'Armazenar cópia pessoal para uso futuro.', FALSE),
(@questao_instalada_id, 'Evitar divulgação e comunicar o responsável pelo canal adequado.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Uma decisão técnica pode prejudicar a acessibilidade de usuários. Qual ação é mais ética?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Omitir o impacto para preservar o cronograma.', FALSE),
(@questao_instalada_id, 'Considerar acessibilidade apenas após reclamações.', FALSE),
(@questao_instalada_id, 'Apresentar o impacto e buscar alternativas acessíveis.', TRUE),
(@questao_instalada_id, 'Desconsiderar usuários que utilizam tecnologias assistivas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'O que deve orientar uma avaliação de desempenho responsável?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impressões pessoais sem exemplos concretos.', FALSE),
(@questao_instalada_id, 'Evidências observáveis, critérios claros e feedback respeitoso.', TRUE),
(@questao_instalada_id, 'Comentários anônimos não verificados como único critério.', FALSE),
(@questao_instalada_id, 'Preferências pessoais do avaliador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual conduta é adequada ao identificar uma falha de segurança em sistema corporativo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Explorar a falha para demonstrar habilidade.', FALSE),
(@questao_instalada_id, 'Registrar e reportar pelos canais de segurança definidos.', TRUE),
(@questao_instalada_id, 'Divulgar detalhes técnicos publicamente antes de avisar.', FALSE),
(@questao_instalada_id, 'Utilizar a falha para acessar dados sem autorização.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Um cliente solicita uma funcionalidade que viola uma política de privacidade. Como agir?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ocultar a funcionalidade da documentação.', FALSE),
(@questao_instalada_id, 'Explicar a restrição e propor alternativa compatível com as regras.', TRUE),
(@questao_instalada_id, 'Implementar a solicitação para evitar perder o cliente.', FALSE),
(@questao_instalada_id, 'Solicitar que outro desenvolvedor assuma a tarefa sem explicação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Qual prática contribui para a saúde nas relações de trabalho?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Normalizar humilhações como método de cobrança.', FALSE),
(@questao_instalada_id, 'Desestimular o registro de sobrecarga.', FALSE),
(@questao_instalada_id, 'Respeitar limites, pausas e acordos de comunicação.', TRUE),
(@questao_instalada_id, 'Exigir respostas imediatas a qualquer hora sem necessidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Em uma retrospectiva, como tratar um erro coletivo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evitar discutir problemas para preservar a imagem da equipe.', FALSE),
(@questao_instalada_id, 'Expor publicamente um integrante como responsável único.', FALSE),
(@questao_instalada_id, 'Descartar evidências que poderiam orientar melhorias.', FALSE),
(@questao_instalada_id, 'Analisar causas e melhorias sem buscar culpados arbitrariamente.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_conduta_id, 'Ao utilizar uma ferramenta de IA no trabalho, qual cuidado profissional é essencial?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verificar resultados e respeitar regras de confidencialidade e autoria.', TRUE),
(@questao_instalada_id, 'Atribuir a ferramenta toda responsabilidade por decisões.', FALSE),
(@questao_instalada_id, 'Publicar resultados sem conferência porque foram automatizados.', FALSE),
(@questao_instalada_id, 'Inserir dados sigilosos em qualquer serviço sem avaliação.', FALSE);

-- Origem: seeds/modulo_3/questoes_desenvolvimento_sistemas_2_dificil.sql

SET @quiz_ds2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma API com criação de pedidos, como evitar pedidos duplicados após tentativas repetidas de POST?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar um novo pedido a cada repetição.', FALSE),
(@questao_instalada_id, 'Adotar uma chave de idempotência persistida e associada ao resultado.', TRUE),
(@questao_instalada_id, 'Trocar POST por GET sem alterar a semântica.', FALSE),
(@questao_instalada_id, 'Desabilitar toda validação de entrada.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Uma transferência entre contas precisa ser integral ou não ocorrer. Qual propriedade ACID atende a isso?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Atomicidade.', TRUE),
(@questao_instalada_id, 'Isolamento.', FALSE),
(@questao_instalada_id, 'Durabilidade.', FALSE),
(@questao_instalada_id, 'Consistência, isoladamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Duas transações atualizam o mesmo saldo simultaneamente. Qual recurso ajuda a evitar atualização perdida?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover a chave primária da tabela.', FALSE),
(@questao_instalada_id, 'Executar somente consultas SELECT sem transação.', FALSE),
(@questao_instalada_id, 'Desativar os logs de aplicação.', FALSE),
(@questao_instalada_id, 'Controle de concorrência por bloqueio ou versão.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual abordagem reduz o problema N+1 consultas ao carregar pedidos e seus itens?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Realizar uma consulta adicional para cada item.', FALSE),
(@questao_instalada_id, 'Desabilitar todas as chaves estrangeiras.', FALSE),
(@questao_instalada_id, 'Enviar a senha do banco ao cliente.', FALSE),
(@questao_instalada_id, 'Buscar os dados relacionados em lote, com JOIN ou consultas agrupadas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma API pública, qual mecanismo limita o número de requisições por cliente em uma janela?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Serialização JSON.', FALSE),
(@questao_instalada_id, 'Normalização relacional.', FALSE),
(@questao_instalada_id, 'Rate limiting.', TRUE),
(@questao_instalada_id, 'Renderização do DOM.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Uma rota recebe o ID do usuário no corpo da requisição. Como evitar acesso indevido a dados de outro usuário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confiar no ID enviado pelo cliente sem verificações.', FALSE),
(@questao_instalada_id, 'Validar autorização sobre o recurso para a identidade autenticada.', TRUE),
(@questao_instalada_id, 'Ocultar o botão de acesso no front-end.', FALSE),
(@questao_instalada_id, 'Trocar o nome da rota para um valor aleatório.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual resposta é mais adequada para uma atualização condicional com ETag incompatível e If-Match?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '412 Precondition Failed.', TRUE),
(@questao_instalada_id, '201 Created.', FALSE),
(@questao_instalada_id, '204 No Content.', FALSE),
(@questao_instalada_id, '101 Switching Protocols.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Uma API precisa manter compatibilidade ao adicionar um campo opcional em JSON. Qual medida é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Adicionar o campo sem remover nem alterar o significado dos existentes.', TRUE),
(@questao_instalada_id, 'Renomear todos os campos sem aviso.', FALSE),
(@questao_instalada_id, 'Trocar todas as respostas por texto não estruturado.', FALSE),
(@questao_instalada_id, 'Remover o identificador de cada recurso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em um endpoint de listagem com muitos registros, qual paginação tende a ser mais estável diante de inserções frequentes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Paginação sem qualquer ordenação.', FALSE),
(@questao_instalada_id, 'Retornar todos os registros em uma resposta.', FALSE),
(@questao_instalada_id, 'Escolher uma página aleatória em cada requisição.', FALSE),
(@questao_instalada_id, 'Paginação por cursor baseada em ordenação estável.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Um serviço grava um pedido e precisa publicar um evento de forma confiável. Qual padrão reduz inconsistências entre gravação e publicação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Polling do navegador sem persistência.', FALSE),
(@questao_instalada_id, 'Exclusão das transações do banco.', FALSE),
(@questao_instalada_id, 'Transactional outbox.', TRUE),
(@questao_instalada_id, 'Envio de evento antes de qualquer validação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Uma API recebe requisições repetidas de pagamento após timeout. Qual comportamento é mais seguro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cobrar novamente sempre que houver timeout.', FALSE),
(@questao_instalada_id, 'Reutilizar a mesma chave de idempotência e retornar o resultado da operação original.', TRUE),
(@questao_instalada_id, 'Ignorar identificadores de operação.', FALSE),
(@questao_instalada_id, 'Remover a autenticação para acelerar a resposta.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual medida reduz o risco de exposição de dados sensíveis em logs de API?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Registrar cabeçalhos Authorization integralmente.', FALSE),
(@questao_instalada_id, 'Mascarar ou omitir tokens, senhas e informações sensíveis.', TRUE),
(@questao_instalada_id, 'Gravar senhas em texto puro em cada exceção.', FALSE),
(@questao_instalada_id, 'Publicar logs de produção sem controle de acesso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Como evitar que uma API retorne dados de um pedido pertencente a outro cliente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar autorização por objeto no servidor antes de retornar o pedido.', TRUE),
(@questao_instalada_id, 'Verificar apenas se o usuário está autenticado.', FALSE),
(@questao_instalada_id, 'Confiar na ocultação do link no navegador.', FALSE),
(@questao_instalada_id, 'Usar identificadores numéricos maiores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma transação, qual propriedade ACID assegura que dados confirmados sobrevivam a falhas conforme as garantias do SGBD?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Atomicidade.', FALSE),
(@questao_instalada_id, 'Isolamento.', FALSE),
(@questao_instalada_id, 'Disponibilidade.', FALSE),
(@questao_instalada_id, 'Durabilidade.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma API, quando o servidor aceita uma tarefa assíncrona ainda não concluída, qual código é adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '200 OK como garantia de conclusão.', FALSE),
(@questao_instalada_id, '404 Not Found.', FALSE),
(@questao_instalada_id, '202 Accepted.', TRUE),
(@questao_instalada_id, '409 Conflict obrigatoriamente.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual estratégia melhora a confiabilidade de chamadas a um serviço externo instável sem provocar sobrecarga contínua?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retentativas infinitas e imediatas.', FALSE),
(@questao_instalada_id, 'Remover todos os limites de conexão.', FALSE),
(@questao_instalada_id, 'Timeout, retentativas limitadas com backoff e circuit breaker.', TRUE),
(@questao_instalada_id, 'Ignorar os erros e declarar sucesso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a principal finalidade de um índice composto em colunas frequentemente filtradas em conjunto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que toda consulta seja instantânea.', FALSE),
(@questao_instalada_id, 'Acelerar consultas compatíveis com a ordem e a estrutura do índice.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de chaves primárias.', FALSE),
(@questao_instalada_id, 'Impedir qualquer operação de atualização.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Uma API permite alterar o campo papel do usuário. Qual controle é essencial?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Restringir explicitamente os campos alteráveis e validar permissões.', TRUE),
(@questao_instalada_id, 'Aceitar todos os campos recebidos sem filtragem.', FALSE),
(@questao_instalada_id, 'Deixar a decisão apenas para o JavaScript do cliente.', FALSE),
(@questao_instalada_id, 'Confiar no nome do campo enviado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma arquitetura com múltiplas instâncias de API, onde guardar sessões compartilhadas quando necessário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exclusivamente em variável local de uma instância.', FALSE),
(@questao_instalada_id, 'Apenas em arquivos temporários de cada processo.', FALSE),
(@questao_instalada_id, 'Somente no código-fonte da aplicação.', FALSE),
(@questao_instalada_id, 'Em armazenamento compartilhado apropriado, externo à memória local de cada instância.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual técnica ajuda a detectar alterações incompatíveis no contrato de uma API antes da publicação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover a documentação OpenAPI.', FALSE),
(@questao_instalada_id, 'Ignorar códigos HTTP nas respostas.', FALSE),
(@questao_instalada_id, 'Testar apenas a aparência do formulário.', FALSE),
(@questao_instalada_id, 'Testes de contrato comparando implementações e especificações.', TRUE);

-- Origem: seeds/modulo_3/questoes_desenvolvimento_sistemas_2_facil.sql

SET @quiz_ds2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a finalidade principal de uma API?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o sistema operacional.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de redes.', FALSE),
(@questao_instalada_id, 'Criar somente interfaces gráficas.', FALSE),
(@questao_instalada_id, 'Permitir a comunicação entre sistemas por meio de interfaces definidas.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que significa HTTP?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'High Transfer Text Program.', FALSE),
(@questao_instalada_id, 'Hyperlink Technical Process.', FALSE),
(@questao_instalada_id, 'Hypertext Transfer Protocol.', TRUE),
(@questao_instalada_id, 'Host Transfer Terminal Protocol.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual método HTTP é normalmente utilizado para consultar um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'POST.', FALSE),
(@questao_instalada_id, 'GET.', TRUE),
(@questao_instalada_id, 'PATCH.', FALSE),
(@questao_instalada_id, 'DELETE.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual método HTTP costuma ser usado para criar um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GET.', FALSE),
(@questao_instalada_id, 'POST.', TRUE),
(@questao_instalada_id, 'HEAD.', FALSE),
(@questao_instalada_id, 'OPTIONS.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual formato é amplamente utilizado na troca de dados em APIs REST?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'JSON.', TRUE),
(@questao_instalada_id, 'PNG.', FALSE),
(@questao_instalada_id, 'MP3.', FALSE),
(@questao_instalada_id, 'PDF.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que indica o código HTTP 200?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O recurso não foi encontrado.', FALSE),
(@questao_instalada_id, 'O servidor não conseguiu processar a solicitação.', FALSE),
(@questao_instalada_id, 'A autenticação é obrigatória.', FALSE),
(@questao_instalada_id, 'A requisição foi processada com sucesso.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que indica o código HTTP 404?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O recurso foi criado.', FALSE),
(@questao_instalada_id, 'A requisição foi bem-sucedida.', FALSE),
(@questao_instalada_id, 'O recurso solicitado não foi encontrado.', TRUE),
(@questao_instalada_id, 'O servidor está redirecionando a solicitação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma API, o que é um endpoint?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um arquivo de imagem obrigatório.', FALSE),
(@questao_instalada_id, 'Um tipo de memória RAM.', FALSE),
(@questao_instalada_id, 'Um endereço que disponibiliza uma operação ou recurso.', TRUE),
(@questao_instalada_id, 'Um programa antivírus.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a função de um banco de dados em uma aplicação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir todas as regras de negócio.', FALSE),
(@questao_instalada_id, 'Armazenar e permitir consultar dados de forma organizada.', TRUE),
(@questao_instalada_id, 'Executar somente páginas HTML.', FALSE),
(@questao_instalada_id, 'Garantir acesso à internet sem rede.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual ferramenta pode ser utilizada para testar requisições HTTP?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Postman.', TRUE),
(@questao_instalada_id, 'Paint.', FALSE),
(@questao_instalada_id, 'Calculadora.', FALSE),
(@questao_instalada_id, 'Bloco de Notas, sem extensões.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual cabeçalho HTTP informa o tipo de conteúdo enviado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'User-Agent.', FALSE),
(@questao_instalada_id, 'Accept-Language.', FALSE),
(@questao_instalada_id, 'Cache-Control.', FALSE),
(@questao_instalada_id, 'Content-Type.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que representa o corpo de uma requisição HTTP?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O endereço IP físico do computador.', FALSE),
(@questao_instalada_id, 'A senha do servidor obrigatoriamente.', FALSE),
(@questao_instalada_id, 'A porta USB utilizada.', FALSE),
(@questao_instalada_id, 'Os dados enviados na mensagem, quando existentes.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual código HTTP normalmente indica que um recurso foi criado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '301 Moved Permanently.', FALSE),
(@questao_instalada_id, '404 Not Found.', FALSE),
(@questao_instalada_id, '201 Created.', TRUE),
(@questao_instalada_id, '500 Internal Server Error.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual método HTTP normalmente solicita a exclusão de um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'GET.', FALSE),
(@questao_instalada_id, 'DELETE.', TRUE),
(@questao_instalada_id, 'TRACE.', FALSE),
(@questao_instalada_id, 'HEAD.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que significa CRUD?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar, ler, atualizar e excluir dados.', TRUE),
(@questao_instalada_id, 'Copiar, reiniciar, utilizar e depurar.', FALSE),
(@questao_instalada_id, 'Conectar, renderizar, unificar e distribuir.', FALSE),
(@questao_instalada_id, 'Compilar, registrar, atualizar e desenhar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que é uma chave primária em uma tabela relacional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um atributo ou conjunto de atributos que identifica cada registro.', TRUE),
(@questao_instalada_id, 'Uma senha de acesso ao sistema.', FALSE),
(@questao_instalada_id, 'Um campo obrigatoriamente textual.', FALSE),
(@questao_instalada_id, 'Um endereço de uma API externa.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a finalidade da autenticação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Determinar apenas as cores da interface.', FALSE),
(@questao_instalada_id, 'Comprimir arquivos de imagem.', FALSE),
(@questao_instalada_id, 'Ordenar resultados de uma consulta SQL.', FALSE),
(@questao_instalada_id, 'Verificar a identidade de quem solicita acesso.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que significa API RESTful?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma API que obrigatoriamente utiliza XML.', FALSE),
(@questao_instalada_id, 'Uma API que funciona somente em redes locais.', FALSE),
(@questao_instalada_id, 'Uma API projetada segundo restrições arquiteturais REST.', TRUE),
(@questao_instalada_id, 'Uma API sem recursos identificáveis.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Para que serve a documentação de uma API?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o banco de dados.', FALSE),
(@questao_instalada_id, 'Descrever operações, parâmetros, respostas e regras de uso.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de testes.', FALSE),
(@questao_instalada_id, 'Criar automaticamente o hardware do servidor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que é persistência de dados?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar todos os dados ao encerrar a aplicação.', FALSE),
(@questao_instalada_id, 'Manter dados disponíveis além da execução imediata do programa.', TRUE),
(@questao_instalada_id, 'Exibir apenas mensagens temporárias.', FALSE),
(@questao_instalada_id, 'Transformar todo arquivo em imagem.', FALSE);

-- Origem: seeds/modulo_3/questoes_desenvolvimento_sistemas_2_medio.sql

SET @quiz_ds2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento de Sistemas II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a diferença entre autenticação e autorização?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Autenticação confirma identidade; autorização verifica permissões.', TRUE),
(@questao_instalada_id, 'Autenticação define permissões; autorização verifica identidade.', FALSE),
(@questao_instalada_id, 'Ambas apenas criptografam o banco de dados.', FALSE),
(@questao_instalada_id, 'Ambas são sinônimos de validação de JSON.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual propriedade caracteriza uma operação HTTP idempotente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ela sempre cria um novo registro.', FALSE),
(@questao_instalada_id, 'Ela nunca retorna um código de erro.', FALSE),
(@questao_instalada_id, 'Ela obrigatoriamente utiliza o método POST.', FALSE),
(@questao_instalada_id, 'Repeti-la produz o mesmo efeito pretendido no estado do servidor.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual código HTTP é adequado quando o cliente envia JSON sintaticamente inválido?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '200 OK.', FALSE),
(@questao_instalada_id, '201 Created.', FALSE),
(@questao_instalada_id, '400 Bad Request.', TRUE),
(@questao_instalada_id, '304 Not Modified.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual código HTTP indica ausência de credenciais válidas para acessar um recurso protegido?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '403 Forbidden, em qualquer situação.', FALSE),
(@questao_instalada_id, '409 Conflict.', FALSE),
(@questao_instalada_id, '401 Unauthorized.', TRUE),
(@questao_instalada_id, '204 No Content.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual código HTTP é apropriado quando um usuário autenticado não possui permissão?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '201 Created.', FALSE),
(@questao_instalada_id, '403 Forbidden.', TRUE),
(@questao_instalada_id, '301 Moved Permanently.', FALSE),
(@questao_instalada_id, '100 Continue.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Para atualizar parcialmente um recurso em uma API HTTP, qual método é usual?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PATCH.', TRUE),
(@questao_instalada_id, 'HEAD.', FALSE),
(@questao_instalada_id, 'CONNECT.', FALSE),
(@questao_instalada_id, 'TRACE.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é o benefício de utilizar parâmetros em consultas SQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir que o usuário execute qualquer SQL.', FALSE),
(@questao_instalada_id, 'Desativar as restrições de integridade.', FALSE),
(@questao_instalada_id, 'Garantir que todas as consultas usem índices.', FALSE),
(@questao_instalada_id, 'Separar dados do comando e reduzir riscos de injeção de SQL.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que representa uma transação de banco de dados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um único arquivo JSON obrigatório.', FALSE),
(@questao_instalada_id, 'Um tipo de rota HTTP.', FALSE),
(@questao_instalada_id, 'Uma interface visual para consultas.', FALSE),
(@questao_instalada_id, 'Um conjunto de operações tratado como unidade de trabalho.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a função de ROLLBACK em uma transação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar definitivamente todas as alterações.', FALSE),
(@questao_instalada_id, 'Criar um índice em toda tabela.', FALSE),
(@questao_instalada_id, 'Desfazer alterações ainda não confirmadas da transação.', TRUE),
(@questao_instalada_id, 'Excluir o banco de dados completo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Em uma API paginada, para que serve um parâmetro de limite?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir a senha do usuário.', FALSE),
(@questao_instalada_id, 'Controlar a quantidade máxima de itens retornados por página.', TRUE),
(@questao_instalada_id, 'Indicar o formato de uma imagem.', FALSE),
(@questao_instalada_id, 'Escolher a linguagem do servidor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a principal utilidade do OpenAPI?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrever de forma padronizada o contrato de uma API HTTP.', TRUE),
(@questao_instalada_id, 'Substituir o protocolo HTTP.', FALSE),
(@questao_instalada_id, 'Armazenar permanentemente os dados de produção.', FALSE),
(@questao_instalada_id, 'Gerar energia para servidores.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Por que validar os dados recebidos por uma API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para rejeitar entradas inválidas antes de executar operações.', TRUE),
(@questao_instalada_id, 'Para garantir que qualquer entrada seja aceita.', FALSE),
(@questao_instalada_id, 'Para remover a necessidade de autenticação.', FALSE),
(@questao_instalada_id, 'Para impedir toda falha de infraestrutura.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a finalidade de um middleware em um servidor web?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir fisicamente o roteador.', FALSE),
(@questao_instalada_id, 'Criar somente arquivos CSS.', FALSE),
(@questao_instalada_id, 'Converter automaticamente SQL em HTML.', FALSE),
(@questao_instalada_id, 'Executar lógica intermediária no processamento de requisições.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a diferença entre PUT e PATCH no uso comum de APIs?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PUT é apenas leitura; PATCH é apenas exclusão.', FALSE),
(@questao_instalada_id, 'Ambos servem exclusivamente para autenticação.', FALSE),
(@questao_instalada_id, 'PUT representa substituição do recurso; PATCH, alteração parcial.', TRUE),
(@questao_instalada_id, 'PATCH sempre substitui integralmente o recurso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é a função de uma chave estrangeira?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criptografar todos os registros.', FALSE),
(@questao_instalada_id, 'Garantir referência válida a uma chave da tabela relacionada.', TRUE),
(@questao_instalada_id, 'Criar uma cópia automática de cada tabela.', FALSE),
(@questao_instalada_id, 'Definir a porta HTTP da aplicação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que significa o código HTTP 409 Conflict?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O servidor concluiu a criação sem conflito.', FALSE),
(@questao_instalada_id, 'A operação conflita com o estado atual do recurso.', TRUE),
(@questao_instalada_id, 'O conteúdo não foi modificado por cache.', FALSE),
(@questao_instalada_id, 'A conexão foi estabelecida por WebSocket.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual prática é adequada para armazenar senhas de usuários?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar hashes produzidos por algoritmo apropriado para senhas.', TRUE),
(@questao_instalada_id, 'Guardar senhas em texto puro para facilitar recuperação.', FALSE),
(@questao_instalada_id, 'Usar apenas codificação Base64 como proteção.', FALSE),
(@questao_instalada_id, 'Enviar a senha de todos os usuários em cada resposta.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que é um teste de integração de API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um teste restrito à cor dos botões.', FALSE),
(@questao_instalada_id, 'Um teste que nunca utiliza banco de dados.', FALSE),
(@questao_instalada_id, 'Um teste executado somente antes da escrita do código.', FALSE),
(@questao_instalada_id, 'Um teste que verifica a interação entre componentes reais ou integrados.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'Qual é o objetivo do tratamento centralizado de erros?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Transformar qualquer erro em resposta 200.', FALSE),
(@questao_instalada_id, 'Expor detalhes internos completos aos clientes.', FALSE),
(@questao_instalada_id, 'Padronizar respostas e reduzir duplicação no tratamento de falhas.', TRUE),
(@questao_instalada_id, 'Ignorar exceções sem registrar informações.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_ds2_id, 'O que é versionamento de API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A troca diária obrigatória do domínio.', FALSE),
(@questao_instalada_id, 'A exclusão automática de todos os endpoints.', FALSE),
(@questao_instalada_id, 'Uma estratégia para evoluir contratos e gerenciar compatibilidade.', TRUE),
(@questao_instalada_id, 'O aumento da versão do sistema operacional.', FALSE);

-- Origem: seeds/modulo_3/questoes_linguagem_dificil.sql

SET @quiz_linguagem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Linguagem, Trabalho e Tecnologia'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um requisito diz: “O sistema deve responder rapidamente”. Qual reescrita torna o critério verificável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O sistema precisa superar qualquer concorrente.', FALSE),
(@questao_instalada_id, 'O sistema deve ser muito rápido sempre.', FALSE),
(@questao_instalada_id, 'Em 95% das consultas, a resposta deve ocorrer em até 2 segundos, sob carga definida.', TRUE),
(@questao_instalada_id, 'A resposta deve parecer imediata ao usuário.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um relatório compara dois testes com amostras de tamanhos diferentes. Qual prática evita uma conclusão enganosa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comparar apenas o maior número absoluto.', FALSE),
(@questao_instalada_id, 'Ocultar o total de casos observados.', FALSE),
(@questao_instalada_id, 'Apresentar valores absolutos e proporções, informando o tamanho de cada amostra.', TRUE),
(@questao_instalada_id, 'Escolher somente o teste com melhor resultado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Ao elaborar um parecer técnico com evidências contraditórias, qual conduta é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Explicitar divergências, limitações e critérios usados na análise.', TRUE),
(@questao_instalada_id, 'Afirmar certeza sem examinar as fontes.', FALSE),
(@questao_instalada_id, 'Tratar a primeira evidência como definitiva.', FALSE),
(@questao_instalada_id, 'Omitir dados que contrariem a hipótese inicial.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual argumento evita a falácia de generalização apressada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um teste passou; não há defeitos possíveis.', FALSE),
(@questao_instalada_id, 'Três usuários reclamaram; todos rejeitam o produto.', FALSE),
(@questao_instalada_id, 'Uma falha ocorreu; o sistema nunca funciona.', FALSE),
(@questao_instalada_id, 'Os três casos analisados sugerem uma tendência, mas a amostra não permite generalização.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Uma equipe precisa comunicar uma vulnerabilidade ainda não corrigida. Qual texto equilibra precisão e responsabilidade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Divulgaremos credenciais de teste para provar o problema.', FALSE),
(@questao_instalada_id, 'Identificamos uma falha em investigação; o acesso afetado foi restringido e novas orientações serão divulgadas.', TRUE),
(@questao_instalada_id, 'A falha não importa e ninguém deve ser informado.', FALSE),
(@questao_instalada_id, 'O sistema é totalmente seguro, apesar da falha conhecida.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual afirmação diferencia correlação de causalidade de maneira correta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma causa sempre produz correlação perfeita.', FALSE),
(@questao_instalada_id, 'Toda correlação demonstra relação de causa e efeito.', FALSE),
(@questao_instalada_id, 'Duas variáveis podem variar juntas sem que uma seja necessariamente a causa da outra.', TRUE),
(@questao_instalada_id, 'Se não há correlação, as variáveis são idênticas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um documento contém “O aplicativo enviará notificações aos usuários cadastrados quando estiverem ativos”. Como eliminar a ambiguidade se quem deve estar ativo é o aplicativo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Quando estiverem ativos, as notificações serão enviadas.', FALSE),
(@questao_instalada_id, 'Quando o aplicativo estiver ativo, enviará notificações aos usuários cadastrados.', TRUE),
(@questao_instalada_id, 'O aplicativo notificará os usuários ativos quando estiver ativo.', FALSE),
(@questao_instalada_id, 'O aplicativo enviará notificações quando eles estiverem ativos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual redação diferencia corretamente escopo e limitação em um projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Escopo e limitação significam a mesma coisa.', FALSE),
(@questao_instalada_id, 'O escopo inclui autenticação; a integração com sistemas legados fica fora desta entrega.', TRUE),
(@questao_instalada_id, 'O escopo é fazer tudo, sem exceções.', FALSE),
(@questao_instalada_id, 'Limitações são tarefas já concluídas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em uma proposta de melhoria, qual estrutura argumentativa é mais consistente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Problema demonstrado, evidências, alternativa proposta e impactos esperados.', TRUE),
(@questao_instalada_id, 'Solução escolhida, sem problema nem critérios.', FALSE),
(@questao_instalada_id, 'Opinião pessoal, slogan e conclusão sem dados.', FALSE),
(@questao_instalada_id, 'Crítica aos colegas, seguida de uma exigência.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um gráfico tem eixo vertical começando em 98, e valores de 99 a 101. Qual cuidado interpretativo é essencial?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Afirmar que houve crescimento de 100%.', FALSE),
(@questao_instalada_id, 'Ocultar a escala para destacar a tendência.', FALSE),
(@questao_instalada_id, 'Informar a escala truncada, pois ela pode ampliar visualmente pequenas diferenças.', TRUE),
(@questao_instalada_id, 'Tratar a diferença visual como prova de causalidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Ao redigir uma instrução de recuperação de dados, qual detalhe reduz o risco de interpretação inadequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar “faça o necessário” em todas as etapas.', FALSE),
(@questao_instalada_id, 'Explicitar pré-requisitos, etapas, verificações e condições para interromper o procedimento.', TRUE),
(@questao_instalada_id, 'Misturar procedimentos alternativos sem identificação.', FALSE),
(@questao_instalada_id, 'Omitir alertas para encurtar o texto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual escolha fortalece a credibilidade de uma análise sobre desempenho de software?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Omitir a versão do sistema testado.', FALSE),
(@questao_instalada_id, 'Descrever ambiente, métricas, método de coleta e limitações dos resultados.', TRUE),
(@questao_instalada_id, 'Usar depoimentos como substitutos de toda medição.', FALSE),
(@questao_instalada_id, 'Informar apenas a melhor medição obtida.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em uma análise comparativa, qual critério ajuda a evitar uma falsa equivalência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar métricas diferentes para favorecer uma opção.', FALSE),
(@questao_instalada_id, 'Dar o mesmo peso a qualquer alegação sem evidências.', FALSE),
(@questao_instalada_id, 'Ignorar diferenças relevantes de contexto.', FALSE),
(@questao_instalada_id, 'Comparar soluções segundo os mesmos requisitos e condições de teste.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um texto afirma: “A equipe implementou testes; portanto, o software não tem defeitos”. Qual é a falha argumentativa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A conclusão absoluta não decorre da existência de testes.', TRUE),
(@questao_instalada_id, 'Testes nunca fornecem evidências de qualidade.', FALSE),
(@questao_instalada_id, 'A palavra “equipe” torna o texto informal.', FALSE),
(@questao_instalada_id, 'O uso de conectivo conclusivo é sempre proibido.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual estratégia é mais adequada para documentar uma decisão arquitetural contestada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Trocar a justificativa por uma frase motivacional.', FALSE),
(@questao_instalada_id, 'Registrar alternativas, critérios, evidências, decisão e consequências.', TRUE),
(@questao_instalada_id, 'Excluir as alternativas descartadas sem justificativa.', FALSE),
(@questao_instalada_id, 'Registrar somente o nome de quem venceu a discussão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Um relatório técnico cita uma estatística sem indicar período nem população. Qual é o principal problema?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A ausência de período torna o número necessariamente falso.', FALSE),
(@questao_instalada_id, 'Toda estatística precisa ser apresentada apenas por gráfico.', FALSE),
(@questao_instalada_id, 'O uso de números é inadequado em relatórios.', FALSE),
(@questao_instalada_id, 'Falta contexto para interpretar a abrangência e a validade do indicador.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Ao sintetizar entrevistas com usuários, qual prática preserva melhor a fidelidade dos resultados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Excluir relatos que revelem divergências.', FALSE),
(@questao_instalada_id, 'Reescrever todas as falas como se fossem opiniões da equipe.', FALSE),
(@questao_instalada_id, 'Distinguir falas dos participantes, interpretação da equipe e conclusões.', TRUE),
(@questao_instalada_id, 'Apresentar inferências como citações literais.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual frase apresenta uma recomendação condicionada a evidências, sem extrapolação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todo problema de desempenho se resolve com cache.', FALSE),
(@questao_instalada_id, 'O cache é certamente a causa de qualquer lentidão.', FALSE),
(@questao_instalada_id, 'Se o teste de carga confirmar o gargalo, recomenda-se revisar o mecanismo de cache.', TRUE),
(@questao_instalada_id, 'O teste é desnecessário porque a solução já foi escolhida.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Uma especificação afirma “o sistema nunca perderá dados”. Qual alternativa comunica melhor uma meta verificável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O sistema será infalível em qualquer circunstância.', FALSE),
(@questao_instalada_id, 'A equipe garantirá confiabilidade total sem testes.', FALSE),
(@questao_instalada_id, 'A perda de dados será impossível por definição.', FALSE),
(@questao_instalada_id, 'Após falha simulada, a restauração deverá recuperar dados até o último ponto de backup definido.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em uma apresentação de resultados negativos de um projeto, qual postura demonstra rigor técnico?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Relatar os resultados, investigar causas possíveis e propor próximos testes.', TRUE),
(@questao_instalada_id, 'Modificar os números para aproximá-los da meta.', FALSE),
(@questao_instalada_id, 'Atribuir o insucesso a uma pessoa sem evidências.', FALSE),
(@questao_instalada_id, 'Excluir os resultados para preservar a imagem da equipe.', FALSE);

-- Origem: seeds/modulo_3/questoes_linguagem_facil.sql

SET @quiz_linguagem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Linguagem, Trabalho e Tecnologia'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a finalidade principal de um texto instrucional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrever emoções pessoais.', FALSE),
(@questao_instalada_id, 'Orientar a execução de uma tarefa.', TRUE),
(@questao_instalada_id, 'Narrar uma história fictícia.', FALSE),
(@questao_instalada_id, 'Defender uma opinião política.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em um e-mail profissional, qual assunto é mais informativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Solicitação de revisão do relatório mensal', TRUE),
(@questao_instalada_id, 'Uma coisa', FALSE),
(@questao_instalada_id, 'Oi', FALSE),
(@questao_instalada_id, 'Importante!!!', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual elemento apresenta a ideia central de um parágrafo argumentativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A numeração das páginas.', FALSE),
(@questao_instalada_id, 'A assinatura do remetente.', FALSE),
(@questao_instalada_id, 'A frase que expressa a tese ou argumento principal.', TRUE),
(@questao_instalada_id, 'A data de impressão.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a função de um título em um relatório?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apresentar a senha do sistema.', FALSE),
(@questao_instalada_id, 'Indicar claramente o tema do documento.', TRUE),
(@questao_instalada_id, 'Substituir todas as conclusões.', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de referências.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'O que caracteriza a linguagem formal em um contexto profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Adequação à norma-padrão e à situação comunicativa.', TRUE),
(@questao_instalada_id, 'Ausência de pontuação.', FALSE),
(@questao_instalada_id, 'Emprego constante de abreviações informais.', FALSE),
(@questao_instalada_id, 'Uso obrigatório de gírias.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual documento registra decisões e encaminhamentos de uma reunião?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Convite.', FALSE),
(@questao_instalada_id, 'Currículo.', FALSE),
(@questao_instalada_id, 'Cartaz publicitário.', FALSE),
(@questao_instalada_id, 'Ata.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em um texto, qual é a função do ponto de interrogação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Encerrar sempre uma ordem.', FALSE),
(@questao_instalada_id, 'Indicar uma lista de itens.', FALSE),
(@questao_instalada_id, 'Introduzir uma citação longa.', FALSE),
(@questao_instalada_id, 'Marcar uma pergunta direta.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'O que é o destinatário de uma mensagem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O arquivo anexado.', FALSE),
(@questao_instalada_id, 'O aplicativo usado para escrevê-la.', FALSE),
(@questao_instalada_id, 'A pessoa ou grupo a quem ela se dirige.', TRUE),
(@questao_instalada_id, 'A data em que foi enviada.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é o objetivo de revisar um texto antes do envio?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir fatos por opiniões.', FALSE),
(@questao_instalada_id, 'Aumentar o tamanho sem necessidade.', FALSE),
(@questao_instalada_id, 'Eliminar todas as informações técnicas.', FALSE),
(@questao_instalada_id, 'Corrigir problemas de clareza, ortografia e coerência.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual alternativa apresenta uma saudação adequada a um e-mail formal?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'E aí, galera!', FALSE),
(@questao_instalada_id, 'Fala, pessoal!!!', FALSE),
(@questao_instalada_id, 'Salve, turma!', FALSE),
(@questao_instalada_id, 'Prezada equipe,', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'O que é uma fonte de informação em uma pesquisa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O nome da pasta do computador.', FALSE),
(@questao_instalada_id, 'A origem dos dados ou das ideias consultadas.', TRUE),
(@questao_instalada_id, 'A cor usada no documento.', FALSE),
(@questao_instalada_id, 'O tamanho da letra no editor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual recurso organiza informações em linhas e colunas?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Rodapé.', FALSE),
(@questao_instalada_id, 'Tabela.', TRUE),
(@questao_instalada_id, 'Epígrafe.', FALSE),
(@questao_instalada_id, 'Saudação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em uma apresentação oral, qual prática facilita a compreensão?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Organizar as ideias em sequência lógica.', TRUE),
(@questao_instalada_id, 'Ler muito rapidamente.', FALSE),
(@questao_instalada_id, 'Mudar de assunto sem transição.', FALSE),
(@questao_instalada_id, 'Usar termos desconhecidos sem explicar.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a função de uma conclusão em um texto argumentativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir todos os exemplos por imagens.', FALSE),
(@questao_instalada_id, 'Retomar a discussão e sintetizar o posicionamento.', TRUE),
(@questao_instalada_id, 'Apagar a tese apresentada.', FALSE),
(@questao_instalada_id, 'Introduzir um tema sem relação.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual documento costuma apresentar formação e experiência profissional?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manual de instalação.', FALSE),
(@questao_instalada_id, 'Currículo.', TRUE),
(@questao_instalada_id, 'Nota fiscal.', FALSE),
(@questao_instalada_id, 'Ata de reunião.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a finalidade de uma legenda em um gráfico?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o título do trabalho.', FALSE),
(@questao_instalada_id, 'Identificar o significado de elementos visuais.', TRUE),
(@questao_instalada_id, 'Alterar os dados medidos.', FALSE),
(@questao_instalada_id, 'Esconder a origem dos números.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'O que é uma sigla?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um erro obrigatório de ortografia.', FALSE),
(@questao_instalada_id, 'Uma palavra usada apenas em poesia.', FALSE),
(@questao_instalada_id, 'Uma frase sem verbo.', FALSE),
(@questao_instalada_id, 'Forma abreviada composta, em geral, por letras iniciais.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a função de um parágrafo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Agrupar ideias relacionadas em uma unidade textual.', TRUE),
(@questao_instalada_id, 'Impedir a divisão do texto.', FALSE),
(@questao_instalada_id, 'Eliminar sinais de pontuação.', FALSE),
(@questao_instalada_id, 'Substituir todas as frases por tópicos.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é o objetivo de uma comunicação objetiva?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Omitir os dados essenciais.', FALSE),
(@questao_instalada_id, 'Transmitir a informação com clareza e sem excessos.', TRUE),
(@questao_instalada_id, 'Usar frases deliberadamente vagas.', FALSE),
(@questao_instalada_id, 'Repetir a mesma ideia sem necessidade.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a finalidade de citar uma fonte em um trabalho?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que todo conteúdo esteja correto.', FALSE),
(@questao_instalada_id, 'Dispensar a leitura do material.', FALSE),
(@questao_instalada_id, 'Identificar a origem de informações utilizadas.', TRUE),
(@questao_instalada_id, 'Ocultar o autor da informação.', FALSE);

-- Origem: seeds/modulo_3/questoes_linguagem_medio.sql

SET @quiz_linguagem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Linguagem, Trabalho e Tecnologia'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual reescrita elimina a ambiguidade de “O gerente avisou ao analista que seu relatório estava incompleto”, quando o relatório é do analista?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O gerente avisou ao analista que o relatório do analista estava incompleto.', TRUE),
(@questao_instalada_id, 'O gerente avisou que o relatório dele estava incompleto.', FALSE),
(@questao_instalada_id, 'O gerente avisou ao analista que seu relatório continuava incompleto.', FALSE),
(@questao_instalada_id, 'O gerente, com seu relatório, avisou ao analista.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual conectivo expressa oposição entre duas ideias?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Portanto.', FALSE),
(@questao_instalada_id, 'Porque.', FALSE),
(@questao_instalada_id, 'Entretanto.', TRUE),
(@questao_instalada_id, 'Além disso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual conectivo introduz uma conclusão decorrente do que foi exposto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Contudo.', FALSE),
(@questao_instalada_id, 'Portanto.', TRUE),
(@questao_instalada_id, 'Embora.', FALSE),
(@questao_instalada_id, 'Enquanto.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual trecho é mais adequado para relatar um incidente técnico sem atribuir culpa antes da investigação?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Com certeza a equipe de rede causou a falha.', FALSE),
(@questao_instalada_id, 'O serviço ficou indisponível às 14h; a causa ainda está em análise.', TRUE),
(@questao_instalada_id, 'O sistema parou por motivos absurdos.', FALSE),
(@questao_instalada_id, 'O erro aconteceu porque alguém foi descuidado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em um relatório, qual frase diferencia fato observado de hipótese?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A hipótese foi comprovada apenas porque parece provável.', FALSE),
(@questao_instalada_id, 'O log registrou cinco falhas; suspeita-se de instabilidade na conexão.', TRUE),
(@questao_instalada_id, 'A conexão falhou, logo o fornecedor é culpado.', FALSE),
(@questao_instalada_id, 'O servidor está ruim e isso é óbvio.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual organização é mais adequada para um relatório técnico de diagnóstico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Contexto, procedimento, resultados e conclusão.', TRUE),
(@questao_instalada_id, 'Conclusão, saudação, propaganda e assinatura.', FALSE),
(@questao_instalada_id, 'Anexos, despedida, slogan e introdução.', FALSE),
(@questao_instalada_id, 'Resultados, piadas, opiniões e título.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual frase utiliza linguagem inclusiva e profissional ao orientar uma equipe?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A equipe que não entender é incompetente.', FALSE),
(@questao_instalada_id, 'Só os funcionários mais antigos precisam saber.', FALSE),
(@questao_instalada_id, 'A orientação vale apenas para quem concordar.', FALSE),
(@questao_instalada_id, 'Todas as pessoas da equipe devem receber as instruções.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Ao parafrasear uma ideia de outra fonte, qual procedimento é correto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Trocar poucas palavras e omitir a referência.', FALSE),
(@questao_instalada_id, 'Atribuir a ideia a si mesmo.', FALSE),
(@questao_instalada_id, 'Reformular com palavras próprias e indicar a fonte.', TRUE),
(@questao_instalada_id, 'Copiar integralmente sem aspas nem crédito.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual frase apresenta concordância verbal adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Os resultado da pesquisa foram apresentado ontem.', FALSE),
(@questao_instalada_id, 'Os resultados da pesquisa foram apresentados ontem.', TRUE),
(@questao_instalada_id, 'Os resultados da pesquisa foi apresentado ontem.', FALSE),
(@questao_instalada_id, 'Os resultados da pesquisa foi apresentados ontem.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual alternativa emprega pontuação adequada para introduzir uma enumeração?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O relatório apresenta três tópicos; contexto, método e resultados.', FALSE),
(@questao_instalada_id, 'O relatório apresenta três tópicos: contexto, método e resultados.', TRUE),
(@questao_instalada_id, 'O relatório apresenta: três tópicos contexto método e resultados.', FALSE),
(@questao_instalada_id, 'O relatório apresenta três tópicos? contexto, método e resultados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a melhor forma de comunicar um prazo com precisão?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Envie logo que possível.', FALSE),
(@questao_instalada_id, 'Preciso disso em breve.', FALSE),
(@questao_instalada_id, 'Envie a versão revisada até 16 de outubro, às 17h, horário de Brasília.', TRUE),
(@questao_instalada_id, 'Mande em algum momento da semana.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual trecho mantém um tom adequado ao solicitar correção de um documento?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Isso está horrível, refaça.', FALSE),
(@questao_instalada_id, 'Poderia revisar os valores da tabela 2, por favor?', TRUE),
(@questao_instalada_id, 'Não vou explicar; descubra sozinho.', FALSE),
(@questao_instalada_id, 'Você errou tudo na tabela 2.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual estratégia torna uma apresentação técnica mais acessível a um público não especializado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a quantidade de jargões.', FALSE),
(@questao_instalada_id, 'Excluir o objetivo da apresentação.', FALSE),
(@questao_instalada_id, 'Explicar termos técnicos e usar exemplos pertinentes.', TRUE),
(@questao_instalada_id, 'Usar apenas siglas sem defini-las.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual frase separa corretamente uma recomendação de um resultado medido?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A taxa de erro foi de 3%, provando negligência.', FALSE),
(@questao_instalada_id, 'A taxa de erro foi de 3%; recomenda-se investigar os registros.', TRUE),
(@questao_instalada_id, 'Investigar registros é o mesmo que medir 3%.', FALSE),
(@questao_instalada_id, 'A recomendação é um dado coletado pelo sistema.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual é a função de uma referência bibliográfica?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o desenvolvimento do texto.', FALSE),
(@questao_instalada_id, 'Confirmar automaticamente a veracidade do conteúdo.', FALSE),
(@questao_instalada_id, 'Indicar somente o número de páginas escritas.', FALSE),
(@questao_instalada_id, 'Permitir a identificação da obra consultada.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual abordagem é apropriada ao resumir um artigo técnico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Omitir resultados que contrariem a opinião pessoal.', FALSE),
(@questao_instalada_id, 'Copiar apenas frases isoladas sem contexto.', FALSE),
(@questao_instalada_id, 'Preservar as ideias principais sem distorcer o sentido.', TRUE),
(@questao_instalada_id, 'Acrescentar conclusões que o autor não apresentou.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual recurso melhora a coesão ao evitar repetição excessiva de um termo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar referências pronominais claras e sinônimos adequados.', TRUE),
(@questao_instalada_id, 'Trocar o assunto a cada frase.', FALSE),
(@questao_instalada_id, 'Eliminar todos os conectivos.', FALSE),
(@questao_instalada_id, 'Usar pronomes sem antecedente identificável.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual frase expressa relação de causa de forma explícita?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O envio atrasou, por outro lado a conexão foi interrompida.', FALSE),
(@questao_instalada_id, 'O envio atrasou porque a conexão foi interrompida.', TRUE),
(@questao_instalada_id, 'O envio atrasou, entretanto a conexão foi interrompida.', FALSE),
(@questao_instalada_id, 'O envio atrasou, além disso a conexão foi interrompida.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Em uma reunião, qual pergunta favorece o esclarecimento de um requisito ambíguo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Podemos deixar esse detalhe para depois, sem registrar?', FALSE),
(@questao_instalada_id, 'Todo mundo já entendeu, certo?', FALSE),
(@questao_instalada_id, 'Não precisamos definir critérios, correto?', FALSE),
(@questao_instalada_id, 'O que significa “resposta rápida” em segundos, neste projeto?', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_linguagem_id, 'Qual registro é mais útil para acompanhar uma tarefa atribuída em reunião?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma impressão geral sem datas.', FALSE),
(@questao_instalada_id, 'Apenas o primeiro nome do participante.', FALSE),
(@questao_instalada_id, 'Somente o título da reunião.', FALSE),
(@questao_instalada_id, 'Responsável, atividade, prazo e situação.', TRUE);

-- Origem: seeds/modulo_3/questoes_mobile_2_dificil.sql

SET @quiz_mobile2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como evitar que respostas antigas de buscas sobrescrevam resultados mais recentes?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ordenar respostas pela quantidade de caracteres', FALSE),
(@questao_instalada_id, 'Associar cada resposta à busca vigente ou cancelar requisições anteriores', TRUE),
(@questao_instalada_id, 'Desabilitar todas as pesquisas futuras', FALSE),
(@questao_instalada_id, 'Aplicar sempre o primeiro resultado recebido', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual cuidado é necessário ao sincronizar alterações feitas offline?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir estratégia para detectar e resolver conflitos', TRUE),
(@questao_instalada_id, 'Ignorar identificadores dos registros', FALSE),
(@questao_instalada_id, 'Assumir que todos os dispositivos têm a mesma versão', FALSE),
(@questao_instalada_id, 'Sobrescrever sempre os dados remotos sem verificação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o risco de guardar um segredo de API privado dentro do aplicativo distribuído?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O segredo se torna automaticamente inacessível', FALSE),
(@questao_instalada_id, 'O aplicativo deixa de usar HTTPS', FALSE),
(@questao_instalada_id, 'O servidor passa a validar qualquer usuário', FALSE),
(@questao_instalada_id, 'O segredo pode ser extraído do pacote por terceiros', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como evitar cadastros duplicados quando uma requisição é reenviada após timeout?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover o identificador do usuário', FALSE),
(@questao_instalada_id, 'Usar chave de idempotência ou regra de unicidade no servidor', TRUE),
(@questao_instalada_id, 'Trocar o tema visual antes do envio', FALSE),
(@questao_instalada_id, 'Gerar um novo cadastro em cada tentativa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o objetivo de usar refresh token quando a arquitetura o prevê?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Tornar o token de acesso permanente', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de revogação', FALSE),
(@questao_instalada_id, 'Obter novos tokens de acesso sem exigir login completo a cada expiração', TRUE),
(@questao_instalada_id, 'Publicar credenciais no repositório', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual prática ajuda a proteger dados sensíveis exibidos em logs mobile?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Exibir tokens em mensagens de erro', FALSE),
(@questao_instalada_id, 'Remover ou mascarar credenciais e informações pessoais', TRUE),
(@questao_instalada_id, 'Registrar o corpo completo de toda autenticação', FALSE),
(@questao_instalada_id, 'Armazenar senhas para depuração', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Por que a API deve impor autorização por recurso e não apenas validar o login?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todo usuário autenticado é administrador', FALSE),
(@questao_instalada_id, 'Um usuário autenticado não deve acessar dados de outro sem permissão', TRUE),
(@questao_instalada_id, 'A autorização é responsabilidade exclusiva da interface', FALSE),
(@questao_instalada_id, 'O aplicativo conhece todos os direitos de acesso', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual abordagem melhora o desempenho de uma lista extensa no mobile?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Renderizar itens sob demanda com componentes apropriados', TRUE),
(@questao_instalada_id, 'Carregar imagens originais sem dimensionamento', FALSE),
(@questao_instalada_id, 'Construir todos os itens repetidamente a cada frame', FALSE),
(@questao_instalada_id, 'Bloquear a interface durante a rolagem', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como lidar com mudanças incompatíveis no contrato de uma API?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Planejar versionamento ou migração coordenada entre cliente e servidor', TRUE),
(@questao_instalada_id, 'Presumir que clientes antigos sempre funcionarão', FALSE),
(@questao_instalada_id, 'Ignorar as alterações até ocorrer erro', FALSE),
(@questao_instalada_id, 'Trocar apenas o ícone do aplicativo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que deve ser verificado antes de enviar uma localização em segundo plano?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permissões, finalidade legítima e regras da plataforma', TRUE),
(@questao_instalada_id, 'Somente o idioma do teclado', FALSE),
(@questao_instalada_id, 'O nome do arquivo de configuração', FALSE),
(@questao_instalada_id, 'A quantidade de aplicativos instalados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual estratégia permite investigar falhas intermitentes em produção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Desativar todos os controles de acesso', FALSE),
(@questao_instalada_id, 'Exibir stack traces completos ao usuário', FALSE),
(@questao_instalada_id, 'Salvar senhas para reproduzir erros', FALSE),
(@questao_instalada_id, 'Registrar eventos técnicos com identificadores de correlação sem expor dados sensíveis', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Uma operação de pagamento pode ser repetida após timeout sem saber se o servidor concluiu. Qual é a solução mais robusta?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Repetir a cobrança com um novo identificador a cada tentativa', FALSE),
(@questao_instalada_id, 'Enviar uma chave de idempotência reconhecida pelo servidor', TRUE),
(@questao_instalada_id, 'Desativar a criptografia para reduzir latência', FALSE),
(@questao_instalada_id, 'Considerar sempre que o pagamento falhou', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Um aplicativo mantém dados offline e recebe atualizações concorrentes. O que é necessário para evitar perda silenciosa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar sempre a última gravação local sem comparação', FALSE),
(@questao_instalada_id, 'Substituir identificadores por índices de lista', FALSE),
(@questao_instalada_id, 'Controle de versão dos registros e política explícita de resolução de conflitos', TRUE),
(@questao_instalada_id, 'Descartar atualizações remotas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual falha ocorre quando o aplicativo aceita qualquer certificado TLS apresentado pelo servidor?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O banco local deixa de funcionar', FALSE),
(@questao_instalada_id, 'A API passa a exigir autenticação multifator', FALSE),
(@questao_instalada_id, 'O tráfego se torna automaticamente mais rápido', FALSE),
(@questao_instalada_id, 'A comunicação fica vulnerável a interceptação por terceiros', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como implementar logout quando tokens de acesso podem continuar válidos por algum tempo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar somente o texto do nome na interface', FALSE),
(@questao_instalada_id, 'Limpar credenciais locais e adotar revogação ou expiração adequada no servidor', TRUE),
(@questao_instalada_id, 'Exibir a tela inicial sem alterar a sessão', FALSE),
(@questao_instalada_id, 'Manter o token no armazenamento seguro indefinidamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Uma requisição retorna 200, mas o JSON não contém um campo obrigatório. Qual tratamento é mais seguro?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Validar o contrato de dados e tratar a resposta como incompatível', TRUE),
(@questao_instalada_id, 'Acessar o campo sem verificação', FALSE),
(@questao_instalada_id, 'Salvar a resposta bruta como credencial', FALSE),
(@questao_instalada_id, 'Considerar que o dado ausente é sempre zero', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Em sincronização incremental, qual é o cuidado ao usar apenas o horário do dispositivo como referência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'A rede garante sincronização perfeita dos relógios', FALSE),
(@questao_instalada_id, 'O fuso horário elimina conflitos de gravação', FALSE),
(@questao_instalada_id, 'Horários locais são sempre idênticos', FALSE),
(@questao_instalada_id, 'Relógios podem divergir; prefira marcadores ou versões definidos pelo servidor', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual abordagem reduz vazamento de dados em notificações exibidas na tela bloqueada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Incluir tokens e senhas para facilitar o acesso', FALSE),
(@questao_instalada_id, 'Evitar conteúdo sensível e respeitar configurações de privacidade', TRUE),
(@questao_instalada_id, 'Exibir todos os dados pessoais na prévia', FALSE),
(@questao_instalada_id, 'Ignorar a política do sistema operacional', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como garantir que um upload grande não precise recomeçar sempre após uma interrupção?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converter o arquivo em texto sem validação', FALSE),
(@questao_instalada_id, 'Adotar upload retomável em partes com controle de progresso e integridade', TRUE),
(@questao_instalada_id, 'Remover os limites de tamanho no servidor', FALSE),
(@questao_instalada_id, 'Enviar o arquivo inteiro em laço sem confirmação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual prática reduz o risco de regressões na integração entre versões do aplicativo e da API?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alterar endpoints sem comunicação', FALSE),
(@questao_instalada_id, 'Validar apenas a versão mais recente do servidor', FALSE),
(@questao_instalada_id, 'Manter testes de contrato e compatibilidade para versões ainda suportadas', TRUE),
(@questao_instalada_id, 'Testar somente a aparência da tela inicial', FALSE);

-- Origem: seeds/modulo_3/questoes_mobile_2_facil.sql

SET @quiz_mobile2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é a finalidade de consumir uma API em um aplicativo mobile?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a memória física', FALSE),
(@questao_instalada_id, 'Trocar o sistema operacional', FALSE),
(@questao_instalada_id, 'Obter ou enviar dados a um serviço externo', TRUE),
(@questao_instalada_id, 'Substituir a tela do aparelho', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual método HTTP é normalmente usado para consultar um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DELETE', FALSE),
(@questao_instalada_id, 'GET', TRUE),
(@questao_instalada_id, 'PATCH', FALSE),
(@questao_instalada_id, 'POST', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual formato é comum na troca de dados entre aplicativos e APIs?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'PNG', FALSE),
(@questao_instalada_id, 'PDF', FALSE),
(@questao_instalada_id, 'JSON', TRUE),
(@questao_instalada_id, 'MP3', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Para que serve a permissão de câmera em um aplicativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Autorizar o acesso à câmera do dispositivo', TRUE),
(@questao_instalada_id, 'Criar uma conta no servidor', FALSE),
(@questao_instalada_id, 'Habilitar automaticamente o GPS', FALSE),
(@questao_instalada_id, 'Ativar o modo avião', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que significa persistir dados localmente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar os dados ao fechar a tela', FALSE),
(@questao_instalada_id, 'Enviar todos os dados para impressão', FALSE),
(@questao_instalada_id, 'Manter informações armazenadas entre execuções', TRUE),
(@questao_instalada_id, 'Reiniciar o aplicativo a cada toque', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é a finalidade de uma tela de login?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Medir o brilho da tela', FALSE),
(@questao_instalada_id, 'Instalar atualizações do sistema', FALSE),
(@questao_instalada_id, 'Identificar e autenticar quem tenta acessar a aplicação', TRUE),
(@questao_instalada_id, 'Formatar o armazenamento', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual recurso permite apresentar avisos ao usuário fora da tela atual do app?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Índices SQL', FALSE),
(@questao_instalada_id, 'Notificações', TRUE),
(@questao_instalada_id, 'Comentários de código', FALSE),
(@questao_instalada_id, 'Variáveis locais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que é uma resposta HTTP 404?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O usuário foi autenticado', FALSE),
(@questao_instalada_id, 'O servidor iniciou a conexão', FALSE),
(@questao_instalada_id, 'O recurso solicitado não foi encontrado', TRUE),
(@questao_instalada_id, 'A operação foi concluída com sucesso', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Por que usar HTTPS na comunicação com a API?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Proteger os dados em trânsito com criptografia', TRUE),
(@questao_instalada_id, 'Guardar senhas em texto puro', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de autenticação', FALSE),
(@questao_instalada_id, 'Impedir qualquer erro de programação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é a função do GPS em um aplicativo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir a conexão com a internet', FALSE),
(@questao_instalada_id, 'Aumentar a resolução da câmera', FALSE),
(@questao_instalada_id, 'Fornecer informações de localização quando autorizado', TRUE),
(@questao_instalada_id, 'Criptografar o banco local', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Em Flutter, qual widget costuma exibir uma lista de itens rolável?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Icon', FALSE),
(@questao_instalada_id, 'ListView', TRUE),
(@questao_instalada_id, 'Padding', FALSE),
(@questao_instalada_id, 'Text', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual linguagem é utilizada no desenvolvimento com Flutter?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'SQL', FALSE),
(@questao_instalada_id, 'Dart', TRUE),
(@questao_instalada_id, 'Bash', FALSE),
(@questao_instalada_id, 'HTML', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que é um token de acesso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma credencial usada para autorizar requisições', TRUE),
(@questao_instalada_id, 'Um tipo de arquivo de imagem', FALSE),
(@questao_instalada_id, 'Um identificador de pixel', FALSE),
(@questao_instalada_id, 'Um formato de áudio', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é a finalidade de um indicador de carregamento?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Garantir que a internet nunca caia', FALSE),
(@questao_instalada_id, 'Informar que uma operação está em andamento', TRUE),
(@questao_instalada_id, 'Desativar os botões permanentemente', FALSE),
(@questao_instalada_id, 'Substituir a validação de formulários', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que é uma API REST?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma interface de comunicação baseada em recursos e convenções HTTP', TRUE),
(@questao_instalada_id, 'Um driver de vídeo', FALSE),
(@questao_instalada_id, 'Um compilador de aplicativos', FALSE),
(@questao_instalada_id, 'Um sistema de arquivos móvel', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual prática melhora a experiência quando a rede está indisponível?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar os dados do usuário', FALSE),
(@questao_instalada_id, 'Exibir uma mensagem clara e permitir tentar novamente', TRUE),
(@questao_instalada_id, 'Fechar o aplicativo sem explicação', FALSE),
(@questao_instalada_id, 'Repetir requisições infinitamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Para que serve a validação de campos em um formulário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Impedir qualquer acesso à internet', FALSE),
(@questao_instalada_id, 'Verificar se os dados atendem aos requisitos esperados', TRUE),
(@questao_instalada_id, 'Instalar bibliotecas automaticamente', FALSE),
(@questao_instalada_id, 'Alterar a cor do aparelho', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que significa sincronizar dados?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reiniciar a conexão Bluetooth', FALSE),
(@questao_instalada_id, 'Conciliar informações entre armazenamento local e remoto', TRUE),
(@questao_instalada_id, 'Apagar a interface gráfica', FALSE),
(@questao_instalada_id, 'Trocar a linguagem do aplicativo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual recurso do dispositivo pode ser usado para ler códigos QR?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Alto-falante', FALSE),
(@questao_instalada_id, 'Vibração', FALSE),
(@questao_instalada_id, 'Acelerômetro', FALSE),
(@questao_instalada_id, 'Câmera', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o objetivo de testar um aplicativo em diferentes tamanhos de tela?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de navegação', FALSE),
(@questao_instalada_id, 'Substituir os testes de API', FALSE),
(@questao_instalada_id, 'Verificar a adaptação e usabilidade da interface', TRUE),
(@questao_instalada_id, 'Aumentar o armazenamento interno', FALSE);

-- Origem: seeds/modulo_3/questoes_mobile_2_medio.sql

SET @quiz_mobile2_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação de Aplicativos Mobile II'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como tratar uma resposta HTTP 401 ao chamar uma API protegida?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Considerar que o recurso foi criado', FALSE),
(@questao_instalada_id, 'Interpretar como falha do GPS', FALSE),
(@questao_instalada_id, 'Repetir a requisição sem limite', FALSE),
(@questao_instalada_id, 'Reconhecer que faltam credenciais válidas e orientar a autenticação', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual vantagem de separar uma camada de serviço HTTP da interface?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de modelos de dados', FALSE),
(@questao_instalada_id, 'Garantir que o servidor nunca falhe', FALSE),
(@questao_instalada_id, 'Centralizar a comunicação e facilitar testes e manutenção', TRUE),
(@questao_instalada_id, 'Impedir o uso de navegação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o cuidado essencial ao solicitar permissão de localização?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pedir apenas quando necessário e explicar a finalidade', TRUE),
(@questao_instalada_id, 'Enviar coordenadas sem consentimento', FALSE),
(@questao_instalada_id, 'Ignorar uma negativa do usuário', FALSE),
(@questao_instalada_id, 'Solicitar todas as permissões na primeira abertura', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual estratégia ajuda a evitar chamadas duplicadas ao tocar repetidamente em Enviar?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover a validação do formulário', FALSE),
(@questao_instalada_id, 'Criar uma nova tela a cada toque', FALSE),
(@questao_instalada_id, 'Desabilitar temporariamente a ação durante a requisição', TRUE),
(@questao_instalada_id, 'Ignorar o resultado da API', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Em Flutter, o que faz FutureBuilder?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Converte imagens em áudio', FALSE),
(@questao_instalada_id, 'Substitui o roteador do sistema', FALSE),
(@questao_instalada_id, 'Constrói a interface de acordo com o estado de um Future', TRUE),
(@questao_instalada_id, 'Cria tabelas SQL automaticamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Por que validar também no servidor os dados enviados pelo aplicativo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Porque validações do cliente podem ser contornadas', TRUE),
(@questao_instalada_id, 'Porque o cliente não pode exibir mensagens', FALSE),
(@questao_instalada_id, 'Porque o servidor sempre conhece a localização', FALSE),
(@questao_instalada_id, 'Porque HTTPS não funciona em celulares', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é uma vantagem de usar armazenamento seguro para tokens?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dispensar o controle de acesso no servidor', FALSE),
(@questao_instalada_id, 'Tornar o token público para outros aplicativos', FALSE),
(@questao_instalada_id, 'Evitar que tokens expirem', FALSE),
(@questao_instalada_id, 'Reduzir a exposição de credenciais sensíveis no dispositivo', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Ao receber HTTP 429, qual comportamento é adequado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Enviar mais requisições simultâneas', FALSE),
(@questao_instalada_id, 'Interpretar como sucesso da operação', FALSE),
(@questao_instalada_id, 'Respeitar o limite e aplicar espera antes de tentar novamente', TRUE),
(@questao_instalada_id, 'Apagar o cadastro do usuário', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que deve acontecer quando o usuário nega permissão de câmera?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O aplicativo deve desinstalar-se', FALSE),
(@questao_instalada_id, 'O aplicativo deve tratar a negativa e oferecer alternativa quando possível', TRUE),
(@questao_instalada_id, 'O aplicativo deve conceder a permissão sozinho', FALSE),
(@questao_instalada_id, 'O aplicativo deve capturar imagens mesmo assim', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual prática evita travamentos durante uma chamada de rede?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Recriar todos os widgets em um laço infinito', FALSE),
(@questao_instalada_id, 'Bloquear a thread de interface até terminar', FALSE),
(@questao_instalada_id, 'Executar a operação de forma assíncrona e atualizar a interface ao concluir', TRUE),
(@questao_instalada_id, 'Aguardar sempre sem mostrar estado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Por que usar paginação em listas retornadas por uma API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de ordenação', FALSE),
(@questao_instalada_id, 'Impedir a autenticação', FALSE),
(@questao_instalada_id, 'Reduzir a quantidade de dados transferidos por requisição', TRUE),
(@questao_instalada_id, 'Garantir que todos os itens tenham o mesmo nome', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o papel de um modelo de dados na integração mobile?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Representar e converter informações recebidas ou enviadas', TRUE),
(@questao_instalada_id, 'Controlar fisicamente a bateria', FALSE),
(@questao_instalada_id, 'Alterar o kernel do aparelho', FALSE),
(@questao_instalada_id, 'Substituir o servidor HTTP', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Como tratar uma falha de rede durante o envio de um formulário?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reenviar sem parar em segundo plano', FALSE),
(@questao_instalada_id, 'Limpar imediatamente todos os campos', FALSE),
(@questao_instalada_id, 'Confirmar sucesso sem resposta', FALSE),
(@questao_instalada_id, 'Informar a falha e preservar os dados preenchidos para nova tentativa', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Em uma navegação autenticada, quando liberar uma tela protegida?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sempre que o app for aberto', FALSE),
(@questao_instalada_id, 'Após confirmar uma sessão válida conforme as regras da aplicação', TRUE),
(@questao_instalada_id, 'Quando a bateria estiver carregada', FALSE),
(@questao_instalada_id, 'Apenas porque existe um texto salvo chamado token', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual é o benefício de usar cache local para dados consultados com frequência?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir acesso a recursos não autorizados', FALSE),
(@questao_instalada_id, 'Dispensar qualquer estratégia de invalidação', FALSE),
(@questao_instalada_id, 'Garantir que os dados nunca fiquem desatualizados', FALSE),
(@questao_instalada_id, 'Reduzir requisições e oferecer acesso mais rápido quando apropriado', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual abordagem é adequada para armazenar senhas de usuários?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Salvar a senha em logs de depuração', FALSE),
(@questao_instalada_id, 'Não armazenar senhas em texto puro no aplicativo e autenticar por serviço seguro', TRUE),
(@questao_instalada_id, 'Compartilhar a senha entre usuários', FALSE),
(@questao_instalada_id, 'Incluir a senha no código-fonte', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Para que serve um teste de integração entre app e API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir todos os testes de segurança', FALSE),
(@questao_instalada_id, 'Determinar o tamanho físico do celular', FALSE),
(@questao_instalada_id, 'Verificar a comunicação e o comportamento conjunto dos componentes', TRUE),
(@questao_instalada_id, 'Medir somente a cor dos botões', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Ao atualizar uma lista após cadastrar um item, o que o app deve fazer?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descartar o resultado do servidor', FALSE),
(@questao_instalada_id, 'Exibir sucesso antes de qualquer resposta', FALSE),
(@questao_instalada_id, 'Atualizar o estado com os dados confirmados ou consultar a API novamente', TRUE),
(@questao_instalada_id, 'Duplicar o item localmente em toda tentativa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'Qual a função de uma chave de identificação estável em uma lista dinâmica?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criptografar cada imagem automaticamente', FALSE),
(@questao_instalada_id, 'Impedir que a lista seja rolada', FALSE),
(@questao_instalada_id, 'Aumentar a velocidade do processador', FALSE),
(@questao_instalada_id, 'Preservar a identidade correta dos itens durante atualizações', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_mobile2_id, 'O que é uma notificação push?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um comando para apagar o cache', FALSE),
(@questao_instalada_id, 'Uma mensagem entregue por infraestrutura de notificações ao dispositivo', TRUE),
(@questao_instalada_id, 'Uma consulta SQL executada na tela', FALSE),
(@questao_instalada_id, 'Uma variável global do aplicativo', FALSE);

-- Origem: seeds/modulo_3/questoes_nuvem_dificil.sql

SET @quiz_nuvem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Computação em Nuvem'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação Serverless sofre com "Cold Start" e dados temporários armazenados em /tmp desaparecem entre execuções. Qual é a explicação e solução adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O Cold Start ocorre por falta de memória do banco.', FALSE),
(@questao_instalada_id, 'O Cold Start é o provisionamento do ambiente de execução; Provisioned Concurrency pode reduzir a latência, enquanto o armazenamento local é efêmero.', TRUE),
(@questao_instalada_id, 'O bucket S3 caiu.', FALSE),
(@questao_instalada_id, 'O problema é causado pela VPN.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'No Kubernetes, os pods não conseguem escalar porque os nós atingiram 100% de CPU/memória. Qual combinação garante escalabilidade dinâmica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apenas HPA', FALSE),
(@questao_instalada_id, 'Cluster Autoscaler/Karpenter + HPA + Resource Requests/Limits', TRUE),
(@questao_instalada_id, 'Aumentar o disco EBS', FALSE),
(@questao_instalada_id, 'Converter a aplicação para NoSQL', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa precisa implementar WORM por 5 anos, inclusive contra exclusão por administradores root, e posteriormente mover os objetos para armazenamento de arquivamento. Qual solução é adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permissões de escrita e exclusão automática', FALSE),
(@questao_instalada_id, 'S3 Object Lock em modo Compliance + Lifecycle Rule para Glacier', TRUE),
(@questao_instalada_id, 'Script semanal via Lambda', FALSE),
(@questao_instalada_id, 'Volume EBS criptografado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação de e-commerce precisa de autenticação federada, MFA e emissão de JWT, evitando sobrecarregar o banco relacional. Qual serviço é adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'AWS KMS', FALSE),
(@questao_instalada_id, 'Amazon Cognito', TRUE),
(@questao_instalada_id, 'AWS Secrets Manager', FALSE),
(@questao_instalada_id, 'AWS CodeArtifact', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Em uma arquitetura multicloud, uma empresa precisa de banco NoSQL de alta performance, baixa latência e deseja reduzir custos de Egress e chamadas repetitivas. Qual estratégia é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'DynamoDB On-Demand em todas as regiões sem cache', FALSE),
(@questao_instalada_id, 'Banco NoSQL + capacidade adequada + Auto Scaling/On-Demand + Cache como DAX ou Redis', TRUE),
(@questao_instalada_id, 'FTP diário para MySQL local', FALSE),
(@questao_instalada_id, 'S3 Glacier para todas as gravações síncronas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação distribuída globalmente apresenta alta latência devido à distância entre usuários e servidores. Qual arquitetura é mais apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'CDN com pontos de presença distribuídos', TRUE),
(@questao_instalada_id, 'Uma única VM centralizada', FALSE),
(@questao_instalada_id, 'EBS compartilhado globalmente', FALSE),
(@questao_instalada_id, 'Banco relacional sem replicação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação de microsserviços precisa garantir comunicação assíncrona entre produtores e consumidores, evitando que uma indisponibilidade temporária de um consumidor faça o produtor falhar. Qual solução é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fila de mensagens', TRUE),
(@questao_instalada_id, 'Comunicação síncrona obrigatória', FALSE),
(@questao_instalada_id, 'EBS', FALSE),
(@questao_instalada_id, 'DNS Round Robin exclusivamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Um sistema precisa processar eventos de milhões de dispositivos IoT. Os eventos devem ser recebidos em alta escala e consumidos posteriormente por diferentes serviços. Qual arquitetura é mais apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Serviço de mensageria/event streaming com múltiplos consumidores', TRUE),
(@questao_instalada_id, 'Compartilhamento NFS', FALSE),
(@questao_instalada_id, 'Uma única máquina virtual', FALSE),
(@questao_instalada_id, 'FTP para cada dispositivo', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma organização deseja reduzir o impacto de uma falha regional completa. Qual estratégia fornece maior resiliência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Distribuir recursos somente em diferentes instâncias da mesma AZ', FALSE),
(@questao_instalada_id, 'Utilizar uma estratégia de Disaster Recovery envolvendo outra região', TRUE),
(@questao_instalada_id, 'Aumentar somente a capacidade de CPU', FALSE),
(@questao_instalada_id, 'Utilizar somente um servidor maior', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa possui um banco de dados crítico e precisa de RPO próximo de zero. Qual mecanismo é mais importante?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Replicação contínua ou síncrona, conforme arquitetura e requisitos', TRUE),
(@questao_instalada_id, 'Backup anual', FALSE),
(@questao_instalada_id, 'Exportação manual mensal', FALSE),
(@questao_instalada_id, 'Snapshot somente após incidentes', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação apresenta lentidão devido a consultas repetitivas a um banco de dados. Os dados consultados mudam com pouca frequência. Qual estratégia pode reduzir a carga no banco?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cache', TRUE),
(@questao_instalada_id, 'Aumentar exclusivamente o tamanho do disco', FALSE),
(@questao_instalada_id, 'Desabilitar índices', FALSE),
(@questao_instalada_id, 'Remover o balanceador', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa quer garantir que desenvolvedores não tenham acesso direto aos dados de produção, mas possam realizar deploys automatizados. Qual princípio deve orientar a arquitetura?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Privilégio mínimo e separação de funções', TRUE),
(@questao_instalada_id, 'Acesso root compartilhado', FALSE),
(@questao_instalada_id, 'Uma única credencial para toda a equipe', FALSE),
(@questao_instalada_id, 'Permissões irrestritas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação Kubernetes possui pods que precisam acessar informações sensíveis, mas a equipe não deseja armazenar senhas diretamente nas imagens Docker. Qual abordagem é mais apropriada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Utilizar um sistema de gerenciamento de segredos integrado ao cluster', TRUE),
(@questao_instalada_id, 'Colocar as senhas no código-fonte', FALSE),
(@questao_instalada_id, 'Inserir as senhas na imagem Docker', FALSE),
(@questao_instalada_id, 'Publicar as credenciais no Git', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação possui requisitos de baixa latência e alto volume de escrita. O banco NoSQL apresenta gargalo porque muitas operações estão concentradas na mesma chave de partição. Qual problema está ocorrendo?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Hot Partition', TRUE),
(@questao_instalada_id, 'Cold Start', FALSE),
(@questao_instalada_id, 'DNS Poisoning', FALSE),
(@questao_instalada_id, 'Memory Leak obrigatoriamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa quer implementar Blue/Green Deployment para reduzir riscos durante novas versões. Qual é a principal característica dessa estratégia?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter dois ambientes e direcionar o tráfego de forma controlada para a nova versão', TRUE),
(@questao_instalada_id, 'Atualizar todos os servidores simultaneamente sem rollback', FALSE),
(@questao_instalada_id, 'Remover o ambiente antigo antes de criar o novo', FALSE),
(@questao_instalada_id, 'Executar somente testes locais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma API pública está sofrendo milhares de requisições maliciosas por segundo. Além de autenticação, a equipe deseja limitar a quantidade de requisições por cliente. Qual mecanismo é mais adequado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Rate Limiting/Throttling', TRUE),
(@questao_instalada_id, 'Object Lock', FALSE),
(@questao_instalada_id, 'EBS Snapshot', FALSE),
(@questao_instalada_id, 'DNS estático', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa precisa garantir que os dados armazenados em um bucket não sejam acessíveis publicamente por erro de configuração de permissões. Qual prática é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Bloquear acesso público e aplicar políticas de acesso explícitas', TRUE),
(@questao_instalada_id, 'Tornar o bucket público e confiar no nome secreto', FALSE),
(@questao_instalada_id, 'Compartilhar a chave root', FALSE),
(@questao_instalada_id, 'Desabilitar logs de acesso', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma arquitetura de alta disponibilidade possui várias instâncias atrás de um Load Balancer. Uma delas apresenta falha. Qual mecanismo permite que o tráfego seja automaticamente direcionado para as instâncias saudáveis?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Health Checks', TRUE),
(@questao_instalada_id, 'Object Lock', FALSE),
(@questao_instalada_id, 'Versionamento de objetos', FALSE),
(@questao_instalada_id, 'NAT', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma empresa deseja implementar observabilidade completa de uma aplicação distribuída em microsserviços. Além de métricas e logs, precisa identificar o caminho de uma requisição através de diversos serviços. Qual recurso é fundamental?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Distributed Tracing', TRUE),
(@questao_instalada_id, 'Block Storage', FALSE),
(@questao_instalada_id, 'Object Lifecycle', FALSE),
(@questao_instalada_id, 'DNS estático', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma organização deseja criar uma arquitetura resiliente para uma aplicação crítica. Ela precisa de alta disponibilidade, escalabilidade automática, tolerância a falhas, segurança baseada em menor privilégio e recuperação após um desastre regional. Qual combinação representa a melhor abordagem?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma única VM grande, acesso root e backups manuais', FALSE),
(@questao_instalada_id, 'Múltiplas AZs, Auto Scaling, Load Balancer, IAM com menor privilégio, monitoramento e estratégia de Disaster Recovery', TRUE),
(@questao_instalada_id, 'Um único servidor físico com RAID', FALSE),
(@questao_instalada_id, 'Armazenamento local sem replicação e deploy manual', FALSE);

-- Origem: seeds/modulo_3/questoes_nuvem_facil.sql

SET @quiz_nuvem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Computação em Nuvem'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual modelo de serviço em nuvem é caracterizado por fornecer ao desenvolvedor um ambiente completo para implantação e execução de aplicações sem que seja necessário gerenciar o sistema operacional subjacente ou a infraestrutura de servidores?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'IaaS (Infrastructure as a Service)', FALSE),
(@questao_instalada_id, 'PaaS (Platform as a Service)', TRUE),
(@questao_instalada_id, 'SaaS (Software as a Service)', FALSE),
(@questao_instalada_id, 'BaaS (Backup as a Service)', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Dentre os produtos de armazenamento em nuvem, qual tipo é projetado especificamente para guardar grandes volumes de dados não estruturados, como arquivos de mídia, backups e logs, utilizando identificadores únicos e metadados?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenamento em Bloco', FALSE),
(@questao_instalada_id, 'Arquivos Compartilhados', FALSE),
(@questao_instalada_id, 'Armazenamento de Objetos', TRUE),
(@questao_instalada_id, 'Banco de Dados Relacional', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual das alternativas apresenta um exemplo de infraestrutura como serviço (IaaS)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon EC2', TRUE),
(@questao_instalada_id, 'Gmail', FALSE),
(@questao_instalada_id, 'Google Docs', FALSE),
(@questao_instalada_id, 'Amazon S3', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é uma das principais características da computação em nuvem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Necessidade de aquisição de servidores físicos próprios', FALSE),
(@questao_instalada_id, 'Elasticidade e provisionamento de recursos sob demanda', TRUE),
(@questao_instalada_id, 'Utilização obrigatória de apenas um sistema operacional', FALSE),
(@questao_instalada_id, 'Impossibilidade de automatizar recursos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'No modelo de responsabilidade compartilhada da computação em nuvem pública, qual das opções a seguir é tipicamente de responsabilidade EXCLUSIVA do cliente/usuário?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manutenção do hardware dos servidores físicos do datacenter.', FALSE),
(@questao_instalada_id, 'Segurança física das instalações e controle de acesso aos racks.', FALSE),
(@questao_instalada_id, 'Atualização do firmware das placas de rede dos hosts.', FALSE),
(@questao_instalada_id, 'Gestão dos dados armazenados e controle de acesso às aplicações.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço é classificado como armazenamento de objetos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon EBS', FALSE),
(@questao_instalada_id, 'Amazon S3', TRUE),
(@questao_instalada_id, 'Amazon EC2', FALSE),
(@questao_instalada_id, 'Amazon RDS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual das alternativas apresenta um serviço de banco de dados relacional gerenciado?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon RDS', TRUE),
(@questao_instalada_id, 'Amazon S3', FALSE),
(@questao_instalada_id, 'Amazon ECR', FALSE),
(@questao_instalada_id, 'AWS Lambda', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual dos seguintes serviços é utilizado para executar código em resposta a eventos sem que o usuário precise gerenciar servidores?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'AWS Lambda', TRUE),
(@questao_instalada_id, 'Amazon EBS', FALSE),
(@questao_instalada_id, 'Amazon VPC', FALSE),
(@questao_instalada_id, 'Amazon Route 53', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual das alternativas apresenta apenas serviços de banco de dados não relacionais (NoSQL) oferecidos pelas principais provedoras de nuvem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon DynamoDB e Google Cloud Datastore / Firestore', TRUE),
(@questao_instalada_id, 'Amazon RDS e Azure Database for MySQL', FALSE),
(@questao_instalada_id, 'Google Cloud SQL e Azure SQL Database', FALSE),
(@questao_instalada_id, 'Amazon Aurora e Cloud Spanner', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Para criar e registrar imagens de contêineres Docker antes de executá-las em clusters gerenciados na nuvem, qual serviço cumpre essa função?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'AWS Amplify', FALSE),
(@questao_instalada_id, 'Amazon ECR', TRUE),
(@questao_instalada_id, 'AWS CodePipeline', FALSE),
(@questao_instalada_id, 'Amazon ECS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual conceito de nuvem permite aumentar ou diminuir automaticamente a quantidade de recursos conforme a demanda?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Elasticidade', TRUE),
(@questao_instalada_id, 'Virtualização manual', FALSE),
(@questao_instalada_id, 'Criptografia', FALSE),
(@questao_instalada_id, 'Deduplicação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço é utilizado para criar uma rede virtual isolada na AWS?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon VPC', TRUE),
(@questao_instalada_id, 'Amazon S3', FALSE),
(@questao_instalada_id, 'AWS Lambda', FALSE),
(@questao_instalada_id, 'Amazon ECR', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é a principal finalidade de um balanceador de carga?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenar backups', FALSE),
(@questao_instalada_id, 'Distribuir requisições entre múltiplos servidores', TRUE),
(@questao_instalada_id, 'Criptografar bancos de dados', FALSE),
(@questao_instalada_id, 'Criar imagens Docker', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual alternativa representa um exemplo de SaaS?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon EC2', FALSE),
(@questao_instalada_id, 'Google Compute Engine', FALSE),
(@questao_instalada_id, 'Microsoft 365', TRUE),
(@questao_instalada_id, 'Amazon EBS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual recurso permite que máquinas virtuais diferentes sejam executadas sobre o mesmo servidor físico?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Virtualização', TRUE),
(@questao_instalada_id, 'Balanceamento', FALSE),
(@questao_instalada_id, 'Cache', FALSE),
(@questao_instalada_id, 'Replicação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Em computação em nuvem, o que significa o termo "pay-as-you-go"?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pagamento antecipado obrigatório', FALSE),
(@questao_instalada_id, 'Pagamento baseado no consumo dos recursos', TRUE),
(@questao_instalada_id, 'Pagamento exclusivamente anual', FALSE),
(@questao_instalada_id, 'Pagamento somente pelo hardware físico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço é normalmente utilizado para armazenar arquivos de configuração, imagens, vídeos e backups como objetos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Object Storage', TRUE),
(@questao_instalada_id, 'Block Storage', FALSE),
(@questao_instalada_id, 'CPU Cache', FALSE),
(@questao_instalada_id, 'Memory Storage', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é a principal função de um firewall em uma infraestrutura de nuvem?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aumentar a capacidade do processador', FALSE),
(@questao_instalada_id, 'Controlar o tráfego de rede de acordo com regras de segurança', TRUE),
(@questao_instalada_id, 'Criar containers', FALSE),
(@questao_instalada_id, 'Fazer backup automático do banco', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual tecnologia permite empacotar uma aplicação junto com suas dependências para facilitar sua execução em diferentes ambientes?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Container', TRUE),
(@questao_instalada_id, 'VPN', FALSE),
(@questao_instalada_id, 'DNS', FALSE),
(@questao_instalada_id, 'CDN', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço abaixo é utilizado como Content Delivery Network (CDN)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon CloudFront', TRUE),
(@questao_instalada_id, 'Amazon RDS', FALSE),
(@questao_instalada_id, 'Amazon EBS', FALSE),
(@questao_instalada_id, 'Amazon DynamoDB', FALSE);

-- Origem: seeds/modulo_3/questoes_nuvem_medio.sql

SET @quiz_nuvem_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Computação em Nuvem'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma equipe de desenvolvimento precisa armazenar arquivos de configuração e uploads dos usuários que devem ser acessados simultaneamente por múltiplos nós de servidores Linux via protocolo NFS. Qual tipo de serviço é mais adequado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Armazenamento em Bloco', FALSE),
(@questao_instalada_id, 'Armazenamento de Arquivos Compartilhados', TRUE),
(@questao_instalada_id, 'Armazenamento de Objetos para Arquivamento', FALSE),
(@questao_instalada_id, 'Banco de Dados Chave-Valor', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Em uma arquitetura Serverless (FaaS), como AWS Lambda ou Google Cloud Functions, qual é a principal diferença operacional e financeira em relação à execução de serviços em máquinas virtuais tradicionais?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'As funções Serverless exigem pré-alocação contínua e pagamento fixo mensal.', FALSE),
(@questao_instalada_id, 'As funções Serverless dependem da instalação manual de drivers e atualizações do SO.', FALSE),
(@questao_instalada_id, 'As funções Serverless são disparadas por eventos e tarifadas conforme execução e recursos consumidos.', TRUE),
(@questao_instalada_id, 'As funções Serverless não permitem integração com bancos de dados.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Para garantir que uma falha isolada em um datacenter não desative uma aplicação na mesma região geográfica, os recursos devem ser distribuídos entre:', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Múltiplas contas de faturamento', FALSE),
(@questao_instalada_id, 'Múltiplas Zonas de Disponibilidade na mesma Região', TRUE),
(@questao_instalada_id, 'Diferentes provedores em modo híbrido', FALSE),
(@questao_instalada_id, 'Múltiplas instâncias na mesma máquina física', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Ao planejar uma esteira de CI/CD, quais serviços cobrem, respectivamente, a compilação/testes e a orquestração do fluxo?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'AWS CodeCommit e AWS Amplify', FALSE),
(@questao_instalada_id, 'AWS CodeBuild e AWS CodePipeline', TRUE),
(@questao_instalada_id, 'Azure Repos e Azure Active Directory', FALSE),
(@questao_instalada_id, 'Google Cloud Identity e Google Cloud Storage', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é a principal vantagem de utilizar múltiplas Availability Zones?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Reduzir a quantidade de usuários', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de backups', FALSE),
(@questao_instalada_id, 'Permitir tolerância à falha de uma zona', TRUE),
(@questao_instalada_id, 'Eliminar completamente os custos de infraestrutura', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço de armazenamento em bloco é associado a instâncias EC2 na AWS?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon EBS', TRUE),
(@questao_instalada_id, 'Amazon S3', FALSE),
(@questao_instalada_id, 'Amazon EFS', FALSE),
(@questao_instalada_id, 'Amazon Glacier', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual mecanismo é mais apropriado para distribuir conteúdo estático globalmente e reduzir a latência para usuários?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'CDN', TRUE),
(@questao_instalada_id, 'NAT Gateway', FALSE),
(@questao_instalada_id, 'VPN', FALSE),
(@questao_instalada_id, 'Bastion Host', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação apresenta picos previsíveis de utilização durante determinados horários. Qual recurso pode ser usado para ajustar automaticamente a quantidade de instâncias?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Auto Scaling', TRUE),
(@questao_instalada_id, 'Object Lock', FALSE),
(@questao_instalada_id, 'IAM Policy', FALSE),
(@questao_instalada_id, 'DNS Zone', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é a finalidade principal do IAM?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Gerenciar identidades, autenticação e permissões', TRUE),
(@questao_instalada_id, 'Armazenar arquivos grandes', FALSE),
(@questao_instalada_id, 'Executar containers', FALSE),
(@questao_instalada_id, 'Criar bancos relacionais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação precisa armazenar milhões de registros utilizando uma chave de acesso e sem necessidade de relacionamentos complexos entre tabelas. Qual tipo de banco pode ser mais adequado?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Banco NoSQL chave-valor', TRUE),
(@questao_instalada_id, 'Banco relacional tradicional exclusivamente', FALSE),
(@questao_instalada_id, 'Data Warehouse somente', FALSE),
(@questao_instalada_id, 'Sistema de arquivos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual tecnologia permite conectar uma aplicação hospedada em uma VPC privada à internet para realizar conexões de saída sem permitir conexões de entrada diretamente?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'NAT Gateway', TRUE),
(@questao_instalada_id, 'Internet Gateway exclusivamente para entrada', FALSE),
(@questao_instalada_id, 'EBS', FALSE),
(@questao_instalada_id, 'ECR', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é uma vantagem do uso de containers em comparação com máquinas virtuais tradicionais?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Containers sempre exigem mais recursos que VMs', FALSE),
(@questao_instalada_id, 'Containers geralmente possuem menor overhead e maior portabilidade', TRUE),
(@questao_instalada_id, 'Containers eliminam completamente a necessidade de segurança', FALSE),
(@questao_instalada_id, 'Containers não podem ser executados em nuvem', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço é normalmente utilizado para armazenar e gerenciar segredos, como senhas e chaves de API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Secrets Manager', TRUE),
(@questao_instalada_id, 'CloudFront', FALSE),
(@questao_instalada_id, 'ECR', FALSE),
(@questao_instalada_id, 'Route 53', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual tecnologia é utilizada para orquestrar containers em larga escala?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Kubernetes', TRUE),
(@questao_instalada_id, 'FTP', FALSE),
(@questao_instalada_id, 'SMTP', FALSE),
(@questao_instalada_id, 'NFS', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual alternativa apresenta uma característica típica de bancos de dados NoSQL?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sempre exigem esquema rígido e joins complexos', FALSE),
(@questao_instalada_id, 'Podem oferecer modelos flexíveis e escalabilidade horizontal', TRUE),
(@questao_instalada_id, 'Não suportam grandes volumes de dados', FALSE),
(@questao_instalada_id, 'Só podem ser executados localmente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual serviço é usado para armazenar e distribuir imagens de containers na AWS?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Amazon ECR', TRUE),
(@questao_instalada_id, 'Amazon RDS', FALSE),
(@questao_instalada_id, 'Amazon EFS', FALSE),
(@questao_instalada_id, 'Amazon Route 53', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação precisa executar uma tarefa sempre que um novo arquivo for enviado para um bucket. Qual arquitetura é adequada?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Evento do armazenamento acionando uma função Serverless', TRUE),
(@questao_instalada_id, 'Máquina virtual reiniciada manualmente', FALSE),
(@questao_instalada_id, 'Banco relacional sem triggers', FALSE),
(@questao_instalada_id, 'Firewall acionando um servidor físico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual é a principal função de um serviço de DNS?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Resolver nomes de domínio para endereços IP', TRUE),
(@questao_instalada_id, 'Armazenar objetos', FALSE),
(@questao_instalada_id, 'Criar máquinas virtuais', FALSE),
(@questao_instalada_id, 'Criptografar arquivos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Qual prática aumenta a segurança de uma conta de nuvem?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar a conta root para todas as operações', FALSE),
(@questao_instalada_id, 'Conceder permissões administrativas a todos os usuários', FALSE),
(@questao_instalada_id, 'Aplicar o princípio do menor privilégio', TRUE),
(@questao_instalada_id, 'Desativar todos os mecanismos de autenticação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_nuvem_id, 'Uma aplicação precisa realizar consultas SQL complexas, transações ACID rigorosas e possui estrutura altamente relacional, exigindo escalabilidade horizontal global sem perder a consistência forte. Qual serviço atende nativamente a esse requisito?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Google Cloud Spanner', TRUE),
(@questao_instalada_id, 'Amazon DynamoDB', FALSE),
(@questao_instalada_id, 'Azure Cosmos DB com consistência eventual', FALSE),
(@questao_instalada_id, 'Google Cloud Bigtable', FALSE);

-- Origem: seeds/modulo_3/questoes_programacao_web_3_dificil.sql

SET @quiz_web3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web III'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função serverless recebe requisições simultâneas e atualiza o mesmo registro. Qual risco deve ser tratado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conflito de concorrência e perda de atualizações.', TRUE),
(@questao_instalada_id, 'Incompatibilidade obrigatória com HTTPS.', FALSE),
(@questao_instalada_id, 'Ausência de suporte a arquivos CSS.', FALSE),
(@questao_instalada_id, 'Impossibilidade de receber JSON.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma API recebe repetidamente o mesmo evento de pagamento. Qual estratégia reduz cobranças duplicadas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar uma nova cobrança para cada tentativa.', FALSE),
(@questao_instalada_id, 'Utilizar chave de idempotência para reconhecer eventos repetidos.', TRUE),
(@questao_instalada_id, 'Desabilitar permanentemente os pagamentos.', FALSE),
(@questao_instalada_id, 'Executar todas as cobranças no navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função depende de um serviço externo instável. Qual abordagem aumenta a resiliência?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Repetir imediatamente sem qualquer limite.', FALSE),
(@questao_instalada_id, 'Ignorar todos os erros e retornar sucesso.', FALSE),
(@questao_instalada_id, 'Aplicar timeout, tentativas limitadas e backoff.', TRUE),
(@questao_instalada_id, 'Remover o tratamento de exceções.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação utiliza cache para respostas de API. Qual cuidado evita apresentar dados desatualizados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter o cache permanentemente sem atualização.', FALSE),
(@questao_instalada_id, 'Desativar todas as respostas HTTP.', FALSE),
(@questao_instalada_id, 'Compartilhar o cache sem considerar permissões.', FALSE),
(@questao_instalada_id, 'Definir política de expiração e invalidação do cache.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função serverless apresenta aumento de latência após longos períodos sem uso. Qual explicação é mais provável?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Falha obrigatória no banco de dados.', FALSE),
(@questao_instalada_id, 'Cold start ao inicializar uma nova instância.', TRUE),
(@questao_instalada_id, 'Ausência de suporte a requisições GET.', FALSE),
(@questao_instalada_id, 'Erro permanente de DNS.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma API permite consultas paginadas em uma coleção que muda constantemente. Qual abordagem tende a ser mais consistente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Paginação por cursor com ordenação estável.', TRUE),
(@questao_instalada_id, 'Retornar todos os registros em uma única resposta.', FALSE),
(@questao_instalada_id, 'Remover qualquer ordenação da consulta.', FALSE),
(@questao_instalada_id, 'Usar sempre um offset aleatório.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação precisa processar milhares de arquivos enviados pelos usuários. Qual arquitetura é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Processar todos os arquivos dentro de uma única requisição HTTP.', FALSE),
(@questao_instalada_id, 'Salvar arquivos diretamente em variáveis de sessão.', FALSE),
(@questao_instalada_id, 'Armazenar os arquivos e processá-los de forma assíncrona por eventos ou filas.', TRUE),
(@questao_instalada_id, 'Transferir todo processamento ao CSS.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Um endpoint retorna erro 500, mas os logs não permitem identificar a requisição. Qual melhoria ajuda no diagnóstico?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Remover todos os registros de erro.', FALSE),
(@questao_instalada_id, 'Registrar somente o horário do servidor.', FALSE),
(@questao_instalada_id, 'Reiniciar o navegador a cada falha.', FALSE),
(@questao_instalada_id, 'Adicionar identificadores de correlação aos logs e requisições.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação expõe uma API pública com autenticação. Qual prática reduz o impacto de credenciais comprometidas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Conceder permissões administrativas a todos os usuários.', FALSE),
(@questao_instalada_id, 'Utilizar credenciais de curta duração e privilégios mínimos.', TRUE),
(@questao_instalada_id, 'Compartilhar a mesma senha entre todos os clientes.', FALSE),
(@questao_instalada_id, 'Desativar a autenticação em produção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função processa mensagens de uma fila e pode falhar temporariamente. Como evitar a perda de mensagens?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar a mensagem antes de processá-la.', FALSE),
(@questao_instalada_id, 'Excluir mensagens que apresentem erros temporários.', FALSE),
(@questao_instalada_id, 'Usar confirmação após processamento, retentativas e fila de mensagens mortas.', TRUE),
(@questao_instalada_id, 'Desativar o armazenamento da fila.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação utiliza serviços de terceiros para executar operações críticas. Qual estratégia reduz falhas em cascata?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar circuit breaker, timeout e isolamento de falhas.', TRUE),
(@questao_instalada_id, 'Aumentar indefinidamente o número de tentativas.', FALSE),
(@questao_instalada_id, 'Bloquear permanentemente todos os clientes.', FALSE),
(@questao_instalada_id, 'Remover o monitoramento de dependências.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma API recebe dados enviados pelo cliente para definir permissões. Qual vulnerabilidade deve ser evitada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confiar nas permissões enviadas pelo cliente.', FALSE),
(@questao_instalada_id, 'Permitir que o navegador defina o perfil administrativo.', FALSE),
(@questao_instalada_id, 'Validar apenas o formato JSON recebido.', FALSE),
(@questao_instalada_id, 'Validar a identidade e as permissões no servidor.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação precisa disponibilizar uma nova versão com possibilidade de retorno imediato. Qual estratégia é indicada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Sobrescrever a única versão em produção sem backup.', FALSE),
(@questao_instalada_id, 'Utilizar implantação blue-green com possibilidade de rollback.', TRUE),
(@questao_instalada_id, 'Desabilitar os testes automatizados.', FALSE),
(@questao_instalada_id, 'Modificar manualmente todos os arquivos em produção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função serverless executa consultas repetidas a um banco relacional. Qual cuidado evita esgotar conexões?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Criar uma conexão nova e permanente para cada invocação.', FALSE),
(@questao_instalada_id, 'Aumentar o número de conexões sem limite.', FALSE),
(@questao_instalada_id, 'Utilizar gerenciamento adequado de conexões e proxy ou pool compatível.', TRUE),
(@questao_instalada_id, 'Desativar os limites de concorrência do banco.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma API recebe requisições de diferentes clientes e precisa controlar o consumo individual. Qual mecanismo é indicado?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Aplicar rate limiting por cliente ou identidade.', TRUE),
(@questao_instalada_id, 'Permitir requisições ilimitadas.', FALSE),
(@questao_instalada_id, 'Remover a autenticação.', FALSE),
(@questao_instalada_id, 'Bloquear todos os métodos HTTP.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação realiza operações distribuídas sem transação única. Qual padrão ajuda a coordenar compensações?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar todas as operações diretamente no navegador.', FALSE),
(@questao_instalada_id, 'Utilizar o padrão Saga com ações compensatórias.', TRUE),
(@questao_instalada_id, 'Remover os identificadores das operações.', FALSE),
(@questao_instalada_id, 'Ignorar falhas de serviços participantes.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma função HTTP inicia um processamento que pode durar vários minutos. Qual arquitetura evita exceder o tempo da requisição?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Manter a conexão HTTP aberta indefinidamente.', FALSE),
(@questao_instalada_id, 'Executar todo processamento em uma única thread do navegador.', FALSE),
(@questao_instalada_id, 'Desabilitar os limites de execução.', FALSE),
(@questao_instalada_id, 'Encaminhar a tarefa para uma fila e processá-la em segundo plano.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma API apresenta falhas intermitentes somente em produção. Qual conjunto de informações facilita a investigação?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apenas a aparência visual do site.', FALSE),
(@questao_instalada_id, 'Somente a versão do navegador.', FALSE),
(@questao_instalada_id, 'Logs estruturados, métricas, traces e identificadores de correlação.', TRUE),
(@questao_instalada_id, 'Somente o nome do arquivo HTML.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma aplicação precisa impedir que usuários acessem recursos pertencentes a outras contas. Qual verificação é essencial?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verificar no servidor se o recurso pertence à conta autenticada.', TRUE),
(@questao_instalada_id, 'Confiar apenas no ID enviado pelo cliente.', FALSE),
(@questao_instalada_id, 'Ocultar o botão de acesso na interface.', FALSE),
(@questao_instalada_id, 'Utilizar URLs longas como única proteção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Uma equipe deseja reduzir riscos durante a implantação de novas versões de uma API. Qual prática é mais adequada?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Publicar todas as mudanças diretamente para todos os usuários.', FALSE),
(@questao_instalada_id, 'Eliminar os testes antes da implantação.', FALSE),
(@questao_instalada_id, 'Desativar o monitoramento após o deploy.', FALSE),
(@questao_instalada_id, 'Realizar implantação gradual, monitorar métricas e manter rollback disponível.', TRUE);

-- Origem: seeds/modulo_3/questoes_programacao_web_3_facil.sql

SET @quiz_web3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web III'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que caracteriza uma aplicação serverless?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O banco de dados deixa de ser necessário.', FALSE),
(@questao_instalada_id, 'Todo código é executado apenas no navegador.', FALSE),
(@questao_instalada_id, 'A aplicação não utiliza servidores.', FALSE),
(@questao_instalada_id, 'A infraestrutura dos servidores é gerenciada pelo provedor.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é a função principal de uma API em uma aplicação web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de autenticação.', FALSE),
(@questao_instalada_id, 'Permitir a comunicação entre sistemas por interfaces definidas.', TRUE),
(@questao_instalada_id, 'Garantir que todo serviço seja gratuito.', FALSE),
(@questao_instalada_id, 'Substituir obrigatoriamente a interface visual.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é uma função como serviço (FaaS)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Código executado sob demanda em ambiente gerenciado.', TRUE),
(@questao_instalada_id, 'Um arquivo HTML armazenado localmente.', FALSE),
(@questao_instalada_id, 'Um servidor físico dedicado ao cliente.', FALSE),
(@questao_instalada_id, 'Um banco de dados instalado no navegador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual método HTTP costuma ser usado para consultar um recurso?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'POST', FALSE),
(@questao_instalada_id, 'GET', TRUE),
(@questao_instalada_id, 'DELETE', FALSE),
(@questao_instalada_id, 'PATCH', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual código HTTP indica uma resposta bem-sucedida comum?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '404', FALSE),
(@questao_instalada_id, '500', FALSE),
(@questao_instalada_id, '200', TRUE),
(@questao_instalada_id, '401', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é implantação (deploy) de uma aplicação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar o histórico de versões do projeto.', FALSE),
(@questao_instalada_id, 'Escrever apenas o código-fonte localmente.', FALSE),
(@questao_instalada_id, 'Converter todo código para linguagem de máquina manualmente.', FALSE),
(@questao_instalada_id, 'Disponibilizar uma versão do software em um ambiente de execução.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Para que serve uma variável de ambiente?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir obrigatoriamente o nome do repositório.', FALSE),
(@questao_instalada_id, 'Fornecer configurações ao processo sem fixá-las no código-fonte.', TRUE),
(@questao_instalada_id, 'Substituir todos os testes automatizados.', FALSE),
(@questao_instalada_id, 'Criar automaticamente uma interface responsiva.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é um endpoint de API?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um componente físico da rede local.', FALSE),
(@questao_instalada_id, 'O arquivo de estilo principal do site.', FALSE),
(@questao_instalada_id, 'Uma extensão exclusiva de arquivos de imagem.', FALSE),
(@questao_instalada_id, 'Um endereço associado a uma operação ou recurso do serviço.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual formato é frequentemente utilizado para trocar dados em APIs web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'BMP', FALSE),
(@questao_instalada_id, 'MP3', FALSE),
(@questao_instalada_id, 'EXE', FALSE),
(@questao_instalada_id, 'JSON', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que significa HTTPS?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'HTTP sem necessidade de rede.', FALSE),
(@questao_instalada_id, 'Protocolo exclusivo para bancos SQL.', FALSE),
(@questao_instalada_id, 'Formato de compactação de imagens.', FALSE),
(@questao_instalada_id, 'HTTP protegido por TLS.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é escalabilidade em serviços web?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Capacidade de atender variações na demanda de trabalho.', TRUE),
(@questao_instalada_id, 'Processo de reduzir a resolução das imagens.', FALSE),
(@questao_instalada_id, 'Garantia de ausência de erros de programação.', FALSE),
(@questao_instalada_id, 'Obrigação de executar em um único computador.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual serviço costuma armazenar arquivos estáticos de um site?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Driver de placa de vídeo.', FALSE),
(@questao_instalada_id, 'Armazenamento de objetos.', TRUE),
(@questao_instalada_id, 'Editor de texto do sistema.', FALSE),
(@questao_instalada_id, 'Fila de impressão local.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é a finalidade básica de um log de aplicação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir a documentação de requisitos.', FALSE),
(@questao_instalada_id, 'Aumentar sempre a velocidade da rede.', FALSE),
(@questao_instalada_id, 'Registrar eventos relevantes para diagnóstico e acompanhamento.', TRUE),
(@questao_instalada_id, 'Impedir automaticamente qualquer ataque.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é autenticação?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Comprimir os arquivos de implantação.', FALSE),
(@questao_instalada_id, 'Verificar a identidade de quem acessa um sistema.', TRUE),
(@questao_instalada_id, 'Escolher a linguagem de programação.', FALSE),
(@questao_instalada_id, 'Definir o layout das páginas.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é autorização?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Confirmar que o servidor está ligado.', FALSE),
(@questao_instalada_id, 'Gerar o endereço IP do dispositivo.', FALSE),
(@questao_instalada_id, 'Determinar quais ações um usuário identificado pode realizar.', TRUE),
(@questao_instalada_id, 'Converter HTML em CSS.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual serviço pode encaminhar requisições HTTP a funções serverless?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Gerenciador de janelas.', FALSE),
(@questao_instalada_id, 'Compilador de CSS.', FALSE),
(@questao_instalada_id, 'API Gateway.', TRUE),
(@questao_instalada_id, 'Editor de imagens.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual evento pode disparar uma função serverless?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma requisição HTTP recebida.', TRUE),
(@questao_instalada_id, 'A mudança de brilho do monitor sem sensor conectado.', FALSE),
(@questao_instalada_id, 'A simples existência de um arquivo PDF no computador do usuário.', FALSE),
(@questao_instalada_id, 'O movimento físico do mouse sem integração alguma.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que representa um domínio na publicação de um site?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O número de linhas de código do projeto.', FALSE),
(@questao_instalada_id, 'A quantidade de memória RAM disponível.', FALSE),
(@questao_instalada_id, 'A versão do navegador do desenvolvedor.', FALSE),
(@questao_instalada_id, 'Um nome utilizado para localizar um serviço na internet.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é o papel do DNS?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir o protocolo HTTP.', FALSE),
(@questao_instalada_id, 'Validar senhas dentro do banco de dados.', FALSE),
(@questao_instalada_id, 'Criar componentes React automaticamente.', FALSE),
(@questao_instalada_id, 'Resolver nomes de domínio para informações de endereçamento.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é um ambiente de produção?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Simulador sem acesso de usuários.', FALSE),
(@questao_instalada_id, 'Pasta destinada exclusivamente a rascunhos.', FALSE),
(@questao_instalada_id, 'Ambiente no qual o serviço é disponibilizado aos usuários finais.', TRUE),
(@questao_instalada_id, 'Ferramenta usada somente para desenhar telas.', FALSE);

-- Origem: seeds/modulo_3/questoes_programacao_web_3_medio.sql

SET @quiz_web3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Programação Web III'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Por que funções serverless devem evitar depender de memória local entre invocações?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Memória local é compartilhada globalmente por todos os clientes.', FALSE),
(@questao_instalada_id, 'Instâncias podem ser criadas ou descartadas entre execuções.', TRUE),
(@questao_instalada_id, 'Toda função é executada sempre no mesmo processo.', FALSE),
(@questao_instalada_id, 'O provedor proíbe o uso de variáveis em qualquer função.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é cold start em uma função sob demanda?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Latência adicional para inicializar um ambiente de execução.', TRUE),
(@questao_instalada_id, 'Tempo necessário para carregar CSS no navegador.', FALSE),
(@questao_instalada_id, 'Desligamento manual de um servidor dedicado.', FALSE),
(@questao_instalada_id, 'Erro causado exclusivamente por certificado expirado.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Como uma aplicação deve tratar segredos de acesso a serviços externos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Usar gerenciamento de segredos e permissões restritas.', TRUE),
(@questao_instalada_id, 'Enviá-los em parâmetros de URL para qualquer cliente.', FALSE),
(@questao_instalada_id, 'Publicá-los no README do repositório.', FALSE),
(@questao_instalada_id, 'Inseri-los no JavaScript público para facilitar o acesso.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual resposta HTTP é apropriada quando um recurso solicitado não existe?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, '301 Moved Permanently.', FALSE),
(@questao_instalada_id, '204 No Content.', FALSE),
(@questao_instalada_id, '404 Not Found.', TRUE),
(@questao_instalada_id, '201 Created.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que significa configurar CORS em uma API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Definir quais origens podem acessar respostas via navegador.', TRUE),
(@questao_instalada_id, 'Garantir que toda requisição venha de um aplicativo legítimo.', FALSE),
(@questao_instalada_id, 'Criptografar automaticamente os dados persistidos.', FALSE),
(@questao_instalada_id, 'Substituir o processo de autenticação do usuário.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é uma vantagem de CDN para conteúdo estático?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar todas as falhas de programação do back-end.', FALSE),
(@questao_instalada_id, 'Executar consultas SQL diretamente no navegador.', FALSE),
(@questao_instalada_id, 'Garantir consistência transacional no banco de dados.', FALSE),
(@questao_instalada_id, 'Distribuir conteúdo por pontos próximos dos usuários.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual abordagem reduz o acoplamento entre interface e serviço?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitir que o front-end altere tabelas sem API.', FALSE),
(@questao_instalada_id, 'Compartilhar diretamente variáveis internas de cada processo.', FALSE),
(@questao_instalada_id, 'Remover o versionamento das rotas.', FALSE),
(@questao_instalada_id, 'Definir contratos claros para as APIs.', TRUE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que significa idempotência em uma operação de API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Repetir a operação produz o mesmo efeito pretendido no estado do recurso.', TRUE),
(@questao_instalada_id, 'A operação nunca pode retornar erros.', FALSE),
(@questao_instalada_id, 'Cada repetição deve criar obrigatoriamente um novo recurso.', FALSE),
(@questao_instalada_id, 'O servidor executa a operação apenas uma vez em toda a vida.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Por que validar dados recebidos por uma função HTTP?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Eliminar a necessidade de testes unitários.', FALSE),
(@questao_instalada_id, 'Evitar processamento de entradas inválidas ou maliciosas.', TRUE),
(@questao_instalada_id, 'Permitir que qualquer usuário altere permissões.', FALSE),
(@questao_instalada_id, 'Garantir que a rede nunca ficará indisponível.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual prática ajuda a investigar falhas distribuídas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar todos os serviços sem métricas.', FALSE),
(@questao_instalada_id, 'Desativar logs de todas as funções.', FALSE),
(@questao_instalada_id, 'Propagar um identificador de correlação entre serviços.', TRUE),
(@questao_instalada_id, 'Registrar somente o nome do usuário.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Como proteger um endpoint que altera dados privados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Ocultar apenas o botão no front-end.', FALSE),
(@questao_instalada_id, 'Bloquear somente requisições feitas por celular.', FALSE),
(@questao_instalada_id, 'Exigir autenticação e verificar a autorização para a operação.', TRUE),
(@questao_instalada_id, 'Usar uma URL difícil de adivinhar como única proteção.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual estratégia facilita a reversão de uma implantação defeituosa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apagar os registros de mudanças após cada deploy.', FALSE),
(@questao_instalada_id, 'Manter versões anteriores e um procedimento de rollback.', TRUE),
(@questao_instalada_id, 'Desativar todos os testes de integração.', FALSE),
(@questao_instalada_id, 'Sobrescrever o único artefato disponível sem histórico.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que deve ocorrer ao atingir o tempo máximo de execução de uma função?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O provedor aumenta o limite indefinidamente.', FALSE),
(@questao_instalada_id, 'A função se converte automaticamente em serviço permanente.', FALSE),
(@questao_instalada_id, 'A execução pode ser interrompida pelo ambiente.', TRUE),
(@questao_instalada_id, 'O navegador assume a execução do código de servidor.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual prática evita expor credenciais em um front-end estático?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Realizar operações sensíveis em um serviço de back-end.', TRUE),
(@questao_instalada_id, 'Armazenar senhas administrativas em localStorage.', FALSE),
(@questao_instalada_id, 'Ofuscar a chave no JavaScript e considerá-la secreta.', FALSE),
(@questao_instalada_id, 'Adicionar credenciais a um comentário HTML.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que é um webhook?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma consulta SQL executada exclusivamente no navegador.', FALSE),
(@questao_instalada_id, 'Uma chamada HTTP enviada em resposta a um evento.', TRUE),
(@questao_instalada_id, 'Um arquivo de estilo usado para animações.', FALSE),
(@questao_instalada_id, 'Um tipo de certificado digital para Wi-Fi.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual recurso ajuda a limitar abusos em APIs públicas?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uso obrigatório de uma única rota GET.', FALSE),
(@questao_instalada_id, 'Desativação de todas as respostas HTTP.', FALSE),
(@questao_instalada_id, 'Rate limiting.', TRUE),
(@questao_instalada_id, 'Remoção de cabeçalhos de segurança.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'O que diferencia uma fila de mensagens de uma chamada HTTP síncrona?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Elimina a necessidade de identificar mensagens.', FALSE),
(@questao_instalada_id, 'Permite desacoplar o envio do processamento posterior.', TRUE),
(@questao_instalada_id, 'Impede qualquer reprocessamento de mensagens.', FALSE),
(@questao_instalada_id, 'Exige que remetente e consumidor estejam no mesmo processo.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é o objetivo de um teste de integração de API?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Substituir completamente os testes de segurança.', FALSE),
(@questao_instalada_id, 'Verificar a interação entre componentes ou serviços conectados.', TRUE),
(@questao_instalada_id, 'Medir somente a velocidade de digitação do programador.', FALSE),
(@questao_instalada_id, 'Avaliar apenas a aparência de ícones.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Por que usar infraestrutura como código (IaC)?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Executar o site sem qualquer ambiente de hospedagem.', FALSE),
(@questao_instalada_id, 'Converter automaticamente regras de negócio em interfaces.', FALSE),
(@questao_instalada_id, 'Versionar e reproduzir configurações de infraestrutura.', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de revisar alterações de configuração.', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_web3_id, 'Qual é o risco de armazenar dados de sessão apenas na memória de uma função?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Todos os clientes passam a compartilhar o mesmo navegador.', FALSE),
(@questao_instalada_id, 'O armazenamento se torna automaticamente permanente.', FALSE),
(@questao_instalada_id, 'Uma invocação posterior pode ocorrer em outra instância.', TRUE),
(@questao_instalada_id, 'A sessão fica criptografada por definição.', FALSE);

-- Origem: seeds/modulo_3/questoes_tcc3_dificil.sql

SET @quiz_tcc3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual análise avalia os impactos de um projeto na sociedade?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Financeira', FALSE),
(@questao_instalada_id, 'Técnica', FALSE),
(@questao_instalada_id, 'Social', TRUE),
(@questao_instalada_id, 'Econômica', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que define os resultados que um projeto pretende alcançar?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Produções científicas', FALSE),
(@questao_instalada_id, 'Metas e objetivos', TRUE),
(@questao_instalada_id, 'Tabulação', FALSE),
(@questao_instalada_id, 'Simbologia', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual ferramenta gráfica é utilizada para representar a distribuição de frequências de dados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fluxograma', FALSE),
(@questao_instalada_id, 'Organograma', FALSE),
(@questao_instalada_id, 'Histograma', TRUE),
(@questao_instalada_id, 'Cronograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual fator está diretamente relacionado ao cumprimento dos resultados esperados do projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fator crítico de sucesso', TRUE),
(@questao_instalada_id, 'Pesquisa documental', FALSE),
(@questao_instalada_id, 'Codificação', FALSE),
(@questao_instalada_id, 'Terminologia', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual etapa ocorre após a organização dos dados e tem como objetivo explicar os resultados obtidos?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Coleta de dados', FALSE),
(@questao_instalada_id, 'Formatação ABNT', FALSE),
(@questao_instalada_id, 'Análise dos dados', TRUE),
(@questao_instalada_id, 'Levantamento bibliográfico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que caracteriza uma boa pergunta de pesquisa?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Deve ser clara, específica e possível de investigar', TRUE),
(@questao_instalada_id, 'Deve ser sempre respondida com "sim" ou "não"', FALSE),
(@questao_instalada_id, 'Deve conter várias perguntas diferentes', FALSE),
(@questao_instalada_id, 'Deve apresentar diretamente os resultados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a relação entre problema de pesquisa e objetivo geral?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O objetivo geral deve estar relacionado à busca de resposta para o problema', TRUE),
(@questao_instalada_id, 'Não existe relação entre eles', FALSE),
(@questao_instalada_id, 'O problema deve apresentar os resultados finais', FALSE),
(@questao_instalada_id, 'O objetivo geral deve substituir o problema', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Em um projeto de software, o que pode acontecer quando os requisitos não são definidos corretamente?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O sistema pode não atender às necessidades dos usuários', TRUE),
(@questao_instalada_id, 'O projeto sempre termina mais rápido', FALSE),
(@questao_instalada_id, 'Os custos sempre diminuem', FALSE),
(@questao_instalada_id, 'A qualidade sempre aumenta', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a principal finalidade de validar os requisitos de um sistema?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verificar se eles estão corretos, completos e atendem às necessidades do projeto', TRUE),
(@questao_instalada_id, 'Escolher a capa do TCC', FALSE),
(@questao_instalada_id, 'Definir a quantidade de páginas do trabalho', FALSE),
(@questao_instalada_id, 'Substituir os testes do sistema', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Em um TCC de desenvolvimento de sistemas, por que é importante relacionar a teoria à prática?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para demonstrar como os conceitos estudados são aplicados no desenvolvimento da solução', TRUE),
(@questao_instalada_id, 'Para aumentar o número de páginas sem necessidade', FALSE),
(@questao_instalada_id, 'Para eliminar a metodologia', FALSE),
(@questao_instalada_id, 'Para substituir os resultados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é uma análise de viabilidade técnica?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Avaliação da possibilidade de desenvolver o projeto utilizando tecnologias e recursos disponíveis', TRUE),
(@questao_instalada_id, 'Avaliação exclusiva do retorno financeiro', FALSE),
(@questao_instalada_id, 'Análise dos impactos ambientais', FALSE),
(@questao_instalada_id, 'Avaliação da formatação do documento', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Por que a análise de viabilidade econômica é importante em um projeto de software?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Para verificar se os custos e recursos financeiros são compatíveis com o projeto', TRUE),
(@questao_instalada_id, 'Para escolher a linguagem de programação exclusivamente', FALSE),
(@questao_instalada_id, 'Para definir os objetivos específicos', FALSE),
(@questao_instalada_id, 'Para criar o referencial teórico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que pode ser considerado um risco em um projeto de desenvolvimento de sistemas?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um evento que pode afetar negativamente os objetivos do projeto', TRUE),
(@questao_instalada_id, 'Uma referência bibliográfica', FALSE),
(@questao_instalada_id, 'Uma regra de formatação', FALSE),
(@questao_instalada_id, 'Um resultado já confirmado', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a importância da gestão de riscos em um projeto?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Identificar, avaliar e buscar reduzir possíveis problemas que afetem o projeto', TRUE),
(@questao_instalada_id, 'Eliminar a necessidade de planejamento', FALSE),
(@questao_instalada_id, 'Substituir os testes do software', FALSE),
(@questao_instalada_id, 'Evitar qualquer alteração no projeto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Em uma pesquisa, qual é a finalidade de uma amostra?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Representar uma parte da população estudada para possibilitar a coleta e análise de dados', TRUE),
(@questao_instalada_id, 'Substituir obrigatoriamente todos os dados existentes', FALSE),
(@questao_instalada_id, 'Eliminar a necessidade de análise', FALSE),
(@questao_instalada_id, 'Definir a metodologia automaticamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual situação pode indicar um problema na coleta de dados?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Dados incompletos, inconsistentes ou obtidos de forma inadequada', TRUE),
(@questao_instalada_id, 'Dados organizados e revisados', FALSE),
(@questao_instalada_id, 'Questionários respondidos corretamente', FALSE),
(@questao_instalada_id, 'Informações devidamente registradas', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a função da conclusão em um TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Retomar os principais resultados e verificar o alcance dos objetivos propostos', TRUE),
(@questao_instalada_id, 'Apresentar novas informações sem relação com a pesquisa', FALSE),
(@questao_instalada_id, 'Listar apenas as referências', FALSE),
(@questao_instalada_id, 'Descrever somente os custos do projeto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Por que as referências bibliográficas são importantes em um TCC?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Permitem identificar as fontes utilizadas e dão fundamentação ao trabalho', TRUE),
(@questao_instalada_id, 'Servem apenas para aumentar o número de páginas', FALSE),
(@questao_instalada_id, 'Substituem a metodologia', FALSE),
(@questao_instalada_id, 'Apresentam somente os resultados da pesquisa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Em um projeto de desenvolvimento de sistemas, o que pode ser considerado um fator crítico de sucesso?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma condição essencial para que o projeto alcance seus objetivos', TRUE),
(@questao_instalada_id, 'Uma informação sem relação com o projeto', FALSE),
(@questao_instalada_id, 'Um erro de programação', FALSE),
(@questao_instalada_id, 'Uma referência bibliográfica', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Um projeto possui orçamento limitado, prazo curto e diversas funcionalidades solicitadas. Qual conceito do gerenciamento de projetos ajuda a analisar esse cenário?', 'DIFICIL', 15, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Triângulo da Gestão de Projetos', TRUE),
(@questao_instalada_id, 'Referencial teórico', FALSE),
(@questao_instalada_id, 'Pesquisa bibliográfica', FALSE),
(@questao_instalada_id, 'Definição técnica', FALSE);

-- Origem: seeds/modulo_3/questoes_tcc3_facil.sql

SET @quiz_tcc3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que reúne os estudos e pesquisas já publicados sobre um tema?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Cronograma', FALSE),
(@questao_instalada_id, 'Referencial teórico', TRUE),
(@questao_instalada_id, 'Fluxograma', FALSE),
(@questao_instalada_id, 'Histograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Como são chamadas as publicações usadas para fundamentar uma pesquisa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Produções científicas', TRUE),
(@questao_instalada_id, 'Recursos financeiros', FALSE),
(@questao_instalada_id, 'Metas do projeto', FALSE),
(@questao_instalada_id, 'Requisitos técnicos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que apresenta o significado de termos técnicos e científicos?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fluxograma', FALSE),
(@questao_instalada_id, 'Cronograma', FALSE),
(@questao_instalada_id, 'Definições técnicas', TRUE),
(@questao_instalada_id, 'Tabulação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual ferramenta representa visualmente as etapas de um processo?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Histograma', FALSE),
(@questao_instalada_id, 'Fluxograma', TRUE),
(@questao_instalada_id, 'Relatório', FALSE),
(@questao_instalada_id, 'Questionário', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual norma é utilizada na formatação de trabalhos acadêmicos no Brasil?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'ISO', FALSE),
(@questao_instalada_id, 'IEEE', FALSE),
(@questao_instalada_id, 'ABNT', TRUE),
(@questao_instalada_id, 'UML', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é um Trabalho de Conclusão de Curso (TCC)?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Um documento sem finalidade acadêmica', FALSE),
(@questao_instalada_id, 'Um trabalho desenvolvido para demonstrar conhecimentos adquiridos no curso', TRUE),
(@questao_instalada_id, 'Um relatório exclusivamente financeiro', FALSE),
(@questao_instalada_id, 'Um manual de instalação de software', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a principal finalidade de uma introdução em um TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apresentar o tema e contextualizar o trabalho', TRUE),
(@questao_instalada_id, 'Apresentar somente os resultados', FALSE),
(@questao_instalada_id, 'Mostrar apenas as referências', FALSE),
(@questao_instalada_id, 'Listar os erros do projeto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é o tema de uma pesquisa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O conjunto de resultados obtidos', FALSE),
(@questao_instalada_id, 'O assunto principal que será estudado', TRUE),
(@questao_instalada_id, 'A lista de referências', FALSE),
(@questao_instalada_id, 'O cronograma do projeto', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual elemento apresenta aquilo que o pesquisador pretende investigar?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Problema de pesquisa', TRUE),
(@questao_instalada_id, 'Sumário', FALSE),
(@questao_instalada_id, 'Capa', FALSE),
(@questao_instalada_id, 'Referências', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Para que serve um cronograma em um projeto?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Organizar as atividades ao longo do tempo', TRUE),
(@questao_instalada_id, 'Apresentar somente os resultados', FALSE),
(@questao_instalada_id, 'Definir a bibliografia', FALSE),
(@questao_instalada_id, 'Representar a distribuição de frequências', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual elemento apresenta as fontes utilizadas no desenvolvimento do TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Referências', TRUE),
(@questao_instalada_id, 'Introdução', FALSE),
(@questao_instalada_id, 'Objetivos', FALSE),
(@questao_instalada_id, 'Metodologia', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é uma hipótese?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma possível resposta ou explicação para um problema de pesquisa', TRUE),
(@questao_instalada_id, 'Uma lista de livros', FALSE),
(@questao_instalada_id, 'Uma ferramenta gráfica', FALSE),
(@questao_instalada_id, 'Um tipo de cronograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual seção explica como a pesquisa será realizada?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Metodologia', TRUE),
(@questao_instalada_id, 'Conclusão', FALSE),
(@questao_instalada_id, 'Capa', FALSE),
(@questao_instalada_id, 'Referências', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é uma pesquisa bibliográfica?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pesquisa baseada em livros, artigos e outras publicações', TRUE),
(@questao_instalada_id, 'Pesquisa realizada apenas por entrevistas', FALSE),
(@questao_instalada_id, 'Pesquisa realizada somente em laboratórios', FALSE),
(@questao_instalada_id, 'Pesquisa baseada apenas em gráficos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é uma característica de uma fonte científica confiável?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Possui informações sem autoria', FALSE),
(@questao_instalada_id, 'Apresenta informações fundamentadas e verificáveis', TRUE),
(@questao_instalada_id, 'Não possui referências', FALSE),
(@questao_instalada_id, 'É sempre publicada em redes sociais', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual elemento geralmente aparece no início de um TCC?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Capa', TRUE),
(@questao_instalada_id, 'Conclusão', FALSE),
(@questao_instalada_id, 'Análise de dados', FALSE),
(@questao_instalada_id, 'Apêndice', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que são objetivos em uma pesquisa?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Resultados que o trabalho pretende alcançar', TRUE),
(@questao_instalada_id, 'Apenas as referências utilizadas', FALSE),
(@questao_instalada_id, 'As dificuldades encontradas pelo pesquisador', FALSE),
(@questao_instalada_id, 'Os gráficos da pesquisa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual recurso pode ser utilizado para coletar informações de participantes?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Questionário', TRUE),
(@questao_instalada_id, 'Histograma', FALSE),
(@questao_instalada_id, 'Fluxograma', FALSE),
(@questao_instalada_id, 'Cronograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que significa pesquisar?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Buscar informações de maneira organizada para responder a uma questão', TRUE),
(@questao_instalada_id, 'Copiar informações da internet', FALSE),
(@questao_instalada_id, 'Criar somente gráficos', FALSE),
(@questao_instalada_id, 'Elaborar apenas um cronograma', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual parte do TCC apresenta uma síntese dos principais resultados e conclusões?', 'FACIL', 5, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Introdução', FALSE),
(@questao_instalada_id, 'Conclusão', TRUE),
(@questao_instalada_id, 'Referencial teórico', FALSE),
(@questao_instalada_id, 'Capa', FALSE);

-- Origem: seeds/modulo_3/questoes_tcc3_medio.sql

SET @quiz_tcc3_id = (
    SELECT q.id
    FROM quiz q
    INNER JOIN disciplina d
        ON d.id = q.disciplina_id
    WHERE d.nome = 'Desenvolvimento do Trabalho de Conclusão de Curso (TCC) em Desenvolvimento de Sistemas'
      AND d.modulo = 3
    LIMIT 1
);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual etapa organiza os dados em tabelas para facilitar a análise?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Codificação', FALSE),
(@questao_instalada_id, 'Seleção', FALSE),
(@questao_instalada_id, 'Tabulação', TRUE),
(@questao_instalada_id, 'Interpretação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que consiste em atribuir códigos aos dados coletados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Codificação', TRUE),
(@questao_instalada_id, 'Especificação', FALSE),
(@questao_instalada_id, 'Interpretação', FALSE),
(@questao_instalada_id, 'Compilação', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual fase busca dar significado aos resultados obtidos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Seleção', FALSE),
(@questao_instalada_id, 'Interpretação', TRUE),
(@questao_instalada_id, 'Cronograma', FALSE),
(@questao_instalada_id, 'Simbologia', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual análise verifica se um projeto pode ser realizado com os recursos tecnológicos disponíveis?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Social', FALSE),
(@questao_instalada_id, 'Econômica', FALSE),
(@questao_instalada_id, 'Técnica', TRUE),
(@questao_instalada_id, 'Ambiental', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'No gerenciamento de projetos, quais elementos compõem o Triângulo da Gestão de Projetos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Escopo, custo e tempo', TRUE),
(@questao_instalada_id, 'Objetivo, hipótese e método', FALSE),
(@questao_instalada_id, 'Qualidade, relatório e gráfico', FALSE),
(@questao_instalada_id, 'Recurso, produção e análise', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é a metodologia de pesquisa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'O conjunto de métodos e procedimentos utilizados na pesquisa', TRUE),
(@questao_instalada_id, 'A lista de resultados finais', FALSE),
(@questao_instalada_id, 'A capa do trabalho', FALSE),
(@questao_instalada_id, 'A lista de palavras-chave', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual pesquisa utiliza entrevistas, questionários ou observações para obter informações?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Pesquisa de campo', TRUE),
(@questao_instalada_id, 'Pesquisa bibliográfica', FALSE),
(@questao_instalada_id, 'Pesquisa documental exclusivamente', FALSE),
(@questao_instalada_id, 'Pesquisa histórica exclusivamente', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a função do objetivo geral de uma pesquisa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Apresentar a finalidade principal do estudo', TRUE),
(@questao_instalada_id, 'Apresentar todas as referências', FALSE),
(@questao_instalada_id, 'Descrever apenas os custos', FALSE),
(@questao_instalada_id, 'Mostrar somente os gráficos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Para que servem os objetivos específicos?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Detalhar ações necessárias para alcançar o objetivo geral', TRUE),
(@questao_instalada_id, 'Substituir a conclusão', FALSE),
(@questao_instalada_id, 'Apresentar somente os resultados financeiros', FALSE),
(@questao_instalada_id, 'Formatar o documento', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é uma variável em uma pesquisa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma característica que pode assumir diferentes valores', TRUE),
(@questao_instalada_id, 'Uma referência bibliográfica', FALSE),
(@questao_instalada_id, 'Um tipo de gráfico', FALSE),
(@questao_instalada_id, 'Uma parte da capa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual ferramenta pode representar a sequência de atividades de um projeto?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Fluxograma', TRUE),
(@questao_instalada_id, 'Bibliografia', FALSE),
(@questao_instalada_id, 'Questionário', FALSE),
(@questao_instalada_id, 'Referencial teórico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é levantamento bibliográfico?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Busca e seleção de materiais relacionados ao tema pesquisado', TRUE),
(@questao_instalada_id, 'Criação de um banco de dados', FALSE),
(@questao_instalada_id, 'Desenvolvimento de um aplicativo', FALSE),
(@questao_instalada_id, 'Criação de um cronograma financeiro', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a finalidade da análise de viabilidade econômica?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Verificar se o projeto é financeiramente possível', TRUE),
(@questao_instalada_id, 'Avaliar apenas os impactos sociais', FALSE),
(@questao_instalada_id, 'Escolher a fonte bibliográfica', FALSE),
(@questao_instalada_id, 'Definir a capa do TCC', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que caracteriza uma pesquisa qualitativa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Busca compreender características, opiniões e significados', TRUE),
(@questao_instalada_id, 'Trabalha somente com cálculos matemáticos', FALSE),
(@questao_instalada_id, 'Utiliza exclusivamente porcentagens', FALSE),
(@questao_instalada_id, 'Não utiliza coleta de dados', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que caracteriza uma pesquisa quantitativa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Trabalha principalmente com dados mensuráveis e números', TRUE),
(@questao_instalada_id, 'Trabalha apenas com opiniões', FALSE),
(@questao_instalada_id, 'Não utiliza tabelas', FALSE),
(@questao_instalada_id, 'Não permite análise estatística', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a função de um gráfico em uma pesquisa?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Facilitar a visualização e compreensão dos dados', TRUE),
(@questao_instalada_id, 'Substituir obrigatoriamente a metodologia', FALSE),
(@questao_instalada_id, 'Apresentar apenas referências', FALSE),
(@questao_instalada_id, 'Definir os objetivos', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que deve ser feito antes da análise dos dados coletados?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Organizar e preparar os dados', TRUE),
(@questao_instalada_id, 'Apagar os dados', FALSE),
(@questao_instalada_id, 'Ignorar informações incompletas sem avaliação', FALSE),
(@questao_instalada_id, 'Elaborar somente a capa', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'Qual é a função de um requisito em um projeto de software?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Descrever uma necessidade ou condição que o sistema deve atender', TRUE),
(@questao_instalada_id, 'Definir somente a aparência da capa', FALSE),
(@questao_instalada_id, 'Apresentar as referências do TCC', FALSE),
(@questao_instalada_id, 'Organizar o cronograma acadêmico', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é um requisito funcional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma função ou comportamento que o sistema deve executar', TRUE),
(@questao_instalada_id, 'Uma regra de formatação do TCC', FALSE),
(@questao_instalada_id, 'Um requisito relacionado somente ao custo', FALSE),
(@questao_instalada_id, 'Uma referência bibliográfica', FALSE);

INSERT INTO questao (quiz_id, enunciado, dificuldade, pontos, tempo_limite_segundos) VALUES
(@quiz_tcc3_id, 'O que é um requisito não funcional?', 'MEDIO', 10, 15);

SET @questao_instalada_id = LAST_INSERT_ID();

INSERT INTO alternativa (questao_id, texto_alternativa, is_correta) VALUES
(@questao_instalada_id, 'Uma característica relacionada à qualidade, desempenho, segurança ou usabilidade do sistema', TRUE),
(@questao_instalada_id, 'Uma função obrigatoriamente executada pelo usuário', FALSE),
(@questao_instalada_id, 'Um objetivo específico da pesquisa', FALSE),
(@questao_instalada_id, 'Uma fonte científica', FALSE);
    COMMIT;
END $$
DELIMITER ;
CALL instalar_conteudo_escola();
-- Mantida como marcador de instalacao; nao chama-la novamente.

-- VERIFICACAO SOMENTE LEITURA: executar apos a instalacao.
USE quiz_ds_escola;
SELECT DATABASE() AS banco, VERSION() AS versao;
SELECT 'disciplina' AS item, COUNT(*) AS encontrado, 20 AS esperado FROM disciplina
UNION ALL SELECT 'quiz', COUNT(*), 20 FROM quiz
UNION ALL SELECT 'questao', COUNT(*), 1200 FROM questao
UNION ALL SELECT 'alternativa', COUNT(*), 4800 FROM alternativa;
-- As proximas consultas devem retornar ZERO linhas.
SELECT d.id, d.nome, COUNT(q.id) AS quizzes
FROM disciplina d LEFT JOIN quiz q ON q.disciplina_id=d.id
GROUP BY d.id,d.nome HAVING COUNT(q.id)<>1;
SELECT q.id, q.titulo, COUNT(p.id) AS questoes,
 SUM(p.dificuldade='FACIL') AS faceis,
 SUM(p.dificuldade='MEDIO') AS medias,
 SUM(p.dificuldade='DIFICIL') AS dificeis
FROM quiz q LEFT JOIN questao p ON p.quiz_id=q.id
GROUP BY q.id,q.titulo
HAVING COUNT(p.id)<>60 OR faceis<>20 OR medias<>20 OR dificeis<>20;
SELECT q.id, COUNT(a.id) AS alternativas, COALESCE(SUM(a.is_correta),0) AS corretas
FROM questao q LEFT JOIN alternativa a ON a.questao_id=q.id
GROUP BY q.id HAVING COUNT(a.id)<>4 OR COALESCE(SUM(a.is_correta),0)<>1;
SELECT id FROM questao WHERE tempo_limite_segundos<>15
 OR NOT ((dificuldade='FACIL' AND pontos=5)
 OR (dificuldade='MEDIO' AND pontos=10)
 OR (dificuldade='DIFICIL' AND pontos=15));
SELECT quiz_id,enunciado,COUNT(*) AS repeticoes FROM questao
GROUP BY quiz_id,enunciado HAVING COUNT(*)>1;
-- Inventario esperado: 8 tabelas; avatar e iniciada_em; 3 procedures da aplicacao + instalador; 2 triggers.
SELECT TABLE_NAME FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME;
SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND ((TABLE_NAME='usuario' AND COLUMN_NAME='avatar')
 OR (TABLE_NAME='tentativa_questao' AND COLUMN_NAME='iniciada_em'));
SELECT ROUTINE_NAME FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA=DATABASE() ORDER BY ROUTINE_NAME;
SELECT TRIGGER_NAME FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME;
-- Cadastrar o primeiro usuario pela tela, depois consultar os IDs atuais (nao reutilizar IDs 14/9 dos testes antigos).
SELECT d.id AS materiaId,d.nome,d.modulo,q.id AS quizId
FROM disciplina d JOIN quiz q ON q.disciplina_id=d.id ORDER BY d.modulo,d.nome;
