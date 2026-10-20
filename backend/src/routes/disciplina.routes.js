const express = require("express");

const router = express.Router();

const {
    listarDisciplinas,
    buscarDisciplinaPorId
} = require("../controllers/disciplina.controller");

router.get("/", listarDisciplinas);

router.get("/:id", buscarDisciplinaPorId);

module.exports = router;