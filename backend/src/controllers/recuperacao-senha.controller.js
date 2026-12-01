const crypto = require("node:crypto");
const bcrypt = require("bcryptjs");

const transporter = require("../config/email");
const RecuperacaoModel = require("../models/recuperacao-senha.model");

const solicitarRecuperacao = async (req, res) => {
    const { email } = req.body ?? {};

    const emailFormatado =
        typeof email === "string" ? email.trim() : "";

    if (
        !emailFormatado ||
        emailFormatado.length > 100 ||
        !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailFormatado)
    ) {
        return res.status(400).json({
            erro: {
                codigo: "EMAIL_INVALIDO",
                mensagem: "Informe um e-mail válido."
            }
        });
    }

    try {
        const usuario =
            await RecuperacaoModel.buscarUsuarioPorEmail(emailFormatado);

        if (usuario) {
            // O endereço vem da configuração, nunca da requisição.
            const link = new URL(
                "/redefinir-senha",
                process.env.FRONTEND_URL
            );

            if (!["http:", "https:"].includes(link.protocol)) {
                throw new Error("Configuração do frontend inválida.");
            }

            // Token aleatório; somente seu hash será armazenado.
            const token = crypto.randomBytes(32).toString("hex");

            const tokenHash = crypto
                .createHash("sha256")
                .update(token)
                .digest("hex");

            await RecuperacaoModel.criarSolicitacao(
                usuario.id,
                tokenHash
            );

            // O frontend lerá o token do fragmento da URL.
            link.hash = `token=${token}`;

            await transporter.sendMail({
                from: process.env.MAIL_FROM,
                to: usuario.email,
                subject: "QuizMaster — Recuperação de senha",
                text: [
                    "Recebemos uma solicitação para redefinir sua senha.",
                    "",
                    "Acesse o link abaixo. Ele é válido por 15 minutos:",
                    link.toString(),
                    "",
                    "Somente o link mais recente poderá ser utilizado.",
                    "Se você não solicitou, ignore esta mensagem."
                ].join("\n")
            });
        }
    } catch (erro) {
        // Não registra e-mail, token, link ou credenciais.
        console.error(
            "Falha na solicitação de recuperação:",
            erro.code || "ERRO_INTERNO"
        );
    }

    // Mesma resposta para conta existente ou inexistente.
    // Uma falha interna também não expõe a existência da conta.
    return res.status(200).json({
        mensagem:
            "Se houver uma conta com esse e-mail, você receberá um link de recuperação."
    });
};

const redefinirSenha = async (req, res) => {
    const { token, senha } = req.body ?? {};

    if (
        typeof token !== "string" ||
        !/^[a-f0-9]{64}$/.test(token)
    ) {
        return res.status(400).json({
            erro: {
                codigo: "LINK_INVALIDO",
                mensagem:
                    "Link inválido ou expirado. Solicite uma nova recuperação."
            }
        });
    }

    // Preserva a regra atual do cadastro e do login.
    if (
        typeof senha !== "string" ||
        !/^[A-Za-z0-9]{6,8}$/.test(senha)
    ) {
        return res.status(400).json({
            erro: {
                codigo: "SENHA_INVALIDA",
                mensagem:
                    "A senha deve ter de 6 a 8 caracteres, contendo somente letras e números."
            }
        });
    }

    try {
        const tokenHash = crypto
            .createHash("sha256")
            .update(token)
            .digest("hex");

        const senhaHash = await bcrypt.hash(senha, 10);

        const alterou =
            await RecuperacaoModel.redefinirSenha(
                tokenHash,
                senhaHash
            );

        if (!alterou) {
            return res.status(400).json({
                erro: {
                    codigo: "LINK_INVALIDO",
                    mensagem:
                        "Link inválido ou expirado. Solicite uma nova recuperação."
                }
            });
        }

        return res.status(200).json({
            mensagem:
                "Senha redefinida com sucesso! Entre com sua nova senha."
        });
    } catch (erro) {
        // Não registra senha, token ou link.
        console.error(
            "Falha ao redefinir senha:",
            erro.code || "ERRO_INTERNO"
        );

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem:
                    "Não foi possível redefinir a senha. Tente novamente mais tarde."
            }
        });
    }
};

module.exports = {
    solicitarRecuperacao,
    redefinirSenha
};