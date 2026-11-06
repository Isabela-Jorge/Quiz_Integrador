const express = require("express");
const { atualizarPerfil } = require("../controllers/usuario.controller");
const { autenticar } = require("../middlewares/auth.middleware");

const router = express.Router();

// Atualiza o perfil do usuário identificado pelo token.
router.put("/", autenticar, atualizarPerfil);

module.exports = router;