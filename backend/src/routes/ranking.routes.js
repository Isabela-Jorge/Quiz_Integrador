const express = require("express");
const { listarRanking } = require("../controllers/ranking.controller");
const { autenticar } = require("../middlewares/auth.middleware");

const router = express.Router();

// A documentação exige token para consultar o ranking.
router.get("/", autenticar, listarRanking);

module.exports = router;