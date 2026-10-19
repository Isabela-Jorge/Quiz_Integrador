
import { useState } from "react";

export default function Login({ onGoToCadastro }) {
  // Guarda o usuário e a senha digitados.
  const [usuario, setUsuario] = useState("");
  const [senha, setSenha] = useState("");
  const [erroSenha, setErroSenha] = useState("");

  // Controla a exibição da senha.
  const [mostrarSenha, setMostrarSenha] = useState(false);

  // Executa quando o formulário é enviado.
  function handleLogin(event) {
  event.preventDefault();

  if (senha.length < 6) {
    setErroSenha("A senha deve ter no mínimo 6 caracteres.");
    return;
  }

  if (senha.length > 8) {
    setErroSenha("A senha deve ter no máximo 8 caracteres.");
    return;
  }

  setErroSenha("");

  // A autenticação será conectada ao backend depois.
  console.log("Usuário:", usuario);
  console.log("Senha preenchida:", senha);
}
    // Valida o tamanho da senha.
    if (senha.length < 6) {
      alert("A senha deve ter no mínimo 6 caracteres.");
      return;
    }

    if (senha.length > 8) {
      alert("A senha deve ter no máximo 8 caracteres.");
      return;
    }

    // A autenticação será conectada ao backend depois.
    console.log("Usuário:", usuario);
    console.log("Senha preenchida:", senha);
  }

  return (
    <main className="min-h-screen bg-[#740d43] flex items-center justify-center p-4 sm:p-8">
      <section className="w-full max-w-6xl min-h-[650px] overflow-hidden rounded-[28px] bg-white shadow-2xl grid grid-cols-1 md:grid-cols-[38%_62%]">

        {/* Painel lateral com botão de cadastro */}
        <aside className="relative hidden md:flex flex-col justify-center overflow-hidden bg-gradient-to-br from-[#e5a0c0] via-[#cf5797] to-[#8d185d] p-10">
          <div className="absolute -left-24 -top-20 h-80 w-80 rotate-45 border-[55px] border-[#8d185d]/80" />
          <div className="absolute -bottom-28 -left-24 h-96 w-96 rotate-45 border-[65px] border-[#a82b70]/80" />
          <div className="absolute -right-20 top-1/3 h-72 w-72 rounded-full bg-white/10 blur-3xl" />

          <div className="relative z-10 space-y-10">
            <div className="rounded-full bg-white py-5 text-center text-xl font-bold text-gray-900 shadow-lg">
              LOGIN
            </div>

            <button
              type="button"
              onClick={onGoToCadastro}
              className="w-full rounded-full border border-white/50 py-4 font-semibold text-white transition hover:bg-white/15"
            >
              CADASTRE-SE
            </button>
          </div>
        </aside>

        {/* Área principal do login */}
        <div className="flex flex-col justify-between">
          <div className="flex flex-1 items-center justify-center px-6 py-12 sm:px-12 lg:px-20">
            <div className="w-full max-w-lg">

              {/* Ícone e título */}
              <div className="mb-10 text-center">
                <div className="mx-auto mb-4 flex h-24 w-24 items-center justify-center rounded-full bg-gradient-to-br from-[#e4a1c1] to-[#a82b70] text-white shadow-lg">
                  <svg
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.5"
                    className="h-14 w-14"
                    aria-hidden="true"
                  >
                    <circle cx="12" cy="7" r="3.5" />
                    <path d="M4 20c.5-4.5 3.3-7 8-7s7.5 2.5 8 7H4Z" />
                  </svg>
                </div>

                <h1 className="text-3xl font-bold text-[#8d185d]">
                  LOGIN
                </h1>
                <p className="mt-2 text-sm text-gray-500">
                  Entre na sua conta para continuar
                </p>
              </div>

              {/* Formulário de usuário e senha */}
              <form onSubmit={handleLogin} className="space-y-8">

                {/* Campo para digitar o usuário */}
                <div className="flex items-center gap-4 border-b-2 border-gray-300 pb-3 transition focus-within:border-[#c45491]">
                  <input
                    type="text"
                    placeholder="Usuário"
                    aria-label="Usuário"
                    autoComplete="username"
                    required
                    value={usuario}
                    onChange={(event) => setUsuario(event.target.value)}
                    className="w-full bg-transparent text-gray-800 outline-none placeholder:text-gray-400"
                  />
                </div>

                {/* Campo para digitar a senha */}
                <div className="flex items-center gap-4 border-b-2 border-gray-300 pb-3 transition focus-within:border-[#c45491]">
                  <input
                    type={mostrarSenha ? "text" : "password"}
                    placeholder="Senha"
                    aria-label="Senha"
                    autoComplete="current-password"
                    required
                    value={senha}
                    onChange={(event) => {
                      setSenha(event.target.value);
                      setErroSenha("");
                    }}
                    className="w-full bg-transparent text-gray-800 outline-none placeholder:text-gray-400"
                  />

                  {/* Botão para mostrar ou ocultar a senha */}
                  <button
                    type="button"
                    onClick={() => setMostrarSenha(!mostrarSenha)}
                    className="whitespace-nowrap text-xs text-gray-500 hover:text-[#8d185d]"
                  >
                    {mostrarSenha ? "Ocultar" : "Mostrar"}
                  </button>
                </div>

                {erroSenha && (
               <p className="mt-2 text-sm text-red-600" role="alert">
               {erroSenha}
              </p>
                  )}

                {/* Botões de recuperação e entrada */}
                <div className="flex items-center justify-between gap-3">
                  <button
                    type="button"
                    className="text-sm text-[#b34c83] hover:underline"
                    onClick={() =>
                      alert("A recuperação de senha será implementada depois.")
                    }
                  >
                    Esqueceu a senha?
                  </button>

                  <button
                    type="submit"
                    className="rounded-full bg-[#bd528c] px-9 py-3 font-semibold text-white shadow-md transition hover:bg-[#982c69] hover:shadow-lg"
                  >
                    ENTRAR
                  </button>
                </div>
              </form>

              {/* Cadastro exibido em telas pequenas */}
              <p className="mt-8 text-center text-sm text-gray-500 md:hidden">
                Ainda não tem conta?{" "}
                <button
                  type="button"
                  onClick={onGoToCadastro}
                  className="font-semibold text-[#a82b70] hover:underline"
                >
                  Cadastre-se
                </button>
              </p>
            </div>
          </div>

          {/* Rodapé da página */}
          <footer className="border-t border-gray-100 px-5 py-6 sm:px-10">
            <p className="text-center text-sm font-semibold text-gray-700">
              Quiz Educacional
            </p>
            <p className="mt-1 text-center text-xs text-gray-400">
              Aprenda, responda e acompanhe seu desempenho!
            </p>
          </footer>
        </div>
      </section>
    </main>
  );