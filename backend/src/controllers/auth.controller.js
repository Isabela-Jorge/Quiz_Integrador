const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const UsuarioModel = require("../models/usuario.model");

const login = async (req, res) => {
    try {
        const { usuario, senha } = req.body;

        // Valida os dados recebidos
        if (
            typeof usuario !== "string" ||
            typeof senha !== "string" ||
            !usuario.trim() ||
            !senha
        ) {
            return res.status(400).json({
                mensagem: "Usuário e senha são obrigatórios."
            });
        }

        // Busca o usuário no banco
        const usuarioEncontrado =
            await UsuarioModel.buscarPorUsuario(usuario.trim());

        // Evita revelar se o usuário existe
        if (!usuarioEncontrado) {
            return res.status(401).json({
                mensagem: "Usuário ou senha inválidos."
            });
        }

        // Compara a senha com o hash armazenado
        const senhaValida = await bcrypt.compare(
            senha,
            usuarioEncontrado.senha
        );

        if (!senhaValida) {
            return res.status(401).json({
                mensagem: "Usuário ou senha inválidos."
            });
        }

        // Verifica se a configuração JWT existe
        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET não configurado.");
        }

        // Gera o token de autenticação
        const token = jwt.sign(
            {
                id: usuarioEncontrado.id
            },
            process.env.JWT_SECRET,
            {
                expiresIn: process.env.JWT_EXPIRES_IN || "1h",
                algorithm: "HS256"
            }
        );

        // Retorna os dados do usuário sem a senha
        return res.status(200).json({
            mensagem: "Login realizado com sucesso!",
            token,
            usuario: {
                id: usuarioEncontrado.id,
                nome: usuarioEncontrado.nome,
                usuario: usuarioEncontrado.usuario,
                email: usuarioEncontrado.email,
                tipo: usuarioEncontrado.tipo
            }
        });

    } catch (erro) {
        console.error("Erro no login:", erro.message);

        return res.status(500).json({
            mensagem: "Erro interno ao realizar login."
        });
    }
};

// Retorna os dados do usuário autenticado
const me = (req, res) => {
    return res.status(200).json({
        usuario: req.usuario
    });
};

module.exports = {
    login,
    me
};