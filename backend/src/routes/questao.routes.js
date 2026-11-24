const express = require("express");

const router = express.Router();

const {
    listarAlternativasPorQuestao
} = require("../controllers/alternativa.controller");

const {
    autenticar
} = require("../middlewares/auth.middleware");

router.use(autenticar);

router.get("/:id/alternativas", listarAlternativasPorQuestao);

module.exports = router;