const DisciplinaModel = require("../models/disciplina.model");

const listarDisciplinas = async (req, res) => {
    try {
        const disciplinas = await DisciplinaModel.listarDisciplinas();

        return res.status(200).json(disciplinas);

    } catch (erro) {
        console.error("Erro ao listar disciplinas:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno ao buscar disciplinas."
        });
    }
};

module.exports = {
    listarDisciplinas
};