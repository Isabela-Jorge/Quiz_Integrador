
import { useEffect, useState } from "react";
import {
  Trophy,
  Medal,
  Crown,
  Star,
} from "lucide-react";

import { useNavigate } from "react-router-dom";
import { api } from "../services/api";

const imagensAvatares = Object.fromEntries(
  Object.entries(
    import.meta.glob("../assets/avatares/*.png", {
      eager: true,
      import: "default",
    })
  ).map(([caminho, url]) => [caminho.split("/").pop(), url])
);

export default function Ranking() {
  const [ranking, setRanking] = useState([]);
  const [carregando, setCarregando] = useState(true);
  const [erro, setErro] = useState("");

  const navigate = useNavigate();

  const usuarioLogadoId = JSON.parse(
    localStorage.getItem("usuario") || "null"
  )?.id ?? null;

  useEffect(() => {
    const controller = new AbortController();

    async function buscarRanking() {
      try {
        setCarregando(true);
        setErro("");

        const dados = await api("/ranking", {
          signal: controller.signal,
        });

        if (!controller.signal.aborted) {
          setRanking(dados);
        }
      } catch (error) {
        if (controller.signal.aborted) return;

        if (error.status === 401) {
          navigate("/", { replace: true });
          return;
        }

        setErro(error.message);
      } finally {
        if (!controller.signal.aborted) {
          setCarregando(false);
        }
      }
    }

    buscarRanking();

    return () => controller.abort();
  }, [navigate]);

  const primeiros = ranking.slice(0, 3);

  const jogadoresPodio = [
    primeiros[1],
    primeiros[0],
    primeiros[2],
  ].filter(Boolean);

  const alturas = ["h-36", "h-48", "h-28"];

  return (
    <div className="flex min-h-screen bg-[#F7F7FC]">

      <main className="min-w-0 flex-1 p-6 md:p-10">

        {/* Cabeçalho */}
        <header className="mb-10">
          <h1 className="text-3xl font-bold text-[#29234D]">
            Ranking
          </h1>

          <p className="mt-2 text-gray-500">
            Confira os melhores jogadores do Quiz Master!
          </p>
        </header>

        {carregando ? (
          <div className="py-20 text-center text-gray-500">
            Carregando ranking...
          </div>
        ) : erro ? (
          <div className="rounded-xl bg-red-50 p-6 text-center text-red-600">
            {erro}
            <button
              onClick={() => window.location.reload()}
              className="ml-2 font-semibold underline"
            >
              Tentar novamente
            </button>
          </div>
        ) : ranking.length === 0 ? (
          <div className="rounded-xl bg-white p-10 text-center text-gray-500">
            <Trophy className="mx-auto mb-3" size={40} />
            <p>Ainda não existem jogadores no ranking.</p>
          </div>
        ) : (
          <>
            {/* Pódio */}
            <section className="mb-12">
              <div className="mb-6 flex items-center gap-2">
                <Trophy className="text-yellow-500" size={25} />

                <h2 className="text-xl font-bold text-[#29234D]">
                  Os melhores jogadores
                </h2>
              </div>

              <div className="flex items-end justify-center gap-3 md:gap-8">

                {jogadoresPodio.map((jogador) => {
                  const posicao = jogador.posicao;

                  const altura =
                    posicao === 1 ? "h-48" :
                      posicao === 2 ? "h-36" : "h-28";

                  return (
                    <div
                      key={jogador.alunoId}
                      className="flex w-1/3 max-w-48 flex-col items-center"
                      style={{
                        order:
                          posicao === 1 ? 2 :
                          posicao === 2 ? 1 : 3
                      }}
                    >
                      {posicao === 1 ? (
                        <Crown
                          className="mb-2 text-yellow-500"
                          size={30}
                        />
                      ) : (
                        <Medal
                          className="mb-2 text-gray-400"
                          size={26}
                        />
                      )}

                      {imagensAvatares[jogador.avatar] ? (
                        <img
                          src={imagensAvatares[jogador.avatar]}
                          alt={jogador.nome}
                          className="mb-2 h-16 w-16 rounded-full border-4 border-white object-cover shadow"
                        />
                      ) : (
                        <div className="mb-2 flex h-16 w-16 items-center justify-center rounded-full bg-purple-200 text-xl font-bold text-purple-700">
                          {jogador.nome.charAt(0).toUpperCase()}
                        </div>
                      )}

                      <p className="max-w-full truncate text-sm font-bold text-[#29234D]">
                        {jogador.nome}
                      </p>

                      <p className="mb-3 text-xs text-gray-500">
                        {jogador.pontuacao.toLocaleString("pt-BR")} pts
                      </p>

                      <div
                        className={`flex w-full ${altura} items-center justify-center rounded-t-xl ${
                          posicao === 1
                            ? "bg-yellow-400"
                            : posicao === 2
                            ? "bg-gray-300"
                            : "bg-orange-300"
                        }`}
                      >
                        <span className="text-3xl font-extrabold text-white">
                          {posicao}º
                        </span>
                      </div>
                    </div>
                  );
                })}

              </div>
            </section>

            {/* Classificação geral */}
            <section className="rounded-2xl bg-white p-5 shadow-sm md:p-7">

              <div className="mb-6 flex items-center justify-between">
                <h2 className="text-xl font-bold text-[#29234D]">
                  Classificação geral
                </h2>

                <span className="text-sm text-gray-400">
                  {ranking.length} jogadores
                </span>
              </div>

              <div className="space-y-3">
                {ranking.map((jogador) => {
                  const souEu =
                    usuarioLogadoId !== null &&
                    jogador.alunoId === usuarioLogadoId;

                  return (
                    <div
                      key={jogador.alunoId}
                      className={`flex items-center justify-between rounded-xl p-4 ${
                        souEu
                          ? "border border-purple-300 bg-purple-50"
                          : "bg-gray-50"
                      }`}
                    >
                      <div className="flex min-w-0 items-center gap-3">

                        <span className="w-7 shrink-0 text-center font-bold text-gray-500">
                          {jogador.posicao}º
                        </span>

                        {imagensAvatares[jogador.avatar] ? (
                          <img
                            src={imagensAvatares[jogador.avatar]}
                            alt={jogador.nome}
                            className="h-11 w-11 shrink-0 rounded-full object-cover"
                          />
                        ) : (
                          <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-purple-200 font-bold text-purple-700">
                            {jogador.nome.charAt(0).toUpperCase()}
                          </div>
                        )}

                        <p className="truncate font-semibold text-[#29234D]">
                          {jogador.nome}

                          {souEu && (
                            <span className="ml-2 text-xs text-purple-600">
                              Você
                            </span>
                          )}
                        </p>
                      </div>

                      <div className="ml-2 flex shrink-0 items-center gap-2">
                        <Star
                          size={17}
                          className="text-yellow-500"
                        />

                        <span className="font-bold text-[#29234D]">
                          {jogador.pontuacao.toLocaleString("pt-BR")}
                        </span>

                        <span className="hidden text-xs text-gray-400 sm:inline">
                          pts
                        </span>
                      </div>
                    </div>
                  );
                })}
              </div>
            </section>
          </>
        )}
      </main>
    </div>
  );
}
