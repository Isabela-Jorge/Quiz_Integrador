export const API_URL = (
    import.meta.env.VITE_API_URL || "http://localhost:3000/api"
).replace(/\/+$/, "");

export async function api(
    caminho,
    { method = "GET", body, signal } = {}
) {
    const token = localStorage.getItem("token");

    if (!token) {
        const erro = new Error("Faça login para continuar.");
        erro.status = 401;
        throw erro;
    }

    const resposta = await fetch(`${API_URL}${caminho}`, {
        method,
        signal,
        headers: {
            Authorization: `Bearer ${token}`,
            ...(body !== undefined
                ? { "Content-Type": "application/json" }
                : {}),
        },
        ...(body !== undefined
            ? { body: JSON.stringify(body) }
            : {}),
    });

    const resultado = await resposta.json();

    if (!resposta.ok) {
        if (resposta.status === 401) {
            localStorage.removeItem("token");
            localStorage.removeItem("usuario");
        }

        const erro = new Error(
            resultado.erro?.mensagem || "Não foi possível concluir a operação."
        );

        erro.status = resposta.status;
        erro.codigo = resultado.erro?.codigo;

        throw erro;
    }

    return resultado;
}