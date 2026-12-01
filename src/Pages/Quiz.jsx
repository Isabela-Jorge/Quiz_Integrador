import { useCallback, useEffect, useRef, useState } from "react";
import { useLocation, useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, CheckCircle2, RotateCcw, Trophy } from "lucide-react";
import { api } from "../services/api";

export default function Quiz() {
  const navigate = useNavigate();
  const location = useLocation();
  const { quizId } = useParams();

  const usuarioId = JSON.parse(
    localStorage.getItem("usuario") || "null"
  )?.id;

  const chaveSessao = `quiz:${usuarioId}:${quizId}`;

  const [sessao, setSessao] = useState(() => {
    function sessaoValida(valor) {
      return (
        valor &&
        valor.usuarioId === usuarioId &&
        valor.quizId === Number(quizId)
      );
    }

    try {
      const salva = JSON.parse(
        sessionStorage.getItem(chaveSessao) || "null"
      );

      if (sessaoValida(salva)) {
        return salva;
      }
    } catch {
      sessionStorage.removeItem(chaveSessao);
    }

    const recebida = location.state?.sessao;

    return sessaoValida(recebida) ? recebida : null;
  });

  const [resultado, setResultado] = useState(null);
  const [enviando, setEnviando] = useState(false);
  const [erro, setErro] = useState("");
  const [aviso, setAviso] = useState("");
  const [segundos, setSegundos] = useState(0);
  const [tentativaConsulta, setTentativaConsulta] = useState(0);

  const travaEnvio = useRef(false);

  const questao = sessao?.questaoAtual;

  function tratarErro(falha) {
    if (falha.status === 401) {
      navigate("/", { replace: true });
      return;
    }

    setErro(falha.message);
  }

  function guardarSessao(novaSessao) {
    sessionStorage.setItem(chaveSessao, JSON.stringify(novaSessao));
    setSessao(novaSessao);
  }

  // Preserva a questão e o prazo ao atualizar a página.
  useEffect(() => {
    if (sessao) {
      sessionStorage.setItem(chaveSessao, JSON.stringify(sessao));
    }
  }, [chaveSessao, sessao]);

  // O resultado e a pontuação vêm do servidor.
  useEffect(() => {
    if (!sessao?.finalizado) return;

    const controller = new AbortController();

    async function buscarResultado() {
      try {
        setErro("");

        const dados = await api(`/quiz/${quizId}/resultado`, {
          signal: controller.signal,
        });

        if (!controller.signal.aborted) {
          setResultado(dados);
        }
      } catch (falha) {
        if (controller.signal.aborted) return;

        if (falha.status === 401) {
          navigate("/", { replace: true });
          return;
        }

        setErro(falha.message);
      }
    }

    buscarResultado();

    return () => controller.abort();
  }, [sessao?.finalizado, quizId, navigate, tentativaConsulta]);

  const responder = useCallback(
    async (alternativaId) => {
      if (
        !questao ||
        sessao.finalizado ||
        travaEnvio.current
      ) {
        return;
      }

      travaEnvio.current = true;
      setEnviando(true);
      setErro("");
      setAviso("");

      const prazoEsgotado = Date.now() >= sessao.prazo;

      try {
        const resposta = await api(`/quiz/${quizId}/responder`, {
          method: "POST",
          body: {
            questaoId: questao.id,
            alternativaId: prazoEsgotado ? null : alternativaId,
          },
        });

        // O próximo prazo já começou no servidor.
        const proxima = resposta.proximaQuestao;

        const novaSessao = {
          ...sessao,
          finalizado: resposta.quizFinalizado,
          questaoAtual: proxima,
          prazo: proxima
            ? Date.now() + proxima.tempoLimiteSegundos * 1000
            : null,
        };

        sessionStorage.setItem(
          chaveSessao,
          JSON.stringify(novaSessao)
        );
        setSessao(novaSessao);

        const correta = questao.alternativas.find(
          (alternativa) =>
            alternativa.id === resposta.alternativaCorretaId
        );

        setAviso(
          resposta.correta
            ? `Resposta correta! +${resposta.pontosGanhos} pontos.`
            : `Questão anterior: zero pontos. Alternativa correta: ${correta?.texto || resposta.alternativaCorretaId
            }`
        );
      } catch (falha) {
        if (falha.status === 401) {
          navigate("/", { replace: true });
          return;
        }

        setErro(falha.message);
      } finally {
        travaEnvio.current = false;
        setEnviando(false);
      }
    },
    [questao, sessao, quizId, chaveSessao, navigate]
  );

  // Usa um prazo fixo: atualizar a tela não reinicia os 15 segundos.
  useEffect(() => {
    if (!questao || sessao.finalizado) return;

    function atualizarRelogio() {
      const restante = Math.max(
        0,
        Math.ceil((sessao.prazo - Date.now()) / 1000)
      );

      setSegundos(restante);

      if (restante === 0 && !enviando && !erro) {
        void responder(null);
      }
    }

    atualizarRelogio();

    const intervalo = setInterval(atualizarRelogio, 200);
    return () => clearInterval(intervalo);
  }, [questao, sessao, enviando, erro, responder]);

  async function recuperarTentativa() {
    if (travaEnvio.current || !sessao) return;

    travaEnvio.current = true;
    setEnviando(true);
    setAviso("");

    try {
      const dados = await api(
        `/quiz/materia/${sessao.materiaId}/estado`
      );

      if (dados.quizId !== Number(quizId)) {
        throw new Error(
          "O quiz desta matéria mudou. Volte às disciplinas."
        );
      }

      const mesmaQuestao =
        !dados.finalizado &&
        dados.questaoAtual.id === sessao.questaoAtual?.id;

      const novaSessao = {
        usuarioId,
        tentativaId: dados.tentativaId,
        materiaId: dados.materiaId,
        quizId: dados.quizId,
        questaoAtual: dados.questaoAtual,
        finalizado: dados.finalizado,
        prazo: dados.finalizado
          ? null
          : Date.now() + dados.tempoRestanteMs,
      };

      guardarSessao(novaSessao);
      setResultado(null);
      setErro("");

      if (dados.finalizado) {
        // Também permite consultar novamente um resultado já finalizado.
        setTentativaConsulta((valor) => valor + 1);
      } else {
        setSegundos(
          Math.ceil(dados.tempoRestanteMs / 1000)
        );

        setAviso(
          mesmaQuestao
            ? "Questão atual confirmada no servidor. O prazo original continua valendo."
            : "Tentativa sincronizada. Exibindo a questão atual do servidor."
        );
      }
    } catch (falha) {
      if (falha.status === 401) {
        navigate("/", { replace: true });
        return;
      }

      setErro(
        falha.message ||
        "Não foi possível recuperar a tentativa. Tente novamente."
      );
    } finally {
      travaEnvio.current = false;
      setEnviando(false);
    }
  }

  async function refazerQuiz() {
    if (travaEnvio.current || !resultado) return;

    const confirmou = window.confirm(
      "Refazer substituirá sua pontuação atual pela nova, mesmo que seja menor. Deseja continuar?"
    );

    if (!confirmou) return;

    travaEnvio.current = true;
    setEnviando(true);
    setErro("");

    try {
      const dados = await api("/quiz/refazer", {
        method: "POST",
        body: {
          materiaId: resultado.materiaId,
          confirmar: true,
        },
      });

      guardarSessao({
        usuarioId,
        materiaId: resultado.materiaId,
        quizId: dados.quizId,
        questaoAtual: dados.questaoAtual,
        prazo:
          Date.now() +
          dados.questaoAtual.tempoLimiteSegundos * 1000,
        finalizado: false,
      });

      setResultado(null);
      setAviso("");
    } catch (falha) {
      tratarErro(falha);
    } finally {
      travaEnvio.current = false;
      setEnviando(false);
    }
  }

  if (!sessao) {
    return (
      <main className="min-h-screen bg-[#edf5ff] p-8">
        <p className="text-[#084b91]">
          Selecione uma disciplina para iniciar o quiz.
        </p>
        <button
          onClick={() => navigate("/disciplinas")}
          className="mt-5 rounded-full bg-blue-600 px-6 py-3 text-white"
        >
          Voltar às disciplinas
        </button>
      </main>
    );
  }

  if (sessao.finalizado) {
    const acertos =
      resultado?.questoes.filter((item) => item.correta).length || 0;
    const total = resultado?.questoes.length || 0;

    return (
      <main className="min-h-screen bg-[#edf5ff] px-4 py-10 sm:px-8">
        <div className="mx-auto max-w-2xl rounded-[28px] bg-white p-8 text-center shadow-lg sm:p-12">
          <Trophy size={52} className="mx-auto mb-6 text-[#0755BD]" />

          <h1 className="text-3xl font-extrabold text-[#064c9e]">
            Quiz finalizado!
          </h1>

          {erro ? (
            <div role="alert" className="my-6 text-red-600">
              <p>{erro}</p>
              <button
                onClick={() => setTentativaConsulta((valor) => valor + 1)}
                className="mt-3 underline"
              >
                Consultar resultado novamente
              </button>
            </div>
          ) : !resultado ? (
            <p className="my-8">Consultando resultado...</p>
          ) : (
            <>
              <div className="my-8 rounded-2xl bg-[#edf5ff] p-8">
                <p className="font-semibold text-[#0755BD]">
                  Sua pontuação
                </p>
                <p className="my-3 text-5xl font-extrabold text-[#064c9e]">
                  {resultado.pontuacaoTotal} pontos
                </p>
                <p className="text-[#6482a4]">
                  {acertos} de {total} acertos
                  {" — "}
                  {total ? Math.round((acertos / total) * 100) : 0}%
                </p>
              </div>

              <div className="mb-8 flex justify-center gap-12">
                <p className="text-green-600">{acertos} acertos</p>
                <p className="text-red-500">{total - acertos} erros</p>
              </div>

              <button
                onClick={refazerQuiz}
                disabled={enviando}
                className="mx-auto mb-4 flex items-center gap-2 rounded-full border-2 border-[#0755BD] px-6 py-3 font-bold text-[#0755BD] disabled:opacity-50"
              >
                <RotateCcw size={18} />
                {enviando ? "Preparando..." : "Refazer quiz"}
              </button>
            </>
          )}

          <button
            onClick={() => navigate("/disciplinas")}
            disabled={enviando}
            className="rounded-full bg-[#0755BD] px-6 py-3 font-bold text-white disabled:opacity-50"
          >
            Voltar às disciplinas
          </button>
        </div>
      </main>
    );
  }

  return (
    <main className="min-h-screen bg-[#edf5ff] px-4 py-8 sm:px-8">
      <div className="mx-auto max-w-4xl">
        <div className="mb-8 flex items-center justify-between">
          <button
            disabled={enviando}
            onClick={() => {
              if (
                window.confirm(
                  "A tentativa continuará em andamento e o prazo não será pausado. Deseja sair da tela?"
                )
              ) {
                navigate("/disciplinas");
              }
            }}
            className="flex items-center gap-2 text-[#6482a4]"
          >
            <ArrowLeft size={20} />
            Sair do quiz
          </button>

          <span className="font-bold text-[#0755BD]">
            Quiz {quizId}
          </span>
        </div>

        {aviso && (
          <p role="status" className="mb-5 rounded-xl bg-white p-4 text-[#084b91]">
            {aviso}
          </p>
        )}

        <div className="mb-7 rounded-2xl bg-white p-5 shadow-sm">
          <div className="mb-3 flex justify-between font-bold text-[#084b91]">
            <span>
              Questão {questao.numero} de {questao.totalQuestoes}
            </span>
            <span>{segundos}s</span>
          </div>
          <div className="h-3 overflow-hidden rounded-full bg-[#edf5ff]">
            <div
              className="h-full bg-[#0755BD] transition-all"
              style={{
                width: `${(questao.numero / questao.totalQuestoes) * 100
                  }%`,
              }}
            />
          </div>
        </div>

        <section className="rounded-[24px] bg-white p-6 shadow-lg sm:p-10">
          <p className="mb-3 text-sm text-[#6482a4]">
            Dificuldade: {questao.dificuldade}
          </p>

          <h2 className="mb-8 text-xl font-bold text-[#084b91] sm:text-2xl">
            {questao.enunciado}
          </h2>

          <div className="space-y-4">
            {questao.alternativas.map((alternativa, indice) => (
              <button
                key={alternativa.id}
                onClick={() => responder(alternativa.id)}
                disabled={enviando || segundos === 0 || Boolean(erro)}
                className="flex w-full items-center gap-4 rounded-xl border-2 border-[#c8ddf2] p-4 text-left text-[#084b91] transition hover:border-blue-500 hover:bg-blue-50 disabled:opacity-50"
              >
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#edf5ff] font-bold">
                  {String.fromCharCode(65 + indice)}
                </span>
                <span>{alternativa.texto}</span>
              </button>
            ))}
          </div>

          {enviando && (
            <p role="status" className="mt-5 text-[#6482a4]">
              Processando tentativa...
            </p>
          )}

          {erro && (
            <div role="alert" className="mt-5 text-red-600">
              <p>{erro}</p>
              <p className="mt-2 text-sm">
                O prazo continua correndo. Em caso de falha de conexão,
                a resposta pode ter sido recebida pelo servidor.
              </p>
              <button
                type="button"
                onClick={recuperarTentativa}
                disabled={enviando}
                className="mt-3 underline disabled:opacity-50"
              >
                {enviando ? "Consultando..." : "Recuperar tentativa"}
              </button>
            </div>
          )}

          <p className="mt-6 flex items-center gap-2 text-sm text-[#6482a4]">
            <CheckCircle2 size={18} />
            Ao clicar, sua resposta é enviada e não pode ser alterada.
          </p>
        </section>
      </div>
    </main>
  );
}