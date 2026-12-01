const jwt = require("jsonwebtoken");
const UsuarioModel = require("../models/usuario.model");

const autenticar = async (req, res, next) => {
    try {
        const authorization = req.headers.authorization;

        // Confere se o cabeçalho usa o formato Bearer.
        if (
            typeof authorization !== "string" ||
            !authorization.startsWith("Bearer ")
        ) {
            return res.status(401).json({
                erro: {
                    codigo: "TOKEN_NAO_FORNECIDO",
                    mensagem: "Token não fornecido."
                }
            });
        }

        // Remove o prefixo Bearer e os espaços ao redor do token.
        const token = authorization.slice(7).trim();

        if (!token) {
            return res.status(401).json({
                erro: {
                    codigo: "TOKEN_NAO_FORNECIDO",
                    mensagem: "Token não fornecido."
                }
            });
        }

        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET não configurado.");
        }

        // Valida a assinatura, a expiração e o algoritmo do token.
        const decoded = jwt.verify(
            token,
            process.env.JWT_SECRET,
            { algorithms: ["HS256"] }
        );

        // Confere se o token contém um ID de usuário válido.
        if (
            !Number.isSafeInteger(decoded.id) ||
            decoded.id <= 0
        ) {
            return res.status(401).json({
                erro: {
                    codigo: "TOKEN_INVALIDO",
                    mensagem: "Token inválido."
                }
            });
        }

        const usuario = await UsuarioModel.buscarPorId(decoded.id);

        if (!usuario) {
            return res.status(401).json({
                erro: {
                    codigo: "USUARIO_NAO_ENCONTRADO",
                    mensagem: "Usuário não encontrado."
                }
            });
        }

        // Recusa tokens sem versão ou emitidos antes da troca de senha.
        if (
            !Number.isSafeInteger(decoded.versaoSessao) ||
            decoded.versaoSessao < 0 ||
            decoded.versaoSessao !== usuario.versao_sessao
        ) {
            return res.status(401).json({
                erro: {
                    codigo: "SESSAO_INVALIDADA",
                    mensagem: "Sua sessão foi encerrada. Entre novamente."
                }
            });
        }

        // Disponibiliza o usuário autenticado para o controller.
        req.usuario = usuario;

        next();
    } catch (erro) {
        if (
            erro.name === "JsonWebTokenError" ||
            erro.name === "TokenExpiredError" ||
            erro.name === "NotBeforeError"
        ) {
            return res.status(401).json({
                erro: {
                    codigo: "TOKEN_INVALIDO_OU_EXPIRADO",
                    mensagem: "Token inválido ou expirado."
                }
            });
        }

        console.error("Erro na autenticação:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno na autenticação."
            }
        });
    }
};

module.exports = {
    autenticar
};