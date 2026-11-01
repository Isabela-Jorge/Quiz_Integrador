import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { BookOpen, ArrowRight } from "lucide-react";
// Importe sua instância do axios configurada:
// import api from "../services/api";

export default function Disciplinas() {
  const navigate = useNavigate();
  const [disciplinas, setDisciplinas] = useState([]);
  const [carregando, setCarregando] = useState(true);
  const [erro, setErro] = useState("");

  useEffect(() => {
    async function buscarDisciplinas() {
      try {
        setCarregando(true);
        
        // PONTO DE INTEGRAÇÃO COM A API (Node.js / MySQL):
        // const resposta = await api.get("/api/disciplinas");
        // setDisciplinas(resposta.data);

        // Mock provisório para testes visuais (simulando 20 matérias e 60 questões):
        setTimeout(() => {
          const mockTemp = Array.from({ length: 20 }, (_, index) => ({
            disciplinaId: index + 1,
            nome: `Matéria ${index + 1}`,
            totalQuestoes: 60,
          }));
          setDisciplinas(mockTemp);
          setCarregando(false);
        }, 500);

      } catch (err) {
        console.error("Erro ao carregar disciplinas:", err);
        setErro("Não foi possível carregar as disciplinas.");
        setCarregando(false);
      }
    }

    buscarDisciplinas();
  }, []);

  if (carregando) {
    return (
      <div className="min-h-screen bg-slate-100 flex items-center justify-center">
        <p className="text-slate-600 font-medium">Carregando disciplinas...</p>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-slate-100 p-8">
      <main className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h2 className="text-3xl font-bold text-slate-800">Escolha uma Disciplina</h2>
          <p className="text-slate-500 mt-1">Selecione abaixo para iniciar o seu quiz e testar seus conhecimentos.</p>
        </div>

        {erro ? (
          <p className="text-red-500">{erro}</p>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
            {disciplinas.map((materia) => (
              <div 
                key={materia.disciplinaId}
                className="bg-white rounded-2xl p-6 shadow-sm flex flex-col justify-between hover:shadow-md transition border border-slate-200"
              >
                <div>
                  <div className="bg-blue-100 w-12 h-12 rounded-xl flex items-center justify-center mb-4 text-blue-600">
                    <BookOpen size={24} />
                  </div>

                  <h3 className="text-xl font-bold text-slate-800 mb-2">
                    {materia.nome}
                  </h3>

                  <p className="text-slate-500 text-sm mb-6">
                    {materia.totalQuestoes} questões disponíveis
                  </p>
                </div>

                <button
                  onClick={() => navigate(`/quiz/${materia.disciplinaId}`)}
                  className="w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-4 rounded-xl transition flex items-center justify-center gap-2"
                >
                  Iniciar Quiz
                  <ArrowRight size={18} />
                </button>
              </div>
            ))}
          </div>
        )}
      </main>
    </div>
  );
}