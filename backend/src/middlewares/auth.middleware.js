const jwt = require("jsonwebtoken");
const UsuarioModel = require("../models/usuario.model");

const autenticar = async (req, res, next) => {
    try {
        const authorization = req.headers.authorization;

        // Verifica se o cabeçalho Authorization existe
        if (
            typeof authorization !== "string" ||
            !authorization.startsWith("Bearer ")
        ) {
            return res.status(401).json({
                mensagem: "Token não fornecido."
            });
        }

        // Extrai o token do cabeçalho
        const token = authorization.slice(7).trim();

        if (!token) {
            return res.status(401).json({
                mensagem: "Token não fornecido."
            });
        }

        // Verifica se a chave JWT está configurada
        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET não configurado.");
        }

        // Valida a assinatura e o prazo de expiração
        const decoded = jwt.verify(
            token,
            process.env.JWT_SECRET,
            { algorithms: ["HS256"] }
        );

        // Valida o identificador presente no token
        if (
            !Number.isSafeInteger(decoded.id) ||
            decoded.id <= 0
        ) {
            return res.status(401).json({
                mensagem: "Token inválido."
            });
        }

        // Confirma que o usuário ainda existe no banco
        const usuario = await UsuarioModel.buscarPorId(decoded.id);

        if (!usuario) {
            return res.status(401).json({
                mensagem: "Usuário não encontrado."
            });
        }

        // Disponibiliza o usuário para a próxima função
        req.usuario = usuario;

        next();

    } catch (erro) {
        if (
            erro.name === "JsonWebTokenError" ||
            erro.name === "TokenExpiredError" ||
            erro.name === "NotBeforeError"
        ) {
            return res.status(401).json({
                mensagem: "Token inválido ou expirado."
            });
        }

        console.error("Erro na autenticação:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno na autenticação."
        });
    }
};

module.exports = {
    autenticar
};