const express = require("express");

const router = express.Router();

const {
    listarQuizzes,
    buscarQuizPorId
} = require("../controllers/quiz.controller");

router.get("/", listarQuizzes);
router.get("/:id", buscarQuizPorId);

module.exports = router;