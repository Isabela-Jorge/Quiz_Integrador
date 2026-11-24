import { useEffect, useState } from "react";
import { Navigate, Outlet } from "react-router-dom";
import { api } from "../services/api";

export default function RotaProtegida() {
    const [status, setStatus] = useState("carregando");
    const [tentativa, setTentativa] = useState(0);

    useEffect(() => {
        const controller = new AbortController();

        async function validarSessao() {
            setStatus("carregando");

            if (!localStorage.getItem("token")) {
                setStatus("semSessao");
                return;
            }

            try {
                const dados = await api("/auth/me", {
                    signal: controller.signal,
                });

                if (controller.signal.aborted) return;

                localStorage.setItem("usuario", JSON.stringify(dados.usuario));
                setStatus("autenticado");
            } catch (error) {
                if (controller.signal.aborted) return;

                if (error.status === 401) {
                    localStorage.removeItem("token");
                    localStorage.removeItem("usuario");
                    setStatus("semSessao");
                    return;
                }

                setStatus("erro");
            }
        }

        validarSessao();

        return () => controller.abort();
    }, [tentativa]);

    if (status === "semSessao") {
        return <Navigate to="/" replace />;
    }

    if (status === "carregando") {
        return (
            <div className="min-h-screen flex items-center justify-center bg-slate-100">
                <p className="text-slate-600">Validando sessão...</p>
            </div>
        );
    }

    if (status === "erro") {
        return (
            <div className="min-h-screen flex flex-col items-center justify-center gap-4 bg-slate-100 p-6">
                <p role="alert" className="text-red-600 text-center">
                    Não foi possível verificar sua sessão. Confira a conexão com a API.
                </p>

                <button
                    type="button"
                    onClick={() => setTentativa((valor) => valor + 1)}
                    className="rounded-xl bg-blue-600 px-5 py-3 text-white font-bold"
                >
                    Tentar novamente
                </button>
            </div>
        );
    }

    return <Outlet />;
}