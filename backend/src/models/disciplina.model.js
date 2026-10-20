const pool = require("../config/database");

const listarDisciplinas = async () => {
    const [rows] = await pool.query(
        "SELECT id, nome, descricao FROM disciplina ORDER BY nome"
    );

    return rows;
};

module.exports = {
    listarDisciplinas
};