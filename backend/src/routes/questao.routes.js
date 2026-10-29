const express = require("express");

const router = express.Router();

const {
    listarAlternativasPorQuestao
} = require("../controllers/alternativa.controller");

router.get("/:id/alternativas", listarAlternativasPorQuestao);

module.exports = router;