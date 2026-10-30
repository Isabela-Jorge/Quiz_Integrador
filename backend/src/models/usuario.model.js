const pool = require("../config/database");

// Busca um usuário pelo login
const buscarPorUsuario = async (usuario) => {
    const [rows] = await pool.execute(
        `SELECT
            id,
            nome,
            usuario,
            email,
            senha,
            tipo
         FROM usuario
         WHERE usuario = ?`,
        [usuario]
    );

    return rows[0] || null;
};

// Busca um usuário pelo ID
const buscarPorId = async (id) => {
    const [rows] = await pool.execute(
        `SELECT
            id,
            nome,
            usuario,
            email,
            tipo
         FROM usuario
         WHERE id = ?`,
        [id]
    );

    return rows[0] || null;
};

module.exports = {
    buscarPorUsuario,
    buscarPorId
};