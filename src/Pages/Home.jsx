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
    <div className="min-h-screen min-w-0 bg-slate-100">
      {/* CABEÇALHO */}
      <header className="h-8 w-full bg-blue-600 shadow-md sm:h-12 lg:h-24" />

      <main className="mx-auto w-full max-w-7xl min-w-0 px-3 py-5 sm:px-6 sm:py-8 lg:px-8 lg:py-10">
        {/* BOAS-VINDAS */}
        <section className="mb-5 flex flex-col items-center gap-4 rounded-2xl bg-white p-5 text-center shadow-sm sm:mb-8 sm:flex-row sm:gap-5 sm:p-7 sm:text-left">
          <div className="flex h-16 w-16 shrink-0 items-center justify-center overflow-hidden rounded-full bg-blue-100 sm:h-20 sm:w-20">
            {avatarUrl ? (
              <img
                src={avatarUrl}
                alt="Avatar do usuário"
                className="h-full w-full object-cover"
              />
            ) : (
              <UserRound size={38} className="text-blue-600" />
            )}
          </div>

          <div className="min-w-0">
            <p className="mb-1 text-sm text-slate-500">
              Bem-vindo(a) de volta!
            </p>

            <h2 className="break-words text-xl font-bold text-slate-800 sm:text-2xl">
              Olá, {usuario.nome}! 👋
            </h2>

            <p className="mt-1 text-slate-500">
              Pronto para aprender algo novo hoje?
            </p>
          </div>
        </section>

        {/* INDICADORES */}
        <section className="mb-5 grid grid-cols-1 gap-4 sm:mb-8 sm:gap-6 md:grid-cols-2">
          {/* PROGRESSO */}
          <div className="min-w-0 rounded-2xl bg-white p-5 shadow-sm sm:p-7">
            <div className="mb-5 flex items-center justify-between gap-3">
              <div className="min-w-0">
                <p className="text-sm text-slate-500">
                  Seu progresso geral
                </p>

                <h3 className="mt-2 break-words text-3xl font-bold text-slate-800">
                  {progressoGeral}%
                </h3>
              </div>

              <div className="shrink-0 rounded-xl bg-blue-100 p-3 sm:p-4">
                <Target size={30} className="text-blue-600" />
              </div>
            </div>

            <div className="h-3 w-full overflow-hidden rounded-full bg-slate-100">
              <div
                className="h-full rounded-full bg-blue-600 transition-all"
                style={{ width: `${progressoGeral}%` }}
              />
            </div>

            <p className="mt-3 text-sm text-slate-400">
              Média de acertos nas disciplinas
            </p>
          </div>

          {/* MEDALHAS */}
          <div className="min-w-0 rounded-2xl bg-white p-5 shadow-sm sm:p-7">
            <div className="flex items-center justify-between gap-3">
              <div className="min-w-0">
                <p className="text-sm text-slate-500">
                  Suas conquistas
                </p>

                <h3 className="mt-2 break-words text-2xl font-bold text-slate-800 sm:text-3xl">
                  {medalhas === null ? "Em breve" : `${medalhas} medalhas`}
                </h3>
              </div>

              <div className="shrink-0 rounded-xl bg-yellow-100 p-3 sm:p-4">
                <Medal size={30} className="text-yellow-600" />
              </div>
            </div>

            <p className="mt-4 text-sm text-slate-400">
              Continue participando dos quizzes!
            </p>
          </div>
        </section>

        {/* DESEMPENHO */}
        <section className="mb-5 min-w-0 rounded-2xl bg-white p-5 shadow-sm sm:mb-8 sm:p-7">
          <div className="mb-6 flex items-center gap-3 sm:mb-7">
            <TrendingUp
              size={25}
              className="shrink-0 text-blue-600"
            />

            <h3 className="text-lg font-bold text-slate-800 sm:text-xl">
              Meu desempenho
            </h3>
          </div>

          {erro ? (
            <p className="break-words text-red-500">{erro}</p>
          ) : desempenho.length === 0 ? (
            <p className="text-slate-500">
              Você ainda não realizou quizzes.
            </p>
          ) : (
            <>
              <div className="space-y-6">
                {desempenho.map((materia) => (
                  <div key={materia.disciplinaId} className="min-w-0">
                    <div className="mb-2 flex items-start justify-between gap-3">
                      <p className="min-w-0 break-words font-medium text-slate-700">
                        {materia.nome}
                      </p>

                      <span className="shrink-0 font-bold text-blue-600">
                        {materia.percentual}%
                      </span>
                    </div>

                    <div className="h-3 w-full overflow-hidden rounded-full bg-slate-100">
                      <div
                        className="h-full rounded-full bg-blue-600 transition-all"
                        style={{ width: `${materia.percentual}%` }}
                      />
                    </div>
                  </div>
                ))}
              </div>

              <div className="mt-6 grid grid-cols-1 gap-4 sm:mt-8 md:grid-cols-2">
                {melhorMateria && (
                  <div className="flex min-w-0 items-start gap-3 rounded-xl bg-green-50 p-4 sm:p-5">
                    <TrendingUp
                      className="shrink-0 text-green-600"
                      size={24}
                    />

                    <div className="min-w-0">
                      <p className="text-sm font-semibold text-green-700">
                        Melhor desempenho
                      </p>

                      <p className="mt-1 break-words font-bold text-slate-800">
                        {melhorMateria.nome}
                      </p>

                      <p className="mt-1 text-sm text-green-700">
                        {melhorMateria.percentual}% de acertos
                      </p>
                    </div>
                  </div>
                )}

                {piorMateria && (
                  <div className="flex min-w-0 items-start gap-3 rounded-xl bg-orange-50 p-4 sm:p-5">
                    <BookOpen
                      className="shrink-0 text-orange-600"
                      size={24}
                    />

                    <div className="min-w-0">
                      <p className="text-sm font-semibold text-orange-700">
                        Precisa de mais atenção
                      </p>

                      <p className="mt-1 break-words font-bold text-slate-800">
                        {piorMateria.nome}
                      </p>

                      <p className="mt-1 text-sm text-orange-700">
                        {piorMateria.percentual}% de acertos
                      </p>
                    </div>
                  </div>
                )}
              </div>
            </>
          )}
        </section>

        {/* CHAMADA PARA QUIZ */}
        <section className="flex flex-col items-stretch justify-between gap-6 rounded-2xl bg-blue-600 p-5 shadow-md sm:p-8 md:flex-row md:items-center lg:p-10">
          <div className="min-w-0 text-white">
            <div className="mb-3 flex items-center gap-2">
              <Trophy size={23} className="shrink-0" />

              <span className="font-semibold text-blue-100">
                Continue evoluindo!
              </span>
            </div>

            <h3 className="mb-3 text-2xl font-bold md:text-3xl">
              Vamos realizar um quiz?
            </h3>

            <p className="max-w-xl text-blue-100">
              Escolha uma disciplina e teste seus conhecimentos.
            </p>
          </div>

          <button
            onClick={() => navigate("/disciplinas")}
            className="flex min-h-[48px] w-full shrink-0 items-center justify-center gap-3 rounded-xl bg-white px-5 py-4 font-bold text-blue-700 transition hover:bg-blue-50 md:w-auto md:px-7"
          >
            Realizar Quiz
            <ArrowRight size={20} className="shrink-0" />
          </button>
        </section>
      </main>
    </div>
  );
}