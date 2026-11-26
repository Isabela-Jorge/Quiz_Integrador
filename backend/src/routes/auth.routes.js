const express = require("express");
const { rateLimit } = require("express-rate-limit");

const router = express.Router();

const {
    cadastrar,
    login,
    me
} = require("../controllers/auth.controller");

const {
    autenticar
} = require("../middlewares/auth.middleware");

const {
    solicitarRecuperacao,
    redefinirSenha
} = require("../controllers/recuperacao-senha.controller");

// Rota pública para cadastro de alunos.
router.post("/cadastro", cadastrar);

// Rota responsável pela autenticação dos usuários
// Rota pública
router.post("/login", login);

// Rota protegida
router.get("/me", autenticar, me);

// Limite compartilhado para os pedidos de recuperação.
const limiteRecuperacao = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 10,
    standardHeaders: "draft-8",
    legacyHeaders: false,

    keyGenerator: () => "recuperacao-senha",

    handler: (req, res) => {
        return res.status(429).json({
            erro: {
                codigo: "LIMITE_RECUPERACAO",
                mensagem:
                    "Muitas solicitações. Aguarde alguns minutos e tente novamente."
            }
        });
    }
});

// Pública: o usuário precisa recuperar o acesso sem estar logado.
router.post(
    "/recuperar-senha",
    limiteRecuperacao,
    solicitarRecuperacao
);

// Limite exclusivo para tentativas de redefinição.
// Compartilhado entre todos os visitantes.
const limiteRedefinicao = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 30,
    standardHeaders: "draft-8",
    legacyHeaders: false,

    keyGenerator: () => "redefinicao-senha",

    handler: (req, res) => {
        return res.status(429).json({
            erro: {
                codigo: "LIMITE_REDEFINICAO",
                mensagem:
                    "Muitas tentativas. Aguarde alguns minutos e tente novamente."
            }
        });
    }
});

router.post(
    "/redefinir-senha",
    limiteRedefinicao,
    redefinirSenha
);

module.exports = router;