import { useRef, useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { API_URL } from "../services/api";

export default function RedefinirSenha() {
    const location = useLocation();
    const navigate = useNavigate();

    const [senha, setSenha] = useState("");
    const [confirmacao, setConfirmacao] = useState("");
    const [erro, setErro] = useState("");
    const [sucesso, setSucesso] = useState("");
    const [carregando, setCarregando] = useState(false);

    const enviando = useRef(false);

    // O backend envia o token no fragmento: #token=...
    const token =
        new URLSearchParams(location.hash.slice(1)).get("token") || "";

    const formatoValido = /^[a-f0-9]{64}$/.test(token);

    const handleSubmit = async (evento) => {
        evento.preventDefault();

        if (enviando.current) return;

        setErro("");

        if (!formatoValido) {
            setErro("Link inválido. Solicite uma nova recuperação.");
            return;
        }

        if (!/^[A-Za-z0-9]{6,8}$/.test(senha)) {
            setErro(
                "A senha deve ter de 6 a 8 caracteres, usando somente letras e números."
            );
            return;
        }

        if (senha !== confirmacao) {
            setErro("As senhas não coincidem.");
            return;
        }

        enviando.current = true;
        setCarregando(true);

        try {
            const resposta = await fetch(`${API_URL}/auth/redefinir-senha`, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                },
                body: JSON.stringify({ token, senha }),
            });

            const resultado = await resposta.json().catch(() => null);

            if (!resposta.ok) {
                throw new Error(
                    resultado?.erro?.mensagem ||
                    "Não foi possível redefinir a senha."
                );
            }

            if (!resultado?.mensagem) {
                throw new Error(
                    "Não foi possível confirmar a alteração. Tente entrar com a nova senha."
                );
            }

            // Remove a sessão local, invalidada pela troca de senha.
            localStorage.removeItem("token");
            localStorage.removeItem("usuario");

            setSenha("");
            setConfirmacao("");
            setSucesso(resultado.mensagem);

            // Retira o token do endereço após a confirmação.
            navigate("/redefinir-senha", { replace: true });
        } catch (falha) {
            setErro(
                falha instanceof TypeError
                    ? "Não foi possível confirmar a operação por falha de conexão. Tente entrar com a nova senha antes de solicitar outro link."
                    : falha.message || "Não foi possível redefinir a senha."
            );
        } finally {
            enviando.current = false;
            setCarregando(false);
        }
    };

    const campo =
        "w-full min-w-0 h-14 px-4 rounded-xl border border-blue-200 " +
        "bg-blue-50 text-base text-slate-800 outline-none " +
        "focus:border-blue-500 focus:ring-2 focus:ring-blue-100 " +
        "disabled:opacity-60";

    return (
        <main className="min-h-screen min-h-[100svh] bg-[#edf5ff] flex items-start sm:items-center justify-center p-4 sm:p-6">
            <section
                aria-labelledby="titulo-redefinicao"
                className="w-full max-w-md min-w-0 rounded-3xl bg-white p-6 sm:p-8 shadow-xl"
            >
                <p className="mb-6 text-center text-3xl font-extrabold text-blue-600">
                    QuizMaster
                </p>

                <h1
                    id="titulo-redefinicao"
                    className="text-center text-2xl font-bold text-[#064c9e]"
                >
                    Redefinir senha
                </h1>

                {sucesso ? (
                    <div className="mt-6">
                        <p role="status" className="text-center text-green-700">
                            {sucesso}
                        </p>
                    </div>
                ) : !formatoValido ? (
                    <p role="alert" className="mt-6 text-center text-red-600">
                        Link ausente ou inválido. Volte ao login e solicite uma nova
                        recuperação de senha.
                    </p>
                ) : (
                    <>
                        <p className="mt-3 text-center text-slate-600">
                            Escolha uma nova senha para acessar sua conta.
                        </p>

                        <form
                            onSubmit={handleSubmit}
                            className="mt-6 space-y-5"
                            noValidate
                        >
                            <div>
                                <label
                                    htmlFor="nova-senha"
                                    className="mb-2 block font-semibold text-[#084b91]"
                                >
                                    Nova senha
                                </label>

                                <input
                                    id="nova-senha"
                                    type="password"
                                    autoComplete="new-password"
                                    value={senha}
                                    onChange={(evento) => setSenha(evento.target.value)}
                                    disabled={carregando}
                                    aria-describedby="regra-senha"
                                    className={campo}
                                />

                                <p id="regra-senha" className="mt-2 text-sm text-slate-500">
                                    De 6 a 8 caracteres, somente letras e números.
                                </p>
                            </div>

                            <div>
                                <label
                                    htmlFor="confirmar-senha"
                                    className="mb-2 block font-semibold text-[#084b91]"
                                >
                                    Confirmar nova senha
                                </label>

                                <input
                                    id="confirmar-senha"
                                    type="password"
                                    autoComplete="new-password"
                                    value={confirmacao}
                                    onChange={(evento) =>
                                        setConfirmacao(evento.target.value)
                                    }
                                    disabled={carregando}
                                    className={campo}
                                />
                            </div>

                            {erro && (
                                <p
                                    role="alert"
                                    className="break-words text-center text-sm text-red-600"
                                >
                                    {erro}
                                </p>
                            )}

                            <button
                                type="submit"
                                disabled={carregando}
                                className="min-h-14 w-full rounded-full bg-blue-600 px-4 py-3 font-bold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
                            >
                                {carregando ? "SALVANDO..." : "SALVAR NOVA SENHA"}
                            </button>
                        </form>
                    </>
                )}

                <Link
                    to="/"
                    className="mt-6 flex min-h-11 items-center justify-center text-center font-semibold text-blue-700 underline underline-offset-4"
                >
                    Voltar ao login
                </Link>
            </section>
        </main>
    );
}