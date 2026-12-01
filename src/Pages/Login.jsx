import { useState } from "react";
import { Eye, EyeOff } from "lucide-react";
import miniEinstein from "../assets/Einteins/miniEinstein-boasVindas.png";
import { useNavigate } from "react-router-dom";
import { API_URL } from "../services/api";

export default function AuthContainer() {
  const navigate = useNavigate();
  const [isLogin, setIsLogin] = useState(true);

  //ocultação de senhas
  const [mostrarSenhaLogin, setMostrarSenhaLogin] = useState(false);
  const [mostrarSenhaCadastro, setMostrarSenhaCadastro] = useState(false);

  // Estados de Login
  const [usuarioLogin, setUsuarioLogin] = useState("");
  const [senhaLogin, setSenhaLogin] = useState("");

  // Estados de Cadastro
  const [nomeCadastro, setNomeCadastro] = useState("");
  const [usuarioCadastro, setUsuarioCadastro] = useState("");
  const [emailCadastro, setEmailCadastro] = useState("");
  const [senhaCadastro, setSenhaCadastro] = useState("");

  // Estados gerais
  const [erro, setErro] = useState("");
  const [sucesso, setSucesso] = useState("");
  const [carregando, setCarregando] = useState(false);

  // Validações
  const validarUsuario = (usuario) => {
    return /^[A-Za-z0-9_]{3,20}$/.test(usuario);
  };

  const validarSenha = (senha) => {
    return /^[A-Za-z0-9]{6,8}$/.test(senha);
  };

  const validarEmail = (email) => {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  };

  // Alternar entre Login e Cadastro
  const trocarModo = (estadoDesejado) => {
    setIsLogin(estadoDesejado);
    setErro("");
    setSucesso("");
  };

  // LOGIN
  const handleLogin = async (e) => {
    e.preventDefault();

    setErro("");
    setSucesso("");

    if (!usuarioLogin.trim()) {
      setErro("Digite seu nome de usuário.");
      return;
    }

    if (!validarUsuario(usuarioLogin)) {
      setErro(
        "O usuário deve ter de 3 a 20 caracteres, usando letras, números ou _.",
      );
      return;
    }

    if (!senhaLogin.trim()) {
      setErro("Digite sua senha.");
      return;
    }

    if (!validarSenha(senhaLogin)) {
      setErro(
        "A senha deve ter de 6 a 8 caracteres, contendo somente letras e números.",
      );
      return;
    }

    try {
      setCarregando(true);

      const resposta = await fetch(`${API_URL}/auth/login`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          usuario: usuarioLogin.trim(),
          senha: senhaLogin,
        }),
      });

      const resultado = await resposta.json();

      if (!resposta.ok) {
        throw new Error(
          resultado.erro?.mensagem || "Não foi possível realizar o login."
        );
      }

      if (
        typeof resultado.token !== "string" ||
        !resultado.token ||
        !resultado.usuario
      ) {
        throw new Error("A API retornou uma resposta de login incompleta.");
      }

      localStorage.setItem("token", resultado.token);
      localStorage.setItem("usuario", JSON.stringify(resultado.usuario));

      navigate("/home", { replace: true });
    } catch (error) {
      setErro(error.message || "Não foi possível realizar o login.");
    } finally {
      setCarregando(false);
    }
  };

  // CADASTRO
  const handleCadastro = async (e) => {
    e.preventDefault();

    if (carregando) return;

    setErro("");
    setSucesso("");

    const nome = nomeCadastro.trim();
    const usuario = usuarioCadastro.trim();
    const email = emailCadastro.trim();

    if (!nome || [...nome].length > 50) {
      setErro("Informe um nome com 1 a 50 caracteres.");
      return;
    }

    if (!validarUsuario(usuario)) {
      setErro(
        "O usuário deve ter de 3 a 20 caracteres, usando letras, números ou _."
      );
      return;
    }

    if (email.length > 100 || !validarEmail(email)) {
      setErro("Digite um e-mail válido com até 100 caracteres.");
      return;
    }

    if (!validarSenha(senhaCadastro)) {
      setErro(
        "A senha deve ter de 6 a 8 caracteres, contendo somente letras e números."
      );
      return;
    }

    try {
      setCarregando(true);

      const resposta = await fetch(
        `${API_URL}/auth/cadastro`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            nome,
            usuario,
            email,
            senha: senhaCadastro,
          }),
        }
      );

      const resultado = await resposta.json();

      if (!resposta.ok) {
        throw new Error(
          resultado.erro?.mensagem ||
          "Não foi possível realizar o cadastro."
        );
      }

      setUsuarioLogin(usuario);
      setSenhaLogin("");

      setNomeCadastro("");
      setUsuarioCadastro("");
      setEmailCadastro("");
      setSenhaCadastro("");

      setIsLogin(true);
      setSucesso("Cadastro realizado com sucesso! Entre com sua senha.");
    } catch (error) {
      setErro(error.message || "Não foi possível realizar o cadastro.");
    } finally {
      setCarregando(false);
    }
  };

  return (
    <main className="min-h-screen min-h-[100svh] bg-[#edf5ff] flex items-start lg:items-center justify-center p-3 sm:p-6">
      <div className="relative w-full max-w-[560px] lg:max-w-[1380px] min-w-0 lg:min-h-[780px] bg-white rounded-[24px] sm:rounded-[28px] shadow-[0_15px_50px_rgba(30,100,180,0.15)] flex flex-col lg:flex-row overflow-hidden">

        {/* LADO ESQUERDO - EINSTEIN */}
        <section className="relative w-full lg:w-[42%] shrink-0 bg-gradient-to-br from-[#0865c9] to-[#03418f] flex flex-col items-center justify-center overflow-hidden pt-20 pb-5 px-4 lg:p-0">

          {/* Decoração */}
          <div className="absolute w-[350px] h-[350px] bg-blue-400/20 rounded-full -top-32 -right-20 pointer-events-none" />

          <div className="absolute w-[450px] h-[450px] bg-blue-500/20 rounded-full -bottom-52 -left-20 pointer-events-none" />

          {/* Imagem */}
          <img
            src={miniEinstein}
            alt="Mini Einstein"
            className="relative z-10 w-[120px] h-[140px] mb-3 lg:mb-0 lg:w-[95%] lg:max-w-[470px] lg:h-[620px] object-contain"
          />

          {/* BOTÕES DE NAVEGAÇÃO */}
          <div className="relative lg:absolute lg:right-0 lg:top-1/2 lg:-translate-y-1/2 lg:translate-x-[25%] z-40 flex flex-row lg:flex-col items-center gap-2 lg:gap-0 w-full max-w-[340px] lg:w-auto lg:max-w-none">
            <button
              type="button"
              onClick={() => trocarModo(false)}
              className={`flex-1 lg:flex-none min-w-0 min-h-[48px] px-4 lg:px-9 py-3 lg:py-5 rounded-full font-bold text-base lg:text-lg transition-all duration-300 ${!isLogin
                ? "bg-white text-[#0755a9] shadow-lg"
                : "text-white hover:bg-white/10"
                }`}
            >
              SIGN UP
            </button>

            <button
              type="button"
              onClick={() => trocarModo(true)}
              className={`flex-1 lg:flex-none min-w-0 min-h-[48px] px-4 lg:px-9 py-3 lg:py-5 rounded-full font-bold text-base lg:text-lg transition-all duration-300 ${isLogin
                ? "bg-white text-[#0755a9] shadow-lg"
                : "text-white hover:bg-white/10"
                }`}
            >
              LOGIN
            </button>
          </div>
        </section>

        {/* LOGO */}
        <h1 className="absolute top-6 lg:top-8 left-0 lg:left-[34.5%] w-full lg:w-auto z-50 px-2 lg:px-0 text-center lg:text-left text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight whitespace-nowrap">
          <span className="text-white">Quiz</span>
          <span className="text-white lg:text-blue-500">Master</span>
        </h1>

        {/* LADO DIREITO - FORMULÁRIOS */}
        <section className="w-full lg:w-[58%] min-w-0 flex items-center justify-center px-4 sm:px-8 lg:px-10 xl:px-20 py-7 sm:py-8 lg:py-12">
          <div className="w-full min-w-0 max-w-[550px]">

            {/* ÍCONE */}
            <div className="flex justify-center mb-5">
              <div className="w-[72px] h-[72px] lg:w-[100px] lg:h-[100px] rounded-full bg-gradient-to-br from-[#2387ed] to-[#034ca8] flex items-center justify-center shadow-lg shadow-blue-200">
                <svg
                  viewBox="0 0 24 24"
                  className="w-9 h-9 lg:w-12 lg:h-12 text-white"
                  fill="currentColor"
                >
                  <path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm0 2c-4 0-7 2-7 4.5V21h14v-2.5c0-2.5-3-4.5-7-4.5Z" />

                  <path
                    d="M19 5v6m-3-3h6"
                    stroke="white"
                    strokeWidth="1.8"
                    fill="none"
                  />
                </svg>
              </div>
            </div>

            {/* TÍTULO */}
            <h1 className="text-center text-3xl lg:text-4xl font-extrabold text-[#064c9e] mb-3">
              {isLogin ? "LOGIN" : "SIGN UP"}
            </h1>

            <p className="text-center text-[#6482a4] mb-6 lg:mb-9">
              {isLogin
                ? "Entre com seu usuário e senha"
                : "Crie sua conta no QuizMaster"}
            </p>

            {/* FORMULÁRIO DE LOGIN */}
            {isLogin ? (
              <form
                onSubmit={handleLogin}
                className="space-y-5 lg:space-y-7"
                noValidate
              >
                {/* USUÁRIO */}
                <div>
                  <label className="block text-[#084b91] font-semibold mb-2 lg:mb-3 text-base lg:text-lg">
                    Usuário
                  </label>

                  <input
                    type="text"
                    placeholder="Seu nome de usuário"
                    value={usuarioLogin}
                    onChange={(e) => {
                      setUsuarioLogin(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="username"
                    className="w-full min-w-0 h-[54px] lg:h-[60px] px-4 lg:px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />
                </div>

                {/* SENHA */}
                <div className="relative">
                  <label className="block text-[#084b91] font-semibold mb-2 lg:mb-3 text-base lg:text-lg">
                    Senha
                  </label>

                  <input
                    type={mostrarSenhaLogin ? "text" : "password"}
                    placeholder="Sua senha"
                    value={senhaLogin}
                    onChange={(e) => {
                      setSenhaLogin(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="current-password"
                    className="w-full min-w-0 h-[54px] lg:h-[60px] px-4 lg:px-5 pr-14 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />

                  <button
                    type="button"
                    onClick={() => setMostrarSenhaLogin(!mostrarSenhaLogin)}
                    className="absolute right-2 bottom-[5px] lg:bottom-2 w-11 h-11 flex items-center justify-center text-[#6482a4] hover:text-blue-600 transition"
                    aria-label={
                      mostrarSenhaLogin ? "Ocultar senha" : "Mostrar senha"
                    }
                  >
                    {mostrarSenhaLogin ? (
                      <EyeOff size={22} />
                    ) : (
                      <Eye size={22} />
                    )}
                  </button>
                </div>

                {/* ERRO */}
                {erro && (
                  <p
                    role="alert"
                    className="text-red-600 text-sm text-center break-words"
                  >
                    {erro}
                  </p>
                )}

                {/* SUCESSO */}
                {sucesso && (
                  <p className="text-green-600 text-sm text-center break-words">
                    {sucesso}
                  </p>
                )}

                <div className="flex justify-end">
                  <button
                    type="button"
                    onClick={() => navigate("/recuperar-senha")}
                    disabled={carregando}
                    className="min-h-11 py-2 text-sm font-semibold text-blue-700 underline underline-offset-4 hover:text-blue-900 disabled:opacity-60"
                  >
                    Esqueci minha senha
                  </button>
                </div>

                {/* BOTÃO */}
                <div className="flex justify-center pt-2">
                  <button
                    type="submit"
                    disabled={carregando}
                    className="w-full sm:w-[215px] h-[58px] rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold text-lg shadow-lg shadow-blue-200 lg:hover:scale-105 hover:shadow-xl transition-all disabled:opacity-60 disabled:cursor-not-allowed"
                  >
                    {carregando ? "ENTRANDO..." : "LOGIN"}
                  </button>
                </div>
              </form>
            ) : (
              /* FORMULÁRIO DE CADASTRO */
              <form
                onSubmit={handleCadastro}
                className="space-y-5"
                noValidate
              >
                {/* NOME COMPLETO */}
                <div>
                  <label className="block text-[#084b91] font-semibold mb-2">
                    Nome completo
                  </label>

                  <input
                    type="text"
                    placeholder="Digite seu nome completo"
                    value={nomeCadastro}
                    onChange={(e) => {
                      setNomeCadastro(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="name"
                    className="w-full min-w-0 h-[55px] px-4 lg:px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />
                </div>

                {/* NOME DE USUÁRIO */}
                <div>
                  <label className="block text-[#084b91] font-semibold mb-2">
                    Nome de usuário
                  </label>

                  <input
                    type="text"
                    placeholder="Escolha um nome de usuário"
                    value={usuarioCadastro}
                    onChange={(e) => {
                      setUsuarioCadastro(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="username"
                    minLength={3}
                    maxLength={20}
                    className="w-full min-w-0 h-[55px] px-4 lg:px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />
                </div>

                {/* EMAIL */}
                <div>
                  <label className="block text-[#084b91] font-semibold mb-2">
                    E-mail
                  </label>

                  <input
                    type="email"
                    placeholder="name@example.com"
                    value={emailCadastro}
                    onChange={(e) => {
                      setEmailCadastro(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="email"
                    className="w-full min-w-0 h-[55px] px-4 lg:px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />
                </div>

                {/* SENHA */}
                <div>
                  <label className="block text-[#084b91] font-semibold mb-2">
                    Senha
                  </label>

                  <input
                    type="password"
                    placeholder="Crie uma senha"
                    value={senhaCadastro}
                    onChange={(e) => {
                      setSenhaCadastro(e.target.value);
                      setErro("");
                      setSucesso("");
                    }}
                    disabled={carregando}
                    autoComplete="new-password"
                    className="w-full min-w-0 h-[55px] px-4 lg:px-5 rounded-xl border border-[#c8ddf2] bg-[#f3f8fd] outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 transition text-base text-gray-700 disabled:opacity-60"
                  />
                </div>

                {/* ERRO */}
                {erro && (
                  <p
                    role="alert"
                    className="text-red-600 text-sm text-center break-words"
                  >
                    {erro}
                  </p>
                )}

                {/* SUCESSO */}
                {sucesso && (
                  <p className="text-green-600 text-sm text-center break-words">
                    {sucesso}
                  </p>
                )}

                {/* BOTÃO */}
                <div className="flex justify-center pt-2">
                  <button
                    type="submit"
                    disabled={carregando}
                    className="w-full sm:w-[215px] h-[58px] rounded-full bg-gradient-to-r from-[#1679df] to-[#0755bd] text-white font-bold text-lg shadow-lg shadow-blue-200 lg:hover:scale-105 hover:shadow-xl transition-all disabled:opacity-60 disabled:cursor-not-allowed"
                  >
                    {carregando ? "CADASTRANDO..." : "SIGN UP"}
                  </button>
                </div>
              </form>
            )}
          </div>
        </section>
      </div>
    </main>
  );
};