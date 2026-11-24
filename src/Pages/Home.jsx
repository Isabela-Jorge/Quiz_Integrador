import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import {
  Target,
  Medal,
  TrendingUp,
  BookOpen,
  ArrowRight,
  UserRound,
  Trophy,
} from "lucide-react";
import { API_URL } from "../services/api";

const imagensAvatares = Object.fromEntries(
  Object.entries(
    import.meta.glob("../assets/avatares/*.png", {
      eager: true,
      import: "default",
    })
  ).map(([caminho, url]) => [caminho.split("/").pop(), url])
);

const dadosIniciais = {
  usuario: { nome: "Estudante", avatar: null },
  progressoGeral: 0,
  medalhas: null,
  desempenho: [],
};

export default function Home() {
  const navigate = useNavigate();
  const [dados, setDados] = useState(dadosIniciais);
  const [carregando, setCarregando] = useState(true);
  const [erro, setErro] = useState("");

  // Integração API (Node.js)
  useEffect(() => {
    const controller = new AbortController();

    const buscarDados = async () => {
      try {
        setCarregando(true);
        setErro("");

        const token = localStorage.getItem("token");

        if (!token) {
          navigate("/", { replace: true });
          return;
        }

        const resposta = await fetch(`${API_URL}/home`, {
          headers: {
            Authorization: `Bearer ${token}`,
          },
          signal: controller.signal,
        });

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
            resultado.erro?.mensagem || "Não foi possível carregar os dados."
          );
        }

        setDados(resultado);
      } catch (err) {
        if (!controller.signal.aborted) {
          setErro(err.message || "Não foi possível carregar os dados.");
        }
      } finally {
        if (!controller.signal.aborted) {
          setCarregando(false);
        }
      }
    };

    buscarDados();

    return () => controller.abort();
  }, [navigate]);

  const { usuario, progressoGeral, medalhas, desempenho } = dados;

  const avatarUrl = imagensAvatares[usuario.avatar];

  const melhorMateria = desempenho.length > 0
    ? [...desempenho].sort((a, b) => b.percentual - a.percentual)[0]
    : null;

  const piorMateria = desempenho.length > 0
    ? [...desempenho].sort((a, b) => a.percentual - b.percentual)[0]
    : null;

  if (carregando) {
    return (
      <div className="min-h-screen bg-slate-100 flex items-center justify-center">
        <p className="text-slate-600 font-medium">Carregando painel...</p>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-slate-100">
      {/* CABEÇALHO */}
      <header className="h-24 w-full bg-blue-600 shadow-md" />

      <main className="max-w-7xl mx-auto px-8 py-10">
        {/* BOAS-VINDAS */}
        <section className="bg-white rounded-2xl p-7 shadow-sm flex items-center gap-5 mb-8">
          <div className="w-20 h-20 rounded-full bg-blue-100 flex items-center justify-center overflow-hidden shrink-0">
            {avatarUrl ? (
              <img
                src={avatarUrl}
                alt="Avatar do usuário"
                className="w-full h-full object-cover"
              />
            ) : (
              <UserRound size={38} className="text-blue-600" />
            )}
          </div>
          <div>
            <p className="text-slate-500 text-sm mb-1">Bem-vindo(a) de volta!</p>
            <h2 className="text-2xl font-bold text-slate-800">Olá, {usuario.nome}! 👋</h2>
            <p className="text-slate-500 mt-1">Pronto para aprender algo novo hoje?</p>
          </div>
        </section>

        {/* INDICADORES */}
        <section className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
          {/* PROGRESSO */}
          <div className="bg-white rounded-2xl p-7 shadow-sm">
            <div className="flex items-center justify-between mb-5">
              <div>
                <p className="text-slate-500 text-sm">Seu progresso geral</p>
                <h3 className="text-3xl font-bold text-slate-800 mt-2">{progressoGeral}%</h3>
              </div>
              <div className="bg-blue-100 p-4 rounded-xl">
                <Target size={30} className="text-blue-600" />
              </div>
            </div>
            <div className="w-full bg-slate-100 h-3 rounded-full overflow-hidden">
              <div className="bg-blue-600 h-full rounded-full transition-all" style={{ width: `${progressoGeral}%` }} />
            </div>
            <p className="text-slate-400 text-sm mt-3">Média de acertos nas disciplinas</p>
          </div>

          {/* MEDALHAS */}
          <div className="bg-white rounded-2xl p-7 shadow-sm">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-slate-500 text-sm">Suas conquistas</p>
                <h3 className="text-3xl font-bold text-slate-800 mt-2">{medalhas === null ? "Em breve" : `${medalhas} medalhas`}</h3>
              </div>
              <div className="bg-yellow-100 p-4 rounded-xl">
                <Medal size={30} className="text-yellow-600" />
              </div>
            </div>
            <p className="text-slate-400 text-sm mt-4">Continue participando dos quizzes!</p>
          </div>
        </section>

        {/* DESEMPENHO */}
        <section className="bg-white rounded-2xl p-7 shadow-sm mb-8">
          <div className="flex items-center gap-3 mb-7">
            <TrendingUp size={25} className="text-blue-600" />
            <h3 className="text-xl font-bold text-slate-800">Meu desempenho</h3>
          </div>

          {erro ? (
            <p className="text-red-500">{erro}</p>
          ) : desempenho.length === 0 ? (
            <p className="text-slate-500">Você ainda não realizou quizzes.</p>
          ) : (
            <>
              <div className="space-y-6">
                {desempenho.map((materia) => (
                  <div key={materia.disciplinaId}>
                    <div className="flex justify-between items-center gap-3 mb-2">
                      <p className="text-slate-700 font-medium">{materia.nome}</p>
                      <span className="font-bold text-blue-600">{materia.percentual}%</span>
                    </div>
                    <div className="w-full h-3 bg-slate-100 rounded-full overflow-hidden">
                      <div className="h-full bg-blue-600 rounded-full transition-all" style={{ width: `${materia.percentual}%` }} />
                    </div>
                  </div>
                ))}
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-8">
                {melhorMateria && (
                  <div className="bg-green-50 rounded-xl p-5 flex gap-3 items-start">
                    <TrendingUp className="text-green-600 shrink-0" size={24} />
                    <div>
                      <p className="text-sm text-green-700 font-semibold">Melhor desempenho</p>
                      <p className="text-slate-800 font-bold mt-1">{melhorMateria.nome}</p>
                      <p className="text-green-700 text-sm mt-1">{melhorMateria.percentual}% de acertos</p>
                    </div>
                  </div>
                )}

                {piorMateria && (
                  <div className="bg-orange-50 rounded-xl p-5 flex gap-3 items-start">
                    <BookOpen className="text-orange-600 shrink-0" size={24} />
                    <div>
                      <p className="text-sm text-orange-700 font-semibold">Precisa de mais atenção</p>
                      <p className="text-slate-800 font-bold mt-1">{piorMateria.nome}</p>
                      <p className="text-orange-700 text-sm mt-1">{piorMateria.percentual}% de acertos</p>
                    </div>
                  </div>
                )}
              </div>
            </>
          )}
        </section>

        {/* CHAMADA PARA QUIZ */}
        <section className="bg-blue-600 rounded-2xl p-8 md:p-10 shadow-md flex flex-col md:flex-row items-center justify-between gap-6">
          <div className="text-white">
            <div className="flex items-center gap-2 mb-3">
              <Trophy size={23} />
              <span className="font-semibold text-blue-100">Continue evoluindo!</span>
            </div>
            <h3 className="text-2xl md:text-3xl font-bold mb-3">Vamos realizar um quiz?</h3>
            <p className="text-blue-100 max-w-xl">Escolha uma disciplina e teste seus conhecimentos.</p>
          </div>
          <button
            onClick={() => navigate("/disciplinas")}
            className="bg-white text-blue-700 font-bold px-7 py-4 rounded-xl hover:bg-blue-50 transition flex items-center gap-3 shrink-0"
          >
            Realizar Quiz
            <ArrowRight size={20} />
          </button>
        </section>
      </main>
    </div>
  );
}