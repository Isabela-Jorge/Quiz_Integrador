const pool = require("../config/database");

// Consulta o desempenho nas tentativas finalizadas vigentes.
const buscarDesempenho = async (usuarioId) => {
    const [rows] = await pool.execute(
        `WITH tentativas_ordenadas AS (
            SELECT
                id,
                quiz_id,
                status,
                ROW_NUMBER() OVER (
                    PARTITION BY usuario_id, quiz_id
                    ORDER BY data_hora_inicio DESC, id DESC
                ) AS numero
            FROM tentativa
            WHERE usuario_id = ?
        )
        SELECT
            d.id AS disciplinaId,
            d.nome,
            ROUND(
                100.0 * SUM(
                    CASE
                        WHEN a.is_correta = TRUE THEN 1
                        ELSE 0
                    END
                ) / COUNT(*),
                2
            ) AS percentual
        FROM tentativas_ordenadas AS t
        INNER JOIN quiz AS q
            ON q.id = t.quiz_id
        INNER JOIN disciplina AS d
            ON d.id = q.disciplina_id
        INNER JOIN tentativa_questao AS tq
            ON tq.tentativa_id = t.id
           AND tq.quiz_id = t.quiz_id
        LEFT JOIN resposta_aluno AS r
            ON r.tentativa_id = tq.tentativa_id
           AND r.quiz_id = tq.quiz_id
           AND r.questao_id = tq.questao_id
        LEFT JOIN alternativa AS a
            ON a.id = r.alternativa_escolhida_id
           AND a.questao_id = tq.questao_id
        WHERE t.numero = 1
          AND t.status = 'FINALIZADA'
        GROUP BY d.id, d.nome
        ORDER BY d.nome, d.id`,
        [usuarioId]
    );

    return rows.map((row) => ({
        disciplinaId: Number(row.disciplinaId),
        nome: row.nome,
        percentual: Number(row.percentual)
    }));
};

module.exports = {
    buscarDesempenho
};