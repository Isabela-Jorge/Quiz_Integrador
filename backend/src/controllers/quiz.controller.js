const QuizModel = require("../models/quiz.model");
const DisciplinaModel = require("../models/disciplina.model");

const listarQuizzes = async (req, res) => {
    try {
        const quizzes = await QuizModel.listarQuizzes();

        return res.status(200).json(quizzes);

    } catch (erro) {
        console.error("Erro ao listar quizzes:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno ao buscar quizzes."
        });
    }
};

const buscarQuizPorId = async (req, res) => {
    try {
        const id = Number(req.params.id);

        if (!Number.isSafeInteger(id) || id <= 0) {
            return res.status(400).json({
                mensagem: "ID do quiz inválido."
            });
        }

        const quiz = await QuizModel.buscarQuizPorId(id);

        if (!quiz) {
            return res.status(404).json({
                mensagem: "Quiz não encontrado."
            });
        }

        return res.status(200).json(quiz);

    } catch (erro) {
        console.error("Erro ao buscar quiz:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno ao buscar quiz."
        });
    }
};

const listarQuizzesPorDisciplina = async (req, res) => {
    try {
        const disciplinaId = Number(req.params.id);

        if (!Number.isSafeInteger(disciplinaId) || disciplinaId <= 0) {
            return res.status(400).json({
                mensagem: "ID da disciplina inválido."
            });
        }

        const disciplina = await DisciplinaModel.buscarDisciplinaPorId(disciplinaId);

        if (!disciplina) {
            return res.status(404).json({
                mensagem: "Disciplina não encontrada."
            });
        }

        const quizzes = await QuizModel.listarQuizzesPorDisciplina(disciplinaId);

        return res.status(200).json(quizzes);

    } catch (erro) {
        console.error("Erro ao listar quizzes da disciplina:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno ao buscar quizzes da disciplina."
        });
    }
};

module.exports = {
    listarQuizzes,
    buscarQuizPorId,
    listarQuizzesPorDisciplina
};