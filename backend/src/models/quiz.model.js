const pool = require("../config/database");

const TEMPO_QUESTAO_SEGUNDOS = 30;

const listarQuizzes = async () => {
    const [rows] = await pool.query(`
        SELECT
            q.id,
            q.titulo,
            q.disciplina_id,
            d.nome AS disciplina
        FROM quiz AS q
        INNER JOIN disciplina AS d
            ON q.disciplina_id = d.id
        ORDER BY q.id
    `);

    return rows;
};

const buscarQuizPorId = async (id) => {
    const [rows] = await pool.execute(`
        SELECT
            q.id,
            q.titulo,
            q.disciplina_id,
            d.nome AS disciplina
        FROM quiz AS q
        INNER JOIN disciplina AS d
            ON q.disciplina_id = d.id
        WHERE q.id = ?
    `, [id]);

    return rows[0] || null;
};

const listarQuizzesPorDisciplina = async (disciplinaId) => {
    const [rows] = await pool.execute(`
        SELECT
            q.id,
            q.titulo,
            q.disciplina_id,
            d.nome AS disciplina
        FROM quiz AS q
        INNER JOIN disciplina AS d
            ON q.disciplina_id = d.id
        WHERE q.disciplina_id = ?
        ORDER BY q.id
    `, [disciplinaId]);

    return rows;
};

const criarTentativaQuiz = async (usuarioId, materiaId, refazer) => {
    const conexao = await pool.getConnection();

    try {
        await conexao.beginTransaction();

        // Serializa pedidos de início feitos pelo mesmo aluno.
        await conexao.execute(
            "SELECT id FROM usuario WHERE id = ? FOR UPDATE",
            [usuarioId]
        );

        const [quizzes] = await conexao.execute(`
            SELECT id
            FROM quiz
            WHERE disciplina_id = ?
            LIMIT 2
        `, [materiaId]);

        if (quizzes.length !== 1) {
            await conexao.rollback();
            return {
                erro: quizzes.length === 0
                    ? "QUIZ_NAO_ENCONTRADO"
                    : "MAIS_DE_UM_QUIZ_NA_MATERIA"
            };
        }

        const quizId = quizzes[0].id;

        // RN11: se já concluiu o quiz da matéria, deve usar Refazer quiz.
        const [tentativas] = await conexao.execute(`
            SELECT t.id, t.quiz_id, t.status
            FROM tentativa AS t
            INNER JOIN quiz AS q ON q.id = t.quiz_id
            WHERE t.usuario_id = ?
            AND q.disciplina_id = ?
            ORDER BY t.id DESC
            FOR UPDATE
        `, [usuarioId, materiaId]);

        const concluida = tentativas.find(t => t.status === "FINALIZADA");

        // Impede criar duas tentativas abertas para a mesma matéria.
        if (!refazer && tentativas.some(t => t.status === "EM_ANDAMENTO")) {
            await conexao.rollback();
            return { erro: "QUIZ_EM_ANDAMENTO" };
        }

        if (!refazer && concluida) {
            await conexao.rollback();
            return { erro: "QUIZ_JA_CONCLUIDO" };
        }

        // No fluxo de refazer, a tentativa anterior precisa estar concluída.
        if (refazer && !concluida) {
            await conexao.rollback();
            return { erro: "TENTATIVA_CONCLUIDA_NAO_ENCONTRADA" };
        }

        // Se houver registros conflitantes, preserva os dados para revisão.
        if (refazer && (tentativas.length !== 1 || concluida.quiz_id !== quizId)) {
            await conexao.rollback();
            return { erro: "TENTATIVA_AMBIGUA" };
        }

        const tentativaAnteriorId = refazer ? concluida.id : null;

        if (refazer) {
            const [vinculosAnteriores] = await conexao.execute(`
                SELECT questao_id
                FROM tentativa_questao
                WHERE tentativa_id = ? AND quiz_id = ?
            `, [tentativaAnteriorId, quizId]);

            // Precisamos conhecer as 10 questões anteriores para garantir a exclusão.
            if (vinculosAnteriores.length !== 10) {
                await conexao.rollback();
                return { erro: "TENTATIVA_ANTERIOR_INCOMPLETA" };
            }
        }

        const [questoes] = await conexao.execute(`
            SELECT q.id, q.enunciado, q.dificuldade
            FROM questao AS q
            WHERE q.quiz_id = ?
            AND NOT EXISTS (
                SELECT 1
                FROM tentativa_questao AS tq
                WHERE tq.tentativa_id = ?
                    AND tq.quiz_id = q.quiz_id
                    AND tq.questao_id = q.id
            )
            ORDER BY RAND()
            LIMIT 10
        `, [quizId, tentativaAnteriorId]);

        if (questoes.length !== 10) {
            await conexao.rollback();
            return { erro: "QUESTOES_INSUFICIENTES" };
        }

        const [primeiraQuestao] = questoes;
        const [alternativas] = await conexao.execute(`
            SELECT id, texto_alternativa AS texto
            FROM alternativa
            WHERE questao_id = ?
            ORDER BY id
        `, [primeiraQuestao.id]);

        const [resultado] = await conexao.execute(
            "CALL sp_iniciar_tentativa(?, ?)",
            [usuarioId, quizId]
        );
        const tentativaId = resultado[0][0].tentativa_id;

        const vinculos = questoes.map((questao, indice) => [
            tentativaId,
            quizId,
            questao.id,
            indice + 1
        ]);

        await conexao.query(`
            INSERT INTO tentativa_questao
                (tentativa_id, quiz_id, questao_id, ordem)
            VALUES ?
        `, [vinculos]);

        if (refazer) {
            // Remove primeiro os registros que dependem da tentativa anterior.
            await conexao.execute(
                "DELETE FROM resposta_aluno WHERE tentativa_id = ?",
                [tentativaAnteriorId]
            );

            await conexao.execute(
                "DELETE FROM tentativa_questao WHERE tentativa_id = ?",
                [tentativaAnteriorId]
            );

            await conexao.execute(
                "DELETE FROM tentativa WHERE id = ? AND usuario_id = ? AND quiz_id = ?",
                [tentativaAnteriorId, usuarioId, quizId]
            );
        }

        // Inicia o prazo somente da primeira questão.
        await conexao.execute(
            `UPDATE tentativa_questao
             SET iniciada_em = NOW(3)
             WHERE tentativa_id = ?
               AND quiz_id = ?
               AND ordem = 1
               AND iniciada_em IS NULL`,
            [tentativaId, quizId]
        );

        await conexao.commit();

        return {
            // Identifica o quiz iniciado ou refeito.
            quizId,
            questaoAtual: {
                id: primeiraQuestao.id,
                enunciado: primeiraQuestao.enunciado,
                // Lista as opções sem revelar a alternativa correta.
                alternativas,
                dificuldade: primeiraQuestao.dificuldade
                    // Separa as letras dos acentos.
                    .normalize("NFD")
                    // Remove os acentos.
                    .replace(/[\u0300-\u036f]/g, "")
                    // Converte o texto para minúsculas.
                    .toLowerCase()
                    // Ajusta "medio" para "media", conforme o contrato da API.
                    .replace(/^medio$/, "media"),
                // Informa o limite ao frontend. A contagem é feita separadamente.
                tempoLimiteSegundos: TEMPO_QUESTAO_SEGUNDOS,
                // O quiz começa na primeira questão e possui 10 questões.
                numero: 1,
                totalQuestoes: 10
            }
        };
    } catch (erro) {
        await conexao.rollback();
        throw erro;
    } finally {
        conexao.release();
    }
};

const responderQuiz = async (usuarioId, quizId, questaoId, alternativaId) => {
    const conexao = await pool.getConnection();
    let confirmou = false;

    try {
        // Usa a mesma conexão para gravar a resposta e, se for a última,
        // finalizar a tentativa na mesma transação.
        await conexao.beginTransaction();

        // Prioriza tentativas abertas e bloqueia as linhas durante a operação.
        // O LIMIT 2 permite detectar se há mais de uma tentativa aberta.
        const [tentativas] = await conexao.execute(`
            SELECT id, status
            FROM tentativa
            WHERE usuario_id = ? AND quiz_id = ?
            ORDER BY (status = 'EM_ANDAMENTO') DESC, id DESC
            LIMIT 2
            FOR UPDATE
        `, [usuarioId, quizId]);

        const abertas = tentativas.filter(
            tentativa => tentativa.status === "EM_ANDAMENTO"
        );

        if (abertas.length > 1) {
            return { erro: "TENTATIVA_AMBIGUA" };
        }

        // Se não houver tentativa aberta, consulta a mais recente para
        // reconhecer um possível reenvio da última resposta.
        const tentativa = abertas[0] ?? tentativas[0];

        if (!tentativa) {
            return { erro: "TENTATIVA_NAO_ENCONTRADA" };
        }

        // Busca as questões na ordem do sorteio.
        // O LEFT JOIN mantém as questões que ainda não têm resposta.
        const [questoes] = await conexao.execute(`
            SELECT
                q.id,
                q.enunciado,
                q.dificuldade,
                q.pontos,
                tq.ordem,
                tq.iniciada_em,
                TIMESTAMPDIFF(
                    MICROSECOND,
                    tq.iniciada_em,
                    NOW(3)
                ) AS tempo_decorrido_micros,
                ra.id AS resposta_id
            FROM tentativa_questao AS tq
            INNER JOIN questao AS q
                ON q.id = tq.questao_id AND q.quiz_id = tq.quiz_id
            LEFT JOIN resposta_aluno AS ra
                ON ra.tentativa_id = tq.tentativa_id
               AND ra.questao_id = tq.questao_id
            WHERE tq.tentativa_id = ?
            ORDER BY tq.ordem
        `, [tentativa.id]);

        // O controller vai converter este erro em HTTP 409.
        if (questoes.some(q => q.id === questaoId && q.resposta_id !== null)) {
            return { erro: "QUESTAO_JA_RESPONDIDA" };
        }

        if (tentativa.status !== "EM_ANDAMENTO") {
            return { erro: "TENTATIVA_ENCERRADA" };
        }

        if (questoes.length !== 10) {
            return { erro: "TENTATIVA_INCOMPLETA" };
        }

        // A primeira questão sem resposta é a atual.
        // A segunda, se existir, será exibida depois desta resposta.
        const pendentes = questoes.filter(q => q.resposta_id === null);
        const [atual, proxima] = pendentes;

        if (atual?.id !== questaoId) {
            return { erro: "QUESTAO_FORA_DA_ORDEM" };
        }

        const [alternativas] = await conexao.execute(`
            SELECT id, is_correta
            FROM alternativa
            WHERE questao_id = ?
        `, [questaoId]);

        // Cada questão deve ter exatamente uma alternativa correta.
        const gabarito = alternativas.filter(a => Number(a.is_correta) === 1);

        if (gabarito.length !== 1) {
            return { erro: "GABARITO_INVALIDO" };
        }

        // null representa tempo esgotado. Se houver uma alternativa,
        // ela precisa pertencer à questão atual.
        if (alternativaId !== null && !alternativas.some(a => a.id === alternativaId)) {
            return { erro: "ALTERNATIVA_INVALIDA" };
        }

        // Não aceita resposta sem um início de prazo registrado.
        if (
            atual.iniciada_em === null ||
            atual.tempo_decorrido_micros === null
        ) {
            return { erro: "QUESTAO_SEM_INICIO_REGISTRADO" };
        }

        const tempoEsgotado =
            Number(atual.tempo_decorrido_micros) >=
            TEMPO_QUESTAO_SEGUNDOS * 1000000;

        // Após o prazo, registra ausência de resposta.
        const alternativaRegistradaId =
            tempoEsgotado ? null : alternativaId;

        const alternativaCorretaId = gabarito[0].id;
        const correta =
            alternativaRegistradaId === alternativaCorretaId;

        const pontosGanhos = correta ? Number(atual.pontos) : 0;

        await conexao.execute(`
            INSERT INTO resposta_aluno
                (quiz_id, tentativa_id, questao_id, alternativa_escolhida_id)
            VALUES (?, ?, ?, ?)
        `, [quizId, tentativa.id, questaoId, alternativaRegistradaId]);

        let proximaQuestao = null;

        if (proxima) {
            // Inicia o prazo da próxima questão ao liberá-la.
            await conexao.execute(
                `UPDATE tentativa_questao
                 SET iniciada_em = NOW(3)
                 WHERE tentativa_id = ?
                   AND quiz_id = ?
                   AND questao_id = ?
                   AND iniciada_em IS NULL`,
                [tentativa.id, quizId, proxima.id]
            );

            // Envia as opções da próxima questão sem revelar o gabarito.
            const [opcoes] = await conexao.execute(`
                SELECT id, texto_alternativa AS texto
                FROM alternativa
                WHERE questao_id = ?
                ORDER BY id
            `, [proxima.id]);

            // Monta os dados da próxima questão que será enviada ao frontend.
            proximaQuestao = {
                id: proxima.id,
                enunciado: proxima.enunciado,
                // "opcoes" contém as alternativas consultadas no banco.
                alternativas: opcoes,
                // Converte, por exemplo, "Difícil" para "dificil".
                dificuldade: proxima.dificuldade
                    // Separa as letras dos acentos.
                    .normalize("NFD")
                    // Remove os acentos.
                    .replace(/[\u0300-\u036f]/g, "")
                    // Converte o texto para minúsculas.
                    .toLowerCase()
                    // Ajusta "medio" para "media", conforme o contrato da API.
                    .replace(/^medio$/, "media"),
                // Informa o limite ao frontend. A contagem é feita separadamente.
                tempoLimiteSegundos: TEMPO_QUESTAO_SEGUNDOS,
                // Usa a posição gravada em tentativa_questao.
                numero: proxima.ordem,
                totalQuestoes: 10
            };
        } else {
            // Na última questão, soma os pontos das respostas corretas
            // e finaliza a tentativa antes de confirmar a transação.
            const [[{ pontuacao }]] = await conexao.execute(`
                SELECT COALESCE(SUM(q.pontos), 0) AS pontuacao
                FROM resposta_aluno AS ra
                INNER JOIN questao AS q
                    ON q.id = ra.questao_id AND q.quiz_id = ra.quiz_id
                INNER JOIN alternativa AS a
                    ON a.id = ra.alternativa_escolhida_id
                   AND a.questao_id = ra.questao_id
                WHERE ra.tentativa_id = ? AND a.is_correta = 1
            `, [tentativa.id]);

            await conexao.execute(`
                UPDATE tentativa
                SET pontuacao_total = ?,
                    data_hora_fim = NOW(),
                    status = 'FINALIZADA'
                WHERE id = ?
            `, [pontuacao, tentativa.id]);
        }

        await conexao.commit();
        confirmou = true;

        return {
            correta,
            alternativaCorretaId,
            pontosGanhos,
            quizFinalizado: proximaQuestao === null,
            proximaQuestao
        };
    } finally {
        // O finally roda inclusive quando a função retorna um erro mais cedo.
        // Sem commit, desfaz a transação e devolve a conexão ao pool.
        try {
            if (!confirmou) await conexao.rollback();
        } finally {
            conexao.release();
        }
    }
};

const buscarResultadoQuiz = async (usuarioId, quizId) => {
    const [linhas] = await pool.execute(`
        SELECT
            t.pontuacao_total,
            q.disciplina_id,
            pergunta.enunciado,
            COALESCE(a.is_correta, 0) AS correta
        FROM tentativa AS t
        INNER JOIN quiz AS q
            ON q.id = t.quiz_id
        INNER JOIN tentativa_questao AS tq
            ON tq.tentativa_id = t.id AND tq.quiz_id = t.quiz_id
        INNER JOIN questao AS pergunta
            ON pergunta.id = tq.questao_id AND pergunta.quiz_id = tq.quiz_id
        INNER JOIN resposta_aluno AS r
            ON r.tentativa_id = t.id AND r.questao_id = tq.questao_id
        LEFT JOIN alternativa AS a
            ON a.id = r.alternativa_escolhida_id AND a.questao_id = r.questao_id
        WHERE t.id = (
            SELECT id
            FROM tentativa
            WHERE usuario_id = ? AND quiz_id = ?
              AND status = 'FINALIZADA'
            ORDER BY id DESC
            LIMIT 1
        )
        ORDER BY tq.ordem
    `, [usuarioId, quizId]);

    if (linhas.length === 0) {
        return null;
    }

    // Os dados da tentativa são os mesmos em todas as linhas.
    const [resultado] = linhas;

    return {
        pontuacaoTotal: Number(resultado.pontuacao_total),
        materiaId: resultado.disciplina_id,
        questoes: linhas.map(linha => ({
            enunciado: linha.enunciado,
            correta: Number(linha.correta) === 1
        }))
    };
};

const buscarEstadoQuizPorMateria = async (usuarioId, materiaId) => {
    const conexao = await pool.getConnection();

    try {
        await conexao.beginTransaction();

        const [tentativas] = await conexao.execute(`
            SELECT
                t.id,
                t.quiz_id,
                t.status
            FROM tentativa AS t
            INNER JOIN quiz AS q ON q.id = t.quiz_id
            WHERE t.usuario_id = ?
              AND q.disciplina_id = ?
            ORDER BY
                (t.status = 'EM_ANDAMENTO') DESC,
                t.id DESC
            FOR UPDATE
        `, [usuarioId, materiaId]);

        const abertas = tentativas.filter(
            tentativa => tentativa.status === "EM_ANDAMENTO"
        );

        if (abertas.length > 1) {
            return { erro: "TENTATIVA_AMBIGUA" };
        }

        const tentativa = abertas[0] ?? tentativas[0];

        if (!tentativa) {
            return null;
        }

        if (tentativa.status === "FINALIZADA") {
            return {
                tentativaId: tentativa.id,
                quizId: tentativa.quiz_id,
                materiaId,
                finalizado: true,
                questaoAtual: null,
                tempoRestanteMs: 0
            };
        }

        const [questoes] = await conexao.execute(`
            SELECT
                q.id,
                q.enunciado,
                q.dificuldade,
                tq.ordem,
                TIMESTAMPDIFF(
                    MICROSECOND,
                    tq.iniciada_em,
                    NOW(3)
                ) AS tempo_decorrido_micros,
                ra.id AS resposta_id
            FROM tentativa_questao AS tq
            INNER JOIN questao AS q
                ON q.id = tq.questao_id
               AND q.quiz_id = tq.quiz_id
            LEFT JOIN resposta_aluno AS ra
                ON ra.tentativa_id = tq.tentativa_id
               AND ra.questao_id = tq.questao_id
            WHERE tq.tentativa_id = ?
              AND tq.quiz_id = ?
            ORDER BY tq.ordem
        `, [tentativa.id, tentativa.quiz_id]);

        if (questoes.length !== 10) {
            return { erro: "TENTATIVA_INCOMPLETA" };
        }

        const atual = questoes.find(
            questao => questao.resposta_id === null
        );

        if (!atual) {
            return { erro: "TENTATIVA_INCONSISTENTE" };
        }

        if (atual.tempo_decorrido_micros === null) {
            return { erro: "QUESTAO_SEM_INICIO_REGISTRADO" };
        }

        const [alternativas] = await conexao.execute(`
            SELECT id, texto_alternativa AS texto
            FROM alternativa
            WHERE questao_id = ?
            ORDER BY id
        `, [atual.id]);

        const decorridoMs =
            Number(atual.tempo_decorrido_micros) / 1000;

        return {
            tentativaId: tentativa.id,
            quizId: tentativa.quiz_id,
            materiaId,
            finalizado: false,
            tempoRestanteMs: Math.max(
                0,
                Math.min(
                    TEMPO_QUESTAO_SEGUNDOS * 1000,
                    TEMPO_QUESTAO_SEGUNDOS * 1000 - decorridoMs
                )
            ),
            questaoAtual: {
                id: atual.id,
                enunciado: atual.enunciado,
                alternativas,
                dificuldade: atual.dificuldade
                    .normalize("NFD")
                    .replace(/[\u0300-\u036f]/g, "")
                    .toLowerCase()
                    .replace(/^medio$/, "media"),
                tempoLimiteSegundos: TEMPO_QUESTAO_SEGUNDOS,
                numero: atual.ordem,
                totalQuestoes: questoes.length
            }
        };
    } finally {
        // Consulta sem gravação: encerra a transação e libera os bloqueios.
        try {
            await conexao.rollback();
        } finally {
            conexao.release();
        }
    }
};

const iniciarQuiz = (usuarioId, materiaId) =>
    criarTentativaQuiz(usuarioId, materiaId, false);

const refazerQuiz = (usuarioId, materiaId) =>
    criarTentativaQuiz(usuarioId, materiaId, true);

module.exports = {
    listarQuizzes,
    buscarQuizPorId,
    listarQuizzesPorDisciplina,
    iniciarQuiz,
    responderQuiz,
    buscarResultadoQuiz,
    refazerQuiz,
    buscarEstadoQuizPorMateria
};
