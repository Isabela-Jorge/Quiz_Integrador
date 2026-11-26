const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const UsuarioModel = require("../models/usuario.model");

// Cadastra um novo aluno.
const cadastrar = async (req, res) => {
    try {
        const { nome, usuario, email, senha } = req.body ?? {};

        const nomeFormatado =
            typeof nome === "string" ? nome.trim() : "";

        const usuarioFormatado =
            typeof usuario === "string" ? usuario.trim() : "";

        const emailFormatado =
            typeof email === "string" ? email.trim() : "";

        // Mantém o mesmo limite usado na edição do perfil.
        if (
            !nomeFormatado ||
            Array.from(nomeFormatado).length > 50
        ) {
            return res.status(400).json({
                erro: {
                    codigo: "NOME_INVALIDO",
                    mensagem: "Informe um nome com 1 a 50 caracteres."
                }
            });
        }

        if (!/^[A-Za-z0-9_]{3,20}$/.test(usuarioFormatado)) {
            return res.status(400).json({
                erro: {
                    codigo: "USUARIO_INVALIDO",
                    mensagem:
                        "O usuário deve ter de 3 a 20 caracteres, usando letras, números ou _."
                }
            });
        }

        if (
            emailFormatado.length > 100 ||
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailFormatado)
        ) {
            return res.status(400).json({
                erro: {
                    codigo: "EMAIL_INVALIDO",
                    mensagem: "Informe um e-mail válido com até 100 caracteres."
                }
            });
        }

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

        const senhaHash = await bcrypt.hash(senha, 10);

        const id = await UsuarioModel.criar(
            nomeFormatado,
            usuarioFormatado,
            emailFormatado,
            senhaHash
        );

        return res.status(201).json({
            usuario: {
                id,
                nome: nomeFormatado,
                usuario: usuarioFormatado,
                email: emailFormatado,
                tipo: "ALUNO",
                avatar: null
            }
        });
    } catch (erro) {
        // As restrições UNIQUE do banco impedem duplicidades.
        if (erro.code === "ER_DUP_ENTRY") {
            return res.status(409).json({
                erro: {
                    codigo: "USUARIO_OU_EMAIL_JA_CADASTRADO",
                    mensagem: "Usuário ou e-mail já cadastrado."
                }
            });
        }

        console.error("Erro ao cadastrar aluno:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao realizar cadastro."
            }
        });
    }
};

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
                erro: {
                    codigo: "DADOS_OBRIGATORIOS",
                    mensagem: "Usuário e senha são obrigatórios."
                }
            });
        }

        // Busca o usuário no banco
        const usuarioEncontrado =
            await UsuarioModel.buscarPorUsuario(usuario.trim());

        // Evita revelar se o usuário existe
        if (!usuarioEncontrado) {
            return res.status(401).json({
                erro: {
                    codigo: "CREDENCIAIS_INVALIDAS",
                    mensagem: "Usuário ou senha inválidos."
                }
            });
        }

        // Compara a senha com o hash armazenado
        const senhaValida = await bcrypt.compare(
            senha,
            usuarioEncontrado.senha
        );

        if (!senhaValida) {
            return res.status(401).json({
                erro: {
                    codigo: "CREDENCIAIS_INVALIDAS",
                    mensagem: "Usuário ou senha inválidos."
                }
            });
        }

        // Verifica se a configuração JWT existe
        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET não configurado.");
        }

        // Gera o token de autenticação
        const token = jwt.sign(
            {
                id: usuarioEncontrado.id,
                versaoSessao: usuarioEncontrado.versao_sessao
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
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Erro interno ao realizar login."
            }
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
    cadastrar,
    login,
    me
};