const pool = require("../config/database");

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

module.exports = {
    listarQuizzes,
    buscarQuizPorId,
    listarQuizzesPorDisciplina
};