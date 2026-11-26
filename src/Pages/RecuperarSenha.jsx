import { useRef, useState } from "react";
import { Link } from "react-router-dom";
import { API_URL } from "../services/api";

export default function RecuperarSenha() {
    const [email, setEmail] = useState("");
    const [erro, setErro] = useState("");
    const [sucesso, setSucesso] = useState("");
    const [carregando, setCarregando] = useState(false);

    const enviando = useRef(false);

    const handleSubmit = async (evento) => {
        evento.preventDefault();

        if (enviando.current) return;

        setErro("");
        setSucesso("");

        const emailFormatado = email.trim();

        if (
            !emailFormatado ||
            emailFormatado.length > 100 ||
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailFormatado)
        ) {
            setErro("Informe um e-mail válido com até 100 caracteres.");
            return;
        }

        enviando.current = true;
        setCarregando(true);

        try {
            const resposta = await fetch(`${API_URL}/auth/recuperar-senha`, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                },
                body: JSON.stringify({ email: emailFormatado }),
            });

            const resultado = await resposta.json().catch(() => null);

            if (!resposta.ok) {
                throw new Error(
                    resultado?.erro?.mensagem ||
                    "Não foi possível solicitar a recuperação."
                );
            }

            if (!resultado?.mensagem) {
                throw new Error(
                    "Não foi possível confirmar a solicitação. Confira sua caixa de entrada antes de tentar novamente."
                );
            }

            setSucesso(resultado.mensagem);
        } catch (falha) {
            setErro(
                falha instanceof TypeError
                    ? "Falha de conexão. Confira sua caixa de entrada antes de tentar novamente."
                    : falha.message || "Não foi possível solicitar a recuperação."
            );
        } finally {
            enviando.current = false;
            setCarregando(false);
        }
    };

    return (
        <main className="min-h-screen min-h-[100svh] bg-[#edf5ff] flex items-start sm:items-center justify-center p-4 sm:p-6">
            <section
                aria-labelledby="titulo-recuperacao"
                className="w-full max-w-md min-w-0 rounded-3xl bg-white p-6 sm:p-8 shadow-xl"
            >
                <p className="mb-6 text-center text-3xl font-extrabold text-blue-600">
                    QuizMaster
                </p>

                <h1
                    id="titulo-recuperacao"
                    className="text-center text-2xl font-bold text-[#064c9e]"
                >
                    Esqueci minha senha
                </h1>

                <p className="mt-3 text-center text-slate-600">
                    Informe o e-mail cadastrado para solicitar um link de recuperação.
                </p>

                <form
                    onSubmit={handleSubmit}
                    className="mt-6 space-y-5"
                    noValidate
                >
                    <div>
                        <label
                            htmlFor="email-recuperacao"
                            className="mb-2 block font-semibold text-[#084b91]"
                        >
                            E-mail
                        </label>

                        <input
                            id="email-recuperacao"
                            type="email"
                            autoComplete="email"
                            autoCapitalize="none"
                            spellCheck={false}
                            maxLength={100}
                            value={email}
                            onChange={(evento) => {
                                setEmail(evento.target.value);
                                setErro("");
                                setSucesso("");
                            }}
                            disabled={carregando}
                            className="w-full min-w-0 h-14 px-4 rounded-xl border border-blue-200 bg-blue-50 text-base text-slate-800 outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-100 disabled:opacity-60"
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

                    {sucesso && (
                        <div role="status" className="text-center text-green-700">
                            <p>{sucesso}</p>
                            <p className="mt-2 text-sm">
                                Confira também a pasta de spam. O link é válido por
                                15 minutos; use somente o mais recente.
                            </p>
                        </div>
                    )}

                    <button
                        type="submit"
                        disabled={carregando}
                        className="min-h-14 w-full rounded-full bg-blue-600 px-4 py-3 font-bold text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-60"
                    >
                        {carregando ? "SOLICITANDO..." : "ENVIAR LINK"}
                    </button>
                </form>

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