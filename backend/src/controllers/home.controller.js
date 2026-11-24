const HomeModel = require("../models/home.model");

const consultarHome = async (req, res) => {
    try {
        const desempenho = await HomeModel.buscarDesempenho(
            req.usuario.id
        );

        const somaPercentuais = desempenho.reduce(
            (soma, disciplina) => soma + disciplina.percentual,
            0
        );

        const progressoGeral = desempenho.length > 0
            ? Number(
                (somaPercentuais / desempenho.length).toFixed(2)
            )
            : 0;

        return res.status(200).json({
            usuario: {
                nome: req.usuario.nome,
                avatar: req.usuario.avatar
            },
            progressoGeral,
            medalhas: null,
            desempenho
        });
    } catch (erro) {
        console.error("Erro ao consultar Home:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao consultar os dados da Home."
            }
        });
    }
};

module.exports = {
    consultarHome
};