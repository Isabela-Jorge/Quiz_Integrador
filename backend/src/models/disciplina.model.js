const pool = require("../config/database");

const listarDisciplinas = async () => {
    const [rows] = await pool.query(
        `SELECT
            d.id AS disciplinaId,
            d.nome,
            d.descricao,
            COUNT(qu.id) AS totalQuestoes
         FROM disciplina AS d
         LEFT JOIN quiz AS q
            ON q.disciplina_id = d.id
         LEFT JOIN questao AS qu
            ON qu.quiz_id = q.id
         GROUP BY d.id, d.nome, d.descricao
         ORDER BY d.nome, d.id`
    );

    return rows.map((row) => ({
        disciplinaId: Number(row.disciplinaId),
        nome: row.nome,
        descricao: row.descricao,
        totalQuestoes: Number(row.totalQuestoes)
    }));
};

const buscarDisciplinaPorId = async (id) => {
    const [rows] = await pool.execute(
        "SELECT id, nome, descricao FROM disciplina WHERE id = ?",
        [id]
    );

    return rows[0] || null;
};

module.exports = {
    listarDisciplinas,
    buscarDisciplinaPorId
};