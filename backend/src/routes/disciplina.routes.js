const express = require("express");
const {
    listarQuizzesPorDisciplina
} = require("../controllers/quiz.controller");

const router = express.Router();

const {
    listarDisciplinas,
    buscarDisciplinaPorId
} = require("../controllers/disciplina.controller");

router.get("/", listarDisciplinas);

router.get("/:id", buscarDisciplinaPorId);

router.get("/:id/quizzes", listarQuizzesPorDisciplina);

module.exports = router;