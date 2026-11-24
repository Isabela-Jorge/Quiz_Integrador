const QuizModel = require("../models/quiz.model");
const DisciplinaModel = require("../models/disciplina.model");

const listarQuizzes = async (req, res) => {
    try {
        const quizzes = await QuizModel.listarQuizzes();

        return res.status(200).json(quizzes);

    } catch (erro) {
        console.error("Erro ao listar quizzes:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar quizzes."
            }
        });
    }
};

const buscarQuizPorId = async (req, res) => {
    try {
        const id = Number(req.params.id);

        if (!Number.isSafeInteger(id) || id <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "QUIZ_ID_INVALIDO",
                    mensagem: "ID do quiz inválido."
                }
            });
        }

        const quiz = await QuizModel.buscarQuizPorId(id);

        if (!quiz) {
            return res.status(404).json({
                erro: {
                    codigo: "QUIZ_NAO_ENCONTRADO",
                    mensagem: "Quiz não encontrado."
                }
            });
        }

        return res.status(200).json(quiz);

    } catch (erro) {
        console.error("Erro ao buscar quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar quiz."
            }
        });
    }
};

const listarQuizzesPorDisciplina = async (req, res) => {
    try {
        const disciplinaId = Number(req.params.id);

        if (!Number.isSafeInteger(disciplinaId) || disciplinaId <= 0) {
            return res.status(400).json({
                erro: {
                    codigo: "ID_DISCIPLINA_INVALIDO",
                    mensagem: "ID da disciplina inválido."
                }
            });
        }

        const disciplina = await DisciplinaModel.buscarDisciplinaPorId(disciplinaId);

        if (!disciplina) {
            return res.status(404).json({
                erro: {
                    codigo: "DISCIPLINA_NAO_ENCONTRADA",
                    mensagem: "Disciplina não encontrada."
                }
            });
        }

        const quizzes = await QuizModel.listarQuizzesPorDisciplina(disciplinaId);

        return res.status(200).json(quizzes);

    } catch (erro) {
        console.error("Erro ao listar quizzes da disciplina:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao buscar quizzes da disciplina."
            }
        });
    }
};

const iniciarQuiz = async (req, res) => {
    const materiaId = req.body?.materiaId;

    if (!Number.isSafeInteger(materiaId) || materiaId <= 0) {
        return res.status(400).json({
            erro: {
                codigo: "MATERIA_ID_INVALIDO",
                mensagem: "Informe um ID de matéria válido."
            }
        });
    }

    try {
        const resultado = await QuizModel.iniciarQuiz(req.usuario.id, materiaId);

        if (resultado.erro === "QUIZ_NAO_ENCONTRADO") {
            return res.status(404).json({
                erro: {
                    codigo: resultado.erro,
                    mensagem: "Nenhum quiz encontrado para esta matéria."
                }
            });
        }

        if (resultado.erro === "QUIZ_JA_CONCLUIDO") {
            return res.status(409).json({
                erro: {
                    codigo: resultado.erro,
                    mensagem: "Você já concluiu este quiz. Use a opção Refazer quiz."
                }
            });
        }

        if (resultado.erro === "QUIZ_EM_ANDAMENTO") {
            return res.status(409).json({
                erro: {
                    codigo: resultado.erro,
                    mensagem: "Você já possui um quiz em andamento nesta matéria."
                }
            });
        }

        if (resultado.erro) {
            console.error("Configuração do quiz:", resultado.erro, { materiaId });

            return res.status(500).json({
                erro: {
                    codigo: "QUIZ_INDISPONIVEL",
                    mensagem: "Não foi possível iniciar o quiz desta matéria."
                }
            });
        }

        return res.status(201).json(resultado);
    } catch (erro) {
        console.error("Erro ao iniciar quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao iniciar o quiz."
            }
        });
    }
};

const responderQuiz = async (req, res) => {
    const quizId = Number(req.params.quizId);
    const { questaoId, alternativaId } = req.body ?? {};

    // O contrato aceita null quando o tempo da questão esgota.
    const alternativaValida = alternativaId === null
        || (Number.isSafeInteger(alternativaId) && alternativaId > 0);

    if (!Number.isSafeInteger(quizId) || quizId <= 0
        || !Number.isSafeInteger(questaoId) || questaoId <= 0
        || !alternativaValida) {
        return res.status(400).json({
            erro: {
                codigo: "DADOS_INVALIDOS",
                mensagem: "Informe IDs válidos para o quiz e a questão, e uma alternativa válida ou null."
            }
        });
    }

    try {
        // O ID do aluno vem do token validado pelo middleware.
        const resultado = await QuizModel.responderQuiz(
            req.usuario.id,
            quizId,
            questaoId,
            alternativaId
        );

        if (!resultado.erro) {
            return res.status(200).json(resultado);
        }

        const erros = {
            TENTATIVA_NAO_ENCONTRADA: [404, "Tentativa não encontrada."],
            QUESTAO_JA_RESPONDIDA: [409, "Esta questão já foi respondida."],
            TENTATIVA_ENCERRADA: [409, "Esta tentativa já foi encerrada."],
            QUESTAO_FORA_DA_ORDEM: [409, "Responda à questão atual do quiz."],
            TENTATIVA_AMBIGUA: [409, "Há mais de uma tentativa em andamento para este quiz."],
            QUESTAO_SEM_INICIO_REGISTRADO: [409, "O início desta questão não está registrado. A tentativa precisa ser verificada."],
            ALTERNATIVA_INVALIDA: [400, "A alternativa não pertence a esta questão."]
        };

        const erro = erros[resultado.erro];

        if (erro) {
            const [status, mensagem] = erro;
            return res.status(status).json({
                erro: { codigo: resultado.erro, mensagem }
            });
        }

        throw new Error(resultado.erro);
    } catch (erro) {
        console.error("Erro ao responder quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível registrar a resposta."
            }
        });
    }
};

const buscarResultadoQuiz = async (req, res) => {
    const quizId = Number(req.params.quizId);

    if (!Number.isSafeInteger(quizId) || quizId <= 0) {
        return res.status(400).json({
            erro: {
                codigo: "QUIZ_ID_INVALIDO",
                mensagem: "Informe um ID de quiz válido."
            }
        });
    }

    try {
        // O middleware identifica o aluno pelo token.
        const resultado = await QuizModel.buscarResultadoQuiz(
            req.usuario.id,
            quizId
        );

        if (!resultado) {
            return res.status(404).json({
                erro: {
                    codigo: "RESULTADO_NAO_ENCONTRADO",
                    mensagem: "Nenhum resultado finalizado foi encontrado para este quiz."
                }
            });
        }

        return res.status(200).json(resultado);
    } catch (erro) {
        console.error("Erro ao buscar resultado do quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível consultar o resultado do quiz."
            }
        });
    }
};

const refazerQuiz = async (req, res) => {
    const { materiaId, confirmar } = req.body ?? {};

    // A documentação exige confirmação explícita do aluno.
    if (confirmar !== true) {
        return res.status(400).json({
            erro: {
                codigo: "CONFIRMACAO_OBRIGATORIA",
                mensagem: "Confirme que deseja refazer o quiz."
            }
        });
    }

    if (!Number.isSafeInteger(materiaId) || materiaId <= 0) {
        return res.status(400).json({
            erro: {
                codigo: "MATERIA_ID_INVALIDO",
                mensagem: "Informe um ID de matéria válido."
            }
        });
    }

    try {
        const resultado = await QuizModel.refazerQuiz(
            req.usuario.id,
            materiaId
        );

        if (!resultado.erro) {
            return res.status(201).json(resultado);
        }

        const erros = {
            QUIZ_NAO_ENCONTRADO: [
                404, "Nenhum quiz encontrado para esta matéria."
            ],
            TENTATIVA_CONCLUIDA_NAO_ENCONTRADA: [
                409, "Não há uma tentativa concluída para refazer."
            ],
            TENTATIVA_AMBIGUA: [
                409, "As tentativas desta matéria precisam ser verificadas."
            ],
            QUESTOES_INSUFICIENTES: [
                409, "Não há 10 questões disponíveis sem repetir as da tentativa anterior."
            ]
        };

        const erro = erros[resultado.erro];

        if (erro) {
            const [status, mensagem] = erro;

            return res.status(status).json({
                erro: {
                    codigo: resultado.erro,
                    mensagem
                }
            });
        }

        throw new Error(resultado.erro);
    } catch (erro) {
        console.error("Erro ao refazer quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível refazer o quiz."
            }
        });
    }
};

const buscarEstadoQuizPorMateria = async (req, res) => {
    const materiaId = Number(req.params.materiaId);

    if (!Number.isSafeInteger(materiaId) || materiaId <= 0) {
        return res.status(400).json({
            erro: {
                codigo: "MATERIA_ID_INVALIDO",
                mensagem: "Informe um ID de matéria válido."
            }
        });
    }

    try {
        const resultado = await QuizModel.buscarEstadoQuizPorMateria(
            req.usuario.id,
            materiaId
        );

        // Evita reutilizar uma resposta antiga com prazo desatualizado.
        res.set("Cache-Control", "no-store");

        if (!resultado) {
            return res.status(404).json({
                erro: {
                    codigo: "TENTATIVA_NAO_ENCONTRADA",
                    mensagem: "Nenhuma tentativa encontrada para esta matéria."
                }
            });
        }

        if (!resultado.erro) {
            return res.status(200).json(resultado);
        }

        const erros = {
            TENTATIVA_AMBIGUA:
                "Há mais de uma tentativa em andamento para esta matéria.",
            TENTATIVA_INCOMPLETA:
                "A tentativa não possui as 10 questões esperadas.",
            TENTATIVA_INCONSISTENTE:
                "A tentativa está em andamento, mas não possui questão pendente.",
            QUESTAO_SEM_INICIO_REGISTRADO:
                "O início desta questão não está registrado. A tentativa precisa ser verificada."
        };

        const mensagem = erros[resultado.erro];

        if (mensagem) {
            return res.status(409).json({
                erro: {
                    codigo: resultado.erro,
                    mensagem
                }
            });
        }

        throw new Error(resultado.erro);
    } catch (erro) {
        console.error("Erro ao consultar estado do quiz:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível consultar a tentativa do quiz."
            }
        });
    }
};

module.exports = {
    listarQuizzes,
    buscarQuizPorId,
    listarQuizzesPorDisciplina,
    iniciarQuiz,
    responderQuiz,
    buscarResultadoQuiz,
    refazerQuiz,
    buscarEstadoQuizPorMateria
};