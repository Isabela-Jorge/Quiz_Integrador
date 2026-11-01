import { useState, useEffect } from "react";

// Carrega automaticamente as imagens da pasta avatares
const imagensAvatares = Object.values(
  import.meta.glob("../assets/avatares/*.{png,jpg,jpeg,webp,svg}", {
    eager: true,
    import: "default",
  })
);

export default function Perfil() {
  const [nome, setNome] = useState("");
  const [avatar, setAvatar] = useState(null);
  const [carregando, setCarregando] = useState(false);

  const [modalAberto, setModalAberto] = useState(false);
  const [avatarSelecionado, setAvatarSelecionado] = useState(null);

  // Busca dados iniciais (futuramente virão da API do Node.js)
  useEffect(() => {
    const carregarPerfil = async () => {
      try {
        // PONTO DE INTEGRAÇÃO COM A API (Node.js / MySQL):
        // const resposta = await api.get("/api/usuario/1");
        // setNome(resposta.data.nome);
        // setAvatar(resposta.data.avatar);

        // Fallback temporário (localStorage)
        const nomeSalvo = localStorage.getItem("nome");
        const avatarSalvo = localStorage.getItem("avatarSelecionado");
        if (nomeSalvo) setNome(nomeSalvo);
        if (avatarSalvo) setAvatar(avatarSalvo);
      } catch (err) {
        console.error("Erro ao carregar perfil:", err);
      }
    };

    carregarPerfil();
  }, []);

  // Salva o perfil (Nome e/ou Avatar)
  async function salvarPerfil() {
    const nomeFormatado = nome.trim();

    if (!nomeFormatado) {
      alert("Digite seu nome de usuário.");
      return;
    }

    try {
      setCarregando(true);

      // PONTO DE INTEGRAÇÃO COM A API (Node.js / MySQL):
      // await api.put("/api/usuario", { nome: nomeFormatado, avatar });

      // Temporário (localStorage)
      localStorage.setItem("nome", nomeFormatado);
      if (avatar) localStorage.setItem("avatarSelecionado", avatar);

      alert("Perfil atualizado com sucesso!");
    } catch (err) {
      console.error("Erro ao salvar perfil:", err);
      alert("Não foi possível salvar as alterações.");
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
                  {avatar ? (
                    <img
                      src={avatar}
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
                  className="mt-5 px-7 py-3 rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold shadow-lg shadow-blue-200 hover:scale-105 hover:shadow-xl transition-all"
                >
                  TROCAR AVATAR
                </button>
              </div>

              {/* NOME DE USUÁRIO */}
              <div className="mb-8">
                <label className="block text-[#084b91] font-semibold mb-3 text-lg">
                  Nome de usuário
                </label>

                <input
                  type="text"
                  value={nome}
                  onChange={(e) => setNome(e.target.value)}
                  placeholder="Digite seu nome de usuário"
                  maxLength={50}
                  className="w-full h-[60px] px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-gray-700"
                />
              </div>

              {/* BOTÃO SALVAR */}
              <div className="flex justify-center pt-2">
                <button
                  type="button"
                  onClick={salvarPerfil}
                  disabled={carregando}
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
                    key={index}
                    type="button"
                    onClick={() => setAvatarSelecionado(imagem)}
                    className={`aspect-square rounded-2xl overflow-hidden border-4 transition-all hover:scale-105 ${
                      avatarSelecionado === imagem
                        ? "border-[#1679df] shadow-lg shadow-blue-200"
                        : "border-[#e2effb] hover:border-[#8bbdf0]"
                    }`}
                  >
                    <img
                      src={imagem}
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