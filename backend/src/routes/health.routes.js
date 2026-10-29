const express = require("express");

const router = express.Router();

const {
    verificarStatus
} = require("../controllers/health.controller");

router.get("/", verificarStatus);

module.exports = router;