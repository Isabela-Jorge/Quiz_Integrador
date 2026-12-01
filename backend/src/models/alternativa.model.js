const pool = require("../config/database");

const listarAlternativasPorQuestao = async (questaoId) => {
    const [rows] = await pool.execute(`
        SELECT
            id,
            questao_id,
            texto_alternativa
        FROM alternativa
        WHERE questao_id = ?
        ORDER BY id
    `, [questaoId]);

    return rows;
};

module.exports = {
    listarAlternativasPorQuestao
};