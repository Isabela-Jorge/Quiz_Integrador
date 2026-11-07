const express = require("express");
const {
    listarQuizzesPorDisciplina
} = require("../controllers/quiz.controller");
const {
    autenticar
} = require("../middlewares/auth.middleware");

const router = express.Router();

const {
    listarDisciplinas,
    buscarDisciplinaPorId
} = require("../controllers/disciplina.controller");

// Exige autenticação em todas as rotas de disciplinas.
router.use(autenticar);

router.get("/", listarDisciplinas);
router.get("/:id", buscarDisciplinaPorId);
router.get("/:id/quizzes", listarQuizzesPorDisciplina);

module.exports = router;