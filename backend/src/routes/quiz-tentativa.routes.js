const express = require("express");
const {
    iniciarQuiz,
    responderQuiz,
    buscarResultadoQuiz,
    refazerQuiz,
    buscarEstadoQuizPorMateria
} = require("../controllers/quiz.controller");

const { autenticar } = require("../middlewares/auth.middleware");

const router = express.Router();

router.get(
    "/materia/:materiaId/estado",
    autenticar,
    buscarEstadoQuizPorMateria
);

router.post("/iniciar", autenticar, iniciarQuiz);
router.post("/:quizId/responder", autenticar, responderQuiz);
router.get("/:quizId/resultado", autenticar, buscarResultadoQuiz);
router.post("/refazer", autenticar, refazerQuiz);

module.exports = router;