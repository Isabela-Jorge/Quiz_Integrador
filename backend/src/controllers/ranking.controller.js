const RankingModel = require("../models/ranking.model");

const listarRanking = async (req, res) => {
    try {
        const ranking = await RankingModel.listarRanking();

        return res.status(200).json(ranking);
    } catch (erro) {
        console.error("Erro ao listar ranking:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível consultar o ranking."
            }
        });
    }
};

module.exports = {
    listarRanking
};