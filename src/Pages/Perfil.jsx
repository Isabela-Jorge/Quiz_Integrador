import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { api } from "../services/api";

// Carrega automaticamente as imagens da pasta avatares
const imagensAvatares = Object.entries(
  import.meta.glob("../assets/avatares/*.png", {
    eager: true,
    import: "default",
  })
)
  .map(([caminho, url]) => ({
    nome: caminho.split("/").pop(),
    url,
  }))
  .sort((a, b) => a.nome.localeCompare(b.nome));

export default function Perfil() {
  const navigate = useNavigate();

  const [nome, setNome] = useState("");
  const [avatar, setAvatar] = useState(null);
  const [carregando, setCarregando] = useState(false);
  const [carregandoPerfil, setCarregandoPerfil] = useState(true);
  const [erro, setErro] = useState("");
  const [sucesso, setSucesso] = useState("");

  const [modalAberto, setModalAberto] = useState(false);
  const [avatarSelecionado, setAvatarSelecionado] = useState(null);

  const avatarUrl = imagensAvatares.find(
    (imagem) => imagem.nome === avatar
  )?.url;

  // Busca dados iniciais (futuramente virão da API do Node.js)
  useEffect(() => {
    const controller = new AbortController();

    async function carregarPerfil() {
      try {
        const dados = await api("/auth/me", {
          signal: controller.signal,
        });

        if (controller.signal.aborted) return;

        setNome(dados.usuario.nome);
        setAvatar(dados.usuario.avatar ?? null);

        localStorage.setItem("usuario", JSON.stringify(dados.usuario));
      } catch (error) {
        if (controller.signal.aborted) return;

        if (error.status === 401) {
          navigate("/", { replace: true });
          return;
        }

        setErro(error.message || "Não foi possível carregar o perfil.");
      } finally {
        if (!controller.signal.aborted) {
          setCarregandoPerfil(false);
        }
      }
    }

    carregarPerfil();

    return () => controller.abort();
  }, [navigate]);

  // Salva o perfil (Nome e/ou Avatar)
  async function salvarPerfil() {
    if (carregando || carregandoPerfil) return;

    const nomeFormatado = nome.trim();

    setErro("");
    setSucesso("");

    if (!nomeFormatado || [...nomeFormatado].length > 50) {
      setErro("Informe um nome com 1 a 50 caracteres.");
      return;
    }

    try {
      setCarregando(true);

      const dados = await api("/usuario", {
        method: "PUT",
        body: {
          nome: nomeFormatado,
          avatar,
        },
      });

      setNome(dados.nome);
      setAvatar(dados.avatar ?? null);

      let usuarioSalvo = {};

      try {
        usuarioSalvo = JSON.parse(
          localStorage.getItem("usuario") || "{}"
        ) || {};
      } catch {
        usuarioSalvo = {};
      }

      localStorage.setItem(
        "usuario",
        JSON.stringify({
          ...usuarioSalvo,
          nome: dados.nome,
          avatar: dados.avatar ?? null,
        })
      );

      setSucesso("Perfil atualizado com sucesso!");
    } catch (error) {
      if (error.status === 401) {
        navigate("/", { replace: true });
        return;
      }

      setErro(error.message || "Não foi possível salvar as alterações.");
    } finally {
      setCarregando(false);
    }
  }

  // Abre o modal de avatares
  function abrirModal() {
    setAvatarSelecionado(avatar);
    setModalAberto(true);
  }

  // Confirma o avatar selecionado
  function confirmarAvatar() {
    if (!avatarSelecionado) return;

    setAvatar(avatarSelecionado);
    setModalAberto(false);
    
    // Opcional: Se quiser salvar automaticamente ao escolher o avatar, 
    // pode chamar salvarPerfil() aqui ou deixar para o botão principal "SALVAR".
  }

  return (
    <div className="flex min-h-screen bg-[#edf5ff]">
      {/* CONTEÚDO DO PERFIL */}
      <main className="flex-1 min-w-0 min-h-screen p-4 sm:p-6">
        <div className="w-full min-h-[calc(100vh-3rem)] bg-white rounded-[28px] shadow-[0_15px_50px_rgba(30,100,180,0.15)] flex overflow-hidden">
          <section className="flex-1 flex items-center justify-center px-5 py-10 sm:px-10">
            <div className="w-full max-w-[550px]">

              {/* AVATAR */}
              <div className="flex flex-col items-center mb-10">
                <div className="w-40 h-40 rounded-full border-4 border-[#2387ed] bg-[#f3f8fd] overflow-hidden flex items-center justify-center shadow-lg shadow-blue-100">
                  {avatarUrl ? (
                    <img
                      src={avatarUrl}
                      alt="Avatar do usuário"
                      className="w-full h-full object-cover"
                    />
                  ) : (
                    <svg
                      viewBox="0 0 24 24"
                      className="w-20 h-20 text-[#2387ed]"
                      fill="currentColor"
                    >
                      <path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm0 2c-4 0-7 2-7 4.5V21h14v-2.5c0-2.5-3-4.5-7-4.5Z" />
                    </svg>
                  )}
                </div>

                <button
                  type="button"
                  onClick={abrirModal}
                  disabled={carregando || carregandoPerfil}
                  className="mt-5 px-7 py-3 rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold shadow-lg shadow-blue-200 hover:scale-105 hover:shadow-xl transition-all"
                >
                  TROCAR AVATAR
                </button>
              </div>

              {/* NOME DE USUÁRIO */}
              <div className="mb-8">
                <label className="block text-[#084b91] font-semibold mb-3 text-lg">
                  Nome
                </label>

                <input
                  type="text"
                  value={nome}
                  disabled={carregando || carregandoPerfil}
                  onChange={(e) => {
                    setNome(e.target.value);
                    setErro("");
                    setSucesso("");
                  }}
                  placeholder="Digite seu nome"
                  maxLength={50}
                  className="w-full h-[60px] px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-gray-700"
                />
              </div>

              {carregandoPerfil && (
                <p className="mb-4 text-center text-blue-600">
                  Carregando perfil...
                </p>
              )}

              {erro && (
                <p role="alert" className="mb-4 text-center text-red-600">
                  {erro}
                </p>
              )}

              {sucesso && (
                <p role="status" className="mb-4 text-center text-green-600">
                  {sucesso}
                </p>
              )}

              {/* BOTÃO SALVAR */}
              <div className="flex justify-center pt-2">
                <button
                  type="button"
                  onClick={salvarPerfil}
                  disabled={carregando || carregandoPerfil}
                  className="w-[115px] h-[58px] rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold text-lg shadow-lg shadow-blue-200 hover:scale-105 hover:shadow-xl transition-all disabled:opacity-50"
                >
                  {carregando ? "..." : "SALVAR"}
                </button>
              </div>
            </div>
          </section>
        </div>
      </main>

      {/* MODAL DE AVATARES */}
      {modalAberto && (
        <div className="fixed inset-0 z-50 bg-[#03418f]/50 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="bg-white w-full max-w-[650px] rounded-[25px] shadow-2xl p-6 sm:p-8 max-h-[90vh] overflow-y-auto">

            {/* CABEÇALHO */}
            <div className="flex items-center justify-between mb-6">
              <div>
                <h2 className="text-2xl font-extrabold text-[#064c9e]">
                  ESCOLHA SEU AVATAR
                </h2>

                <p className="text-sm text-[#6482a4] mt-1">
                  Selecione uma imagem para seu perfil.
                </p>
              </div>

              <button
                type="button"
                onClick={() => setModalAberto(false)}
                className="text-[#6482a4] hover:text-[#064c9e] text-3xl font-bold transition"
              >
                &times;
              </button>
            </div>

            {/* IMAGENS */}
            {imagensAvatares.length > 0 ? (
              <div className="grid grid-cols-3 sm:grid-cols-4 gap-4 mb-8">
                {imagensAvatares.map((imagem, index) => (
                  <button
                    key={imagem.nome}
                    type="button"
                    onClick={() => setAvatarSelecionado(imagem.nome)}
                    aria-label={`Selecionar avatar ${index + 1}`}
                    aria-pressed={avatarSelecionado === imagem.nome}
                    className={`aspect-square rounded-2xl overflow-hidden border-4 transition-all hover:scale-105 ${avatarSelecionado === imagem.nome
                        ? "border-[#1679df] shadow-lg shadow-blue-200"
                        : "border-[#e2effb] hover:border-[#8bbdf0]"
                      }`}
                  >
                    <img
                      src={imagem.url}
                      alt={`Avatar ${index + 1}`}
                      className="w-full h-full object-cover"
                    />
                  </button>
                ))}
              </div>
            ) : (
              <p className="text-center text-[#6482a4] py-10">
                Nenhum avatar encontrado na pasta assets/avatares.
              </p>
            )}

            {/* BOTÕES */}
            <div className="flex justify-end gap-3">
              <button
                type="button"
                onClick={() => setModalAberto(false)}
                className="px-5 py-3 rounded-full border border-[#c8ddf2] text-[#064c9e] font-bold hover:bg-[#f3f8fd] transition"
              >
                CANCELAR
              </button>

              <button
                type="button"
                onClick={confirmarAvatar}
                disabled={!avatarSelecionado}
                className="px-6 py-3 rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold shadow-lg shadow-blue-200 hover:scale-105 transition disabled:opacity-40 disabled:cursor-not-allowed disabled:hover:scale-100"
              >
                USAR AVATAR
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
