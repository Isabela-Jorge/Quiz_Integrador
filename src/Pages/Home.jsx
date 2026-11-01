
import { useNavigate } from "react-router-dom";

import miniEinstein from "../assets/Einteins/miniEinstein-estudando.png";

export default function Home() {
  const navigate = useNavigate();

  const disciplinas = [
    {
      id: 1,
      nome: "Banco de Dados",
      descricao: "Questões sobre modelagem, SQL e banco de dados.",
    },
    {
      id: 2,
      nome: "Desenvolvimento Web",
      descricao: "Questões sobre HTML, CSS e JavaScript.",
    },
    {
      id: 3,
      nome: "Programação Orientada a Objetos",
      descricao: "Questões sobre classes, objetos, herança e encapsulamento.",
    },
  ];

  function iniciarQuiz(disciplina) {
    navigate(`/quiz/${disciplina.id}`);
  }

  return (
    <div className="min-h-screen bg-slate-100">

      <main className="min-h-screen">

        {/* CABEÇALHO AZUL */}
        <header className="h-17 w-full bg-blue-600 shadow-md" />

        {/* APRESENTAÇÃO */}
        <section className="flex items-center justify-center gap-8 px-8 py-12">

          <img
            src={miniEinstein}
            alt="Mini Einstein estudando"
            className="w-36 h-44 object-contain"
          />

          <div>
            <h2 className="text-4xl font-bold text-slate-800 mb-4">
              Escolha um Quiz
            </h2>

            <p className="text-lg text-slate-500">
              Muito bem, jovem gênio! Qual matéria vamos jogar hoje?
            </p>
          </div>

        </section>

        {/* DISCIPLINAS */}
        <section className="px-8 pb-12">

          <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-8">

            {disciplinas.map((disciplina) => (
              <div
                key={disciplina.id}
                className="bg-white rounded-2xl p-9 min-h-[300px] shadow-md hover:shadow-xl hover:-translate-y-1 transition-all duration-200 flex flex-col"
              >

                <h3 className="text-2xl font-bold text-slate-800 mb-5">
                  {disciplina.nome}
                </h3>

                <p className="text-lg text-slate-500 leading-relaxed mb-8 flex-1">
                  {disciplina.descricao}
                </p>

                <button
                  onClick={() => iniciarQuiz(disciplina)}
                  className="w-full bg-blue-600 hover:bg-blue-700 text-white font-semibold text-lg py-4 rounded-xl transition-colors"
                >
                  Iniciar Quiz
                </button>

              </div>
            ))}

          </div>

        </section>

      </main>
    </div>
  );
}
