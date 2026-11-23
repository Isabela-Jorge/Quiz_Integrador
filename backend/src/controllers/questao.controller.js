const QuestaoModel = require("../models/questao.model");
const QuizModel = require("../models/quiz.model");

const listarQuestoesPorQuiz = async (req, res) => {
    try {
        const quizId = Number(req.params.id);

        if (!Number.isSafeInteger(quizId) || quizId <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "QUIZ_ID_INVALIDO",
                    mensagem: "ID do quiz inválido."
                }
            });
        }

        const quiz = await QuizModel.buscarQuizPorId(quizId);

        if (!quiz) {
            return res.status(404).json({
                erro: {
                    codigo: "QUIZ_NAO_ENCONTRADO",
                    mensagem: "Quiz não encontrado."
                }
            });
        }

        const questoes = await QuestaoModel.listarQuestoesPorQuiz(quizId);

        return res.status(200).json(questoes);

    } catch (erro) {
        console.error("Erro ao listar questões:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar questões."
            }
        });
    }
};

const listarQuestoesComAlternativas = async (req, res) => {
    try {
        const quizId = Number(req.params.id);

        // Valida o identificador recebido pela URL
        if (!Number.isSafeInteger(quizId) || quizId <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "QUIZ_ID_INVALIDO",
                    mensagem: "ID do quiz inválido."
                }
            });
        }

        // Verifica se o quiz existe
        const quiz = await QuizModel.buscarQuizPorId(quizId);

        if (!quiz) {
            return res.status(404).json({
                erro: {
                    codigo: "QUIZ_NAO_ENCONTRADO",
                    mensagem: "Quiz não encontrado."
                }
            });
        }

        // Busca as questões com suas alternativas
        const questoes =
            await QuestaoModel.listarQuestoesComAlternativas(quizId);

        return res.status(200).json(questoes);

    } catch (erro) {
        console.error(
            "Erro ao buscar questões completas:",
            erro.message
        );

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar questões completas."
            }
        });
    }
};

module.exports = {
    listarQuestoesPorQuiz,
    listarQuestoesComAlternativas
};