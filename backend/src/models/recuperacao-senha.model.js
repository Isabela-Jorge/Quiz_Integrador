const pool = require("../config/database");

// Localiza a conta pelo e-mail, sem consultar o hash da senha.
const buscarUsuarioPorEmail = async (email) => {
    const [rows] = await pool.execute(
        `SELECT id, email
         FROM usuario
         WHERE email = ?
         LIMIT 1`,
        [email]
    );

    return rows[0] || null;
};

// Registra uma solicitação e invalida os links anteriores.
// Recebe somente o hash do token, nunca o token original.
const criarSolicitacao = async (usuarioId, tokenHash) => {
    const conexao = await pool.getConnection();

    try {
        await conexao.beginTransaction();

        // Serializa as solicitações de recuperação desta conta.
        const [usuarios] = await conexao.execute(
            `SELECT id
             FROM usuario
             WHERE id = ?
             FOR UPDATE`,
            [usuarioId]
        );

        if (usuarios.length === 0) {
            throw new Error("Usuário não encontrado.");
        }

        // Invalida solicitações anteriores ainda não utilizadas.
        await conexao.execute(
            `UPDATE recuperacao_senha
             SET utilizado_em = CURRENT_TIMESTAMP(3)
             WHERE usuario_id = ?
               AND utilizado_em IS NULL`,
            [usuarioId]
        );

        // O link terá validade de 15 minutos.
        const [resultado] = await conexao.execute(
            `INSERT INTO recuperacao_senha (
                usuario_id,
                token_hash,
                expira_em
             )
             VALUES (
                ?,
                ?,
                DATE_ADD(CURRENT_TIMESTAMP(3), INTERVAL 15 MINUTE)
             )`,
            [usuarioId, tokenHash]
        );

        await conexao.commit();

        return resultado.insertId;
    } catch (erro) {
        await conexao.rollback();
        throw erro;
    } finally {
        conexao.release();
    }
};

// Troca a senha e consome o token na mesma transação.
const redefinirSenha = async (tokenHash, senhaHash) => {
    const conexao = await pool.getConnection();

    try {
        await conexao.beginTransaction();

        const [solicitacoes] = await conexao.execute(
            `SELECT usuario_id
             FROM recuperacao_senha
             WHERE token_hash = ?
             LIMIT 1`,
            [tokenHash]
        );

        if (solicitacoes.length === 0) {
            await conexao.rollback();
            return false;
        }

        const usuarioId = solicitacoes[0].usuario_id;

        // Mesma ordem de bloqueio usada na criação da solicitação.
        const [usuarios] = await conexao.execute(
            `SELECT id
             FROM usuario
             WHERE id = ?
             FOR UPDATE`,
            [usuarioId]
        );

        if (usuarios.length === 0) {
            await conexao.rollback();
            return false;
        }

        // Consome apenas token não utilizado e ainda válido.
        const [resultado] = await conexao.execute(
            `UPDATE recuperacao_senha
             SET utilizado_em = CURRENT_TIMESTAMP(3)
             WHERE token_hash = ?
               AND usuario_id = ?
               AND utilizado_em IS NULL
               AND expira_em > CURRENT_TIMESTAMP(3)`,
            [tokenHash, usuarioId]
        );

        if (resultado.affectedRows !== 1) {
            await conexao.rollback();
            return false;
        }

        await conexao.execute(
            `UPDATE usuario
             SET senha = ?,
                 versao_sessao = versao_sessao + 1
             WHERE id = ?`,
            [senhaHash, usuarioId]
        );

        // Invalida quaisquer outros links dessa conta.
        await conexao.execute(
            `UPDATE recuperacao_senha
             SET utilizado_em = CURRENT_TIMESTAMP(3)
             WHERE usuario_id = ?
               AND utilizado_em IS NULL`,
            [usuarioId]
        );

        await conexao.commit();
        return true;
    } catch (erro) {
        await conexao.rollback();
        throw erro;
    } finally {
        conexao.release();
    }
};

module.exports = {
    buscarUsuarioPorEmail,
    criarSolicitacao,
    redefinirSenha
};