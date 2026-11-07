const express = require("express");
const cors = require("cors");

const healthRoutes = require("./routes/health.routes");
const disciplinaRoutes = require("./routes/disciplina.routes");
const quizRoutes = require("./routes/quiz.routes");
const questaoRoutes = require("./routes/questao.routes");
const authRoutes = require("./routes/auth.routes");
const quizTentativaRoutes = require("./routes/quiz-tentativa.routes");
const rankingRoutes = require("./routes/ranking.routes");
const usuarioRoutes = require("./routes/usuario.routes");
const homeRoutes = require("./routes/home.routes");

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Rotas
app.use("/api/health", healthRoutes);
app.use("/api/disciplinas", disciplinaRoutes);
app.use("/api/quizzes", quizRoutes);
app.use("/api/questoes", questaoRoutes);
app.use("/api/auth", authRoutes);
app.use("/api/quiz", quizTentativaRoutes);
app.use("/api/ranking", rankingRoutes);
app.use("/api/usuario", usuarioRoutes);
app.use("/api/home", homeRoutes);

module.exports = app;