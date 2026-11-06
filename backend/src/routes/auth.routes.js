const express = require("express");

const router = express.Router();

const {
    cadastrar,
    login,
    me
} = require("../controllers/auth.controller");

const {
    autenticar
} = require("../middlewares/auth.middleware");

// Rota pública para cadastro de alunos.
router.post("/cadastro", cadastrar);

// Rota responsável pela autenticação dos usuários
// Rota pública
router.post("/login", login);

// Rota protegida
router.get("/me", autenticar, me);

module.exports = router;