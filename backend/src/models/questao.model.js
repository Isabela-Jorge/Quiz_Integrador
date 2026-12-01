const pool = require("../config/database");

const listarQuestoesPorQuiz = async (quizId) => {
    const [rows] = await pool.execute(`
        SELECT
            q.id,
            q.quiz_id,
            q.enunciado,
            q.dificuldade,
            q.pontos,
            q.tempo_limite_segundos
        FROM questao AS q
        WHERE q.quiz_id = ?
        ORDER BY q.id
    `, [quizId]);

    return rows;
};

const listarQuestoesComAlternativas = async (quizId) => {
    const [rows] = await pool.execute(`
        SELECT
            q.id AS questao_id,
            q.quiz_id,
            q.enunciado,
            q.dificuldade,
            q.pontos,
            q.tempo_limite_segundos,
            a.id AS alternativa_id,
            a.texto_alternativa
        FROM questao AS q
        LEFT JOIN alternativa AS a
            ON a.questao_id = q.id
        WHERE q.quiz_id = ?
        ORDER BY q.id, a.id
    `, [quizId]);

    const questoesMap = new Map();

    rows.forEach((row) => {

        if (!questoesMap.has(row.questao_id)) {
            questoesMap.set(row.questao_id, {
                id: row.questao_id,
                quiz_id: row.quiz_id,
                enunciado: row.enunciado,
                dificuldade: row.dificuldade,
                pontos: row.pontos,
                tempo_limite_segundos: row.tempo_limite_segundos,
                alternativas: []
            });
        }

        if (row.alternativa_id !== null) {
            questoesMap.get(row.questao_id).alternativas.push({
                id: row.alternativa_id,
                texto_alternativa: row.texto_alternativa
            });
        }

    });

    return Array.from(questoesMap.values());
};
// LEFT JOIN PERMITE RECUPERAR QUESTAO QUE AINDA NAO POSSUI ALTERNATIVAS CADASTRADAS.

module.exports = {
    listarQuestoesPorQuiz,
    listarQuestoesComAlternativas
};