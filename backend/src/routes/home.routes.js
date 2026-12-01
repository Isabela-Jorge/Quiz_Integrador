const express = require("express");

const router = express.Router();

const {
    consultarHome
} = require("../controllers/home.controller");

const {
    autenticar
} = require("../middlewares/auth.middleware");

// Retorna os dados da Home do aluno autenticado.
router.get("/", autenticar, consultarHome);

module.exports = router;