
import { useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  Trophy,
  BookOpen,
  RotateCcw,
} from "lucide-react";

export default function Quiz() {
  const navigate = useNavigate();
  const { quizId } = useParams();

  // Questões temporárias para testar a interface.
  const perguntas = [
    {
      id: 1,
      enunciado: "O que significa HTML?",
      alternativas: [
        "Hyper Text Markup Language",
        "High Technology Modern Language",
        "Hyper Transfer Main Language",
        "Home Tool Markup Language",
      ],
      respostaCorreta: 0,
    },
    {
      id: 2,
      enunciado: "Qual linguagem é utilizada para estilizar páginas web?",
      alternativas: ["Python", "Java", "CSS", "C++"],
      respostaCorreta: 2,
    },
    {
      id: 3,
      enunciado: "Qual destas tecnologias é uma biblioteca JavaScript?",
      alternativas: ["React", "HTML", "MySQL", "CSS"],
      respostaCorreta: 0,
    },
    {
      id: 4,
      enunciado: "Qual método é utilizado para gerenciar estados no React?",
      alternativas: ["useState", "useNavigate", "useParams", "useRoute"],
      respostaCorreta: 0,
    },
    {
      id: 5,
      enunciado: "O que é JavaScript?",
      alternativas: [
        "Uma linguagem de programação",
        "Um banco de dados",
        "Um sistema operacional",
        "Um editor de texto",
      ],
      respostaCorreta: 0,
    },
  ];

  const [perguntaAtual, setPerguntaAtual] = useState(0);
  const [respostas, setRespostas] = useState({});
  const [finalizado, setFinalizado] = useState(false);

  const pergunta = perguntas[perguntaAtual];

  const quantidadeRespondida = Object.keys(respostas).length;
  const progresso = ((perguntaAtual + 1) / perguntas.length) * 100;

  const selecionarResposta = (indice) => {
    setRespostas((anterior) => ({
      ...anterior,
      [pergunta.id]: indice,
    }));
  };

  const proximaPergunta = () => {
    if (perguntaAtual < perguntas.length - 1) {
      setPerguntaAtual((anterior) => anterior + 1);
    }
  };

  const perguntaAnterior = () => {
    if (perguntaAtual > 0) {
      setPerguntaAtual((anterior) => anterior - 1);
    }
  };

  const calcularAcertos = () => {
    return perguntas.filter(
      (item) => respostas[item.id] === item.respostaCorreta
    ).length;
  };

  const reiniciarQuiz = () => {
    setPerguntaAtual(0);
    setRespostas({});
    setFinalizado(false);
  };

  // Resultado
  if (finalizado) {
    const acertos = calcularAcertos();
    const erros = perguntas.length - acertos;
    const porcentagem = Math.round((acertos / perguntas.length) * 100);

    return (
      <main className="min-h-screen bg-[#edf5ff] px-4 py-10 sm:px-8">
        <div className="mx-auto max-w-2xl rounded-[28px] bg-white p-8 text-center shadow-[0_15px_50px_rgba(30,100,180,0.12)] sm:p-12">

          <div className="mx-auto mb-6 flex h-24 w-24 items-center justify-center rounded-full bg-[#edf5ff]">
            <Trophy size={44} className="text-[#0755BD]" />
          </div>

          <h1 className="text-3xl font-extrabold text-[#064c9e]">
            Quiz finalizado!
          </h1>

          <p className="mt-3 text-[#6482a4]">
            Confira seu desempenho nesta atividade.
          </p>

          <div className="my-8 rounded-2xl bg-[#edf5ff] p-8">
            <p className="font-semibold text-[#0755BD]">
              Sua pontuação
            </p>

            <p className="my-3 text-5xl font-extrabold text-[#064c9e]">
              {acertos}/{perguntas.length}
            </p>

            <p className="text-[#6482a4]">
              Você acertou {porcentagem}% das questões.
            </p>
          </div>

          <div className="mb-8 flex justify-center gap-12">
            <div>
              <p className="text-2xl font-bold text-green-600">
                {acertos}
              </p>
              <p className="text-sm text-[#6482a4]">Acertos</p>
            </div>

            <div>
              <p className="text-2xl font-bold text-red-500">
                {erros}
              </p>
              <p className="text-sm text-[#6482a4]">Erros</p>
            </div>
          </div>

          <div className="flex flex-col justify-center gap-3 sm:flex-row">
            <button
              onClick={reiniciarQuiz}
              className="flex items-center justify-center gap-2 rounded-full border-2 border-[#0755BD] px-6 py-3 font-bold text-[#0755BD] transition hover:bg-[#edf5ff]"
            >
              <RotateCcw size={18} />
              Refazer quiz
            </button>

            <button
              onClick={() => navigate("/disciplinas")}
              className="rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] px-6 py-3 font-bold text-white shadow-lg shadow-blue-200 transition hover:scale-105"
            >
              Voltar às disciplinas
            </button>
          </div>
        </div>
      </main>
    );
  }

  return (
    <main className="min-h-screen bg-[#edf5ff] px-4 py-8 sm:px-8">
      <div className="mx-auto max-w-4xl">

        {/* Cabeçalho */}
        <div className="mb-8 flex items-center justify-between">
          <button
            onClick={() => navigate("/disciplinas")}
            className="flex items-center gap-2 font-semibold text-[#6482a4] transition hover:text-[#0755BD]"
          >
            <ArrowLeft size={20} />
            Sair do quiz
          </button>

          <span className="rounded-full bg-white px-4 py-2 text-sm font-bold text-[#0755BD] shadow-sm">
            Quiz {quizId}
          </span>
        </div>

        {/* Apresentação */}
        <div className="mb-7">
          <div className="mb-3 flex items-center gap-2 text-[#1679df]">
            <BookOpen size={21} />
            <span className="text-sm font-bold">
              Conhecimentos gerais
            </span>
          </div>

          <h1 className="text-2xl font-extrabold text-[#064c9e] sm:text-3xl">
            Teste seus conhecimentos!
          </h1>

          <p className="mt-2 text-[#6482a4]">
            Leia cada questão com atenção e escolha a alternativa correta.
          </p>
        </div>

        {/* Progresso */}
        <div className="mb-7 rounded-2xl bg-white p-5 shadow-sm">
          <div className="mb-3 flex items-center justify-between">
            <span className="font-bold text-[#084b91]">
              Progresso do quiz
            </span>

            <span className="text-sm font-bold text-[#0755BD]">
              {perguntaAtual + 1} de {perguntas.length}
            </span>
          </div>

          <div className="h-3 overflow-hidden rounded-full bg-[#edf5ff]">
            <div
              className="h-full rounded-full bg-gradient-to-r from-[#2387ed] to-[#0755bd] transition-all duration-300"
              style={{ width: `${progresso}%` }}
            />
          </div>
        </div>

        {/* Card da questão */}
        <section className="rounded-[24px] bg-white p-6 shadow-[0_10px_35px_rgba(30,100,180,0.08)] sm:p-10">

          <div className="mb-7 flex items-center justify-between">
            <span className="rounded-lg bg-[#edf5ff] px-4 py-2 text-sm font-bold text-[#0755BD]">
              Questão {perguntaAtual + 1}
            </span>

            <span className="text-sm text-[#6482a4]">
              {quantidadeRespondida} respondida(s)
            </span>
          </div>

          <h2 className="mb-8 text-xl font-bold leading-relaxed text-[#084b91] sm:text-2xl">
            {pergunta.enunciado}
          </h2>

          {/* Alternativas */}
          <div className="space-y-4">
            {pergunta.alternativas.map((alternativa, indice) => {
              const selecionada = respostas[pergunta.id] === indice;

              return (
                <button
                  key={indice}
                  onClick={() => selecionarResposta(indice)}
                  className={`flex w-full items-center gap-4 rounded-xl border-2 p-4 text-left transition ${
                    selecionada
                      ? "border-[#1679df] bg-[#edf5ff] text-[#064c9e]"
                      : "border-[#c8ddf2] bg-white text-[#084b91] hover:border-[#2387ed] hover:bg-[#f3f8fd]"
                  }`}
                >
                  <span
                    className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-full font-bold ${
                      selecionada
                        ? "bg-[#0755BD] text-white"
                        : "bg-[#edf5ff] text-[#6482a4]"
                    }`}
                  >
                    {String.fromCharCode(65 + indice)}
                  </span>

                  <span className="flex-1 font-medium">
                    {alternativa}
                  </span>

                  {selecionada && (
                    <CheckCircle2
                      size={22}
                      className="shrink-0 text-[#0755BD]"
                    />
                  )}
                </button>
              );
            })}
          </div>

          {/* Navegação */}
          <div className="mt-10 flex flex-col-reverse justify-between gap-4 border-t border-[#e3edf8] pt-6 sm:flex-row">

            <button
              onClick={perguntaAnterior}
              disabled={perguntaAtual === 0}
              className="flex items-center justify-center gap-2 rounded-full border-2 border-[#c8ddf2] px-7 py-3 font-bold text-[#6482a4] transition hover:bg-[#f3f8fd] disabled:cursor-not-allowed disabled:opacity-40"
            >
              <ArrowLeft size={18} />
              Anterior
            </button>

            {perguntaAtual < perguntas.length - 1 ? (
              <button
                onClick={proximaPergunta}
                disabled={respostas[pergunta.id] === undefined}
                className="flex items-center justify-center gap-2 rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] px-7 py-3 font-bold text-white shadow-lg shadow-blue-200 transition hover:scale-105 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Próxima questão
                <ArrowRight size={18} />
              </button>
            ) : (
              <button
                onClick={() => setFinalizado(true)}
                disabled={quantidadeRespondida !== perguntas.length}
                className="flex items-center justify-center gap-2 rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] px-7 py-3 font-bold text-white shadow-lg shadow-blue-200 transition hover:scale-105 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Finalizar quiz
                <CheckCircle2 size={18} />
              </button>
            )}
          </div>
        </section>

        <p className="mt-5 text-center text-sm text-[#6482a4]">
          Suas respostas são salvas durante a realização do quiz.
        </p>
      </div>
    </main>
  );
}
