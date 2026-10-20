const pool = require("../config/database");

const listarDisciplinas = async () => {
    const [rows] = await pool.query(
        "SELECT id, nome, descricao FROM disciplina ORDER BY nome"
    );

    return rows;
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