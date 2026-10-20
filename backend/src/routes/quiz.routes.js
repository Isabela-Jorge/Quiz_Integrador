const express = require("express");
const {
    listarQuestoesPorQuiz,
    listarQuestoesComAlternativas
} = require("../controllers/questao.controller");

const router = express.Router();

const {
    listarQuizzes,
    buscarQuizPorId
} = require("../controllers/quiz.controller");
const { route } = require("./health.routes");

router.get("/", listarQuizzes);
router.get("/:id", buscarQuizPorId);
router.get("/:id/questoes", listarQuestoesPorQuiz);
router.get("/:id/questoes-completas", listarQuestoesComAlternativas);


module.exports = router;