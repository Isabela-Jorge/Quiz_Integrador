import { useEffect, useRef, useState } from "react";
import { api } from "../services/api";
import { useNavigate } from "react-router-dom";
import { BookOpen, ArrowRight } from "lucide-react";
// Importe sua instância do axios configurada:
// import api from "../services/api";

export default function Disciplinas() {
  const navigate = useNavigate();
  const [disciplinas, setDisciplinas] = useState([]);
  const [carregando, setCarregando] = useState(true);
  const [erro, setErro] = useState("");
  const [iniciando, setIniciando] = useState(false);
  const travaInicio = useRef(false);

  useEffect(() => {
    const controller = new AbortController();

    async function buscarDisciplinas() {
      try {
        setCarregando(true);
        setErro("");

        const token = localStorage.getItem("token");

        if (!token) {
          navigate("/", { replace: true });
          return;
        }

        const resposta = await fetch(
          "http://localhost:3000/api/disciplinas",
          {
            headers: {
              Authorization: `Bearer ${token}`,
            },
            signal: controller.signal,
          }
        );

        const resultado = await resposta.json();

        if (controller.signal.aborted) return;

        if (resposta.status === 401) {
          localStorage.removeItem("token");
          localStorage.removeItem("usuario");
          navigate("/", { replace: true });
          return;
        }

        if (!resposta.ok) {
          throw new Error(
            resultado.erro?.mensagem ||
            "Não foi possível carregar as disciplinas."
          );
        }

        setDisciplinas(resultado);
      } catch (err) {
        if (!controller.signal.aborted) {
          setErro(
            err.message || "Não foi possível carregar as disciplinas."
          );
        }
      } finally {
        if (!controller.signal.aborted) {
          setCarregando(false);
        }
      }
    }

    buscarDisciplinas();

    return () => controller.abort();
  }, [navigate]);

  async function iniciarQuiz(materiaId) {
    if (travaInicio.current) return;

    travaInicio.current = true;
    setIniciando(true);
    setErro("");

    try {
      const usuario = JSON.parse(
        localStorage.getItem("usuario") || "null"
      );

      if (!usuario?.id) {
        navigate("/", { replace: true });
        return;
      }

      async function consultarEstado() {
        const inicioConsulta = Date.now();

        const dados = await api(
          `/quiz/materia/${materiaId}/estado`
        );

        return {
          ...dados,
          // Desconta também o tempo gasto na consulta.
          prazo: dados.finalizado
            ? null
            : inicioConsulta + dados.tempoRestanteMs,
        };
      }

      let estado;

      try {
        estado = await consultarEstado();
      } catch (falha) {
        if (
          falha.status !== 404 ||
          falha.codigo !== "TENTATIVA_NAO_ENCONTRADA"
        ) {
          throw falha;
        }

        try {
          await api("/quiz/iniciar", {
            method: "POST",
            body: { materiaId },
          });
        } catch (falhaInicio) {
          // Outra aba pode ter iniciado ou concluído nesse intervalo.
          if (
            falhaInicio.codigo !== "QUIZ_EM_ANDAMENTO" &&
            falhaInicio.codigo !== "QUIZ_JA_CONCLUIDO"
          ) {
            throw falhaInicio;
          }
        }

        // Consulta o prazo real registrado no servidor.
        estado = await consultarEstado();
      }

      const sessao = {
        usuarioId: usuario.id,
        tentativaId: estado.tentativaId,
        materiaId: estado.materiaId,
        quizId: estado.quizId,
        questaoAtual: estado.questaoAtual,
        prazo: estado.prazo,
        finalizado: estado.finalizado,
      };

      sessionStorage.setItem(
        `quiz:${usuario.id}:${estado.quizId}`,
        JSON.stringify(sessao)
      );

      navigate(`/quiz/${estado.quizId}`, {
        state: { sessao },
      });
    } catch (falha) {
      if (falha.status === 401) {
        navigate("/", { replace: true });
        return;
      }

      setErro(falha.message || "Não foi possível abrir o quiz.");
    } finally {
      travaInicio.current = false;
      setIniciando(false);
    }
  }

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

        {erro && (
          <p role="alert" className="mb-5 text-red-500">
            {erro}
          </p>
        )}

        {(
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
                  onClick={() => iniciarQuiz(materia.disciplinaId)}
                  disabled={iniciando}
                  className="w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-4 rounded-xl transition flex items-center justify-center gap-2"
                >
                  {iniciando ? "Preparando..." : "Iniciar Quiz"}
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