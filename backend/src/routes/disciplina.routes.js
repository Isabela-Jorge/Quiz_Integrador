const express = require("express");

const router = express.Router();

const {
    listarDisciplinas
} = require("../controllers/disciplina.controller");

router.get("/", listarDisciplinas);

module.exports = router;