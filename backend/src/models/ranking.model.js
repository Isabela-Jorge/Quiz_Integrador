const pool = require("../config/database");

const listarRanking = async () => {
    const [linhas] = await pool.query(`
        WITH ultimas_tentativas AS (
            SELECT
                usuario_id,
                quiz_id,
                pontuacao_total,
                status,
                ROW_NUMBER() OVER (
                    PARTITION BY usuario_id, quiz_id
                    ORDER BY data_hora_inicio DESC, id DESC
                ) AS numero
            FROM tentativa
        ),
        pontuacoes AS (
            SELECT
                usuario_id,
                SUM(pontuacao_total) AS pontuacao
            FROM ultimas_tentativas
            WHERE numero = 1
              AND status = 'FINALIZADA'
            GROUP BY usuario_id
        )
        SELECT
            RANK() OVER (
                ORDER BY COALESCE(p.pontuacao, 0) DESC
            ) AS posicao,
            u.id AS alunoId,
            u.nome,
            u.avatar,
            COALESCE(p.pontuacao, 0) AS pontuacao
        FROM usuario AS u
        LEFT JOIN pontuacoes AS p
            ON p.usuario_id = u.id
        WHERE u.tipo = 'ALUNO'
        ORDER BY posicao, u.nome, u.id
    `);

    // Converte os valores numéricos para o formato JSON da documentação.
    return linhas.map(linha => ({
        posicao: Number(linha.posicao),
        alunoId: linha.alunoId,
        nome: linha.nome,
        avatar: linha.avatar ?? null,
        pontuacao: Number(linha.pontuacao)
    }));
};

module.exports = {
    listarRanking
};