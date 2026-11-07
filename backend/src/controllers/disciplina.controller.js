const DisciplinaModel = require("../models/disciplina.model");

const listarDisciplinas = async (req, res) => {
    try {
        const disciplinas = await DisciplinaModel.listarDisciplinas();

        return res.status(200).json(disciplinas);

    } catch (erro) {
        console.error("Erro ao listar disciplinas:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar disciplinas."
            }
        });
    }
};

const buscarDisciplinaPorId = async (req, res) => {
    try {
        const id = Number(req.params.id);

        if (!Number.isSafeInteger(id) || id <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "ID_DISCIPLINA_INVALIDO",
                    mensagem: "ID da disciplina inválido."
                }
            });
        }

        const disciplina = await DisciplinaModel.buscarDisciplinaPorId(id);

        if (!disciplina) {
            return res.status(404).json({
                erro: {
                    codigo: "DISCIPLINA_NAO_ENCONTRADA",
                    mensagem: "Disciplina não encontrada."
                }
            });
        }

        return res.status(200).json(disciplina);

    } catch (erro) {
        console.error("Erro ao buscar disciplina:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar disciplina."
            }
        });
    }
};

module.exports = {
    listarDisciplinas,
    buscarDisciplinaPorId
};