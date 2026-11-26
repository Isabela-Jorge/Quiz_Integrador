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
            tipo,
            versao_sessao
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
            avatar,
            versao_sessao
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

// Cadastra um aluno com a senha já transformada em hash.
const criar = async (nome, usuario, email, senhaHash) => {
    const [resultado] = await pool.execute(
        `INSERT INTO usuario (nome, usuario, email, senha, tipo)
         VALUES (?, ?, ?, ?, 'ALUNO')`,
        [nome, usuario, email, senhaHash]
    );

    return resultado.insertId;
};

module.exports = {
    buscarPorUsuario,
    buscarPorId,
    atualizarPerfil,
    criar
};