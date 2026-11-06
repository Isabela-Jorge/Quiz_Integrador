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

// Busca os dados do usuário autenticado, incluindo o avatar.
const buscarPorId = async (id) => {
    const [rows] = await pool.execute(
        `SELECT
            id,
            nome,
            usuario,
            email,
            tipo,
            avatar
         FROM usuario
         WHERE id = ?`,
        [id]
    );

    return rows[0] || null;
};

// Atualiza o nome e o avatar do usuário identificado pelo token.
const atualizarPerfil = async (id, nome, avatar) => {
    const [resultado] = await pool.execute(
        `UPDATE usuario
         SET nome = ?, avatar = ?
         WHERE id = ?`,
        [nome, avatar, id]
    );

    return resultado.affectedRows;
};

module.exports = {
    buscarPorUsuario,
    buscarPorId,
    atualizarPerfil
};