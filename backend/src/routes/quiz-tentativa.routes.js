const express = require("express");
const { 
    iniciarQuiz, 
    responderQuiz, 
    buscarResultadoQuiz,
    refazerQuiz
} = require("../controllers/quiz.controller");

const { autenticar } = require("../middlewares/auth.middleware");

const router = express.Router();

router.post("/iniciar", autenticar, iniciarQuiz);
router.post("/:quizId/responder", autenticar, responderQuiz);
router.get("/:quizId/resultado", autenticar, buscarResultadoQuiz);
router.post("/refazer", autenticar, refazerQuiz);

module.exports = router;