const AlternativaModel = require("../models/alternativa.model");

const listarAlternativasPorQuestao = async (req, res) => {
    try {
        const questaoId = Number(req.params.id);

        if (!Number.isSafeInteger(questaoId) || questaoId <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "QUESTAO_ID_INVALIDO",
                    mensagem: "ID da questão inválido."
                }
            });
        }

        const alternativas =
            await AlternativaModel.listarAlternativasPorQuestao(questaoId);

        return res.status(200).json(alternativas);

    } catch (erro) {
        console.error("Erro ao listar alternativas:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar alternativas."
            }
        });
    }
};

module.exports = {
    listarAlternativasPorQuestao
};