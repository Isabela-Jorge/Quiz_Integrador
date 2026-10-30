
import { useState } from "react";

function Perfil() {
  const [nome, setNome] = useState("Usuário");
  const [avatar, setAvatar] = useState(null);

  function escolherFoto(event) {
    const arquivo = event.target.files[0];

    if (arquivo) {
      setAvatar(URL.createObjectURL(arquivo));
    }
  }

  function salvarPerfil() {
    localStorage.setItem("nomeUsuario", nome);
    alert("Perfil salvo com sucesso!");
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-100 p-5">

      <div className="w-full max-w-xl bg-white p-10 rounded-2xl shadow-lg text-center">

        <h1 className="text-3xl font-bold text-gray-800 mb-8">
          Meu Perfil
        </h1>

        {/* Foto de perfil */}
        <div className="w-36 h-36 mx-auto mb-5 rounded-full border-4 border-purple-500 bg-gray-100 overflow-hidden flex items-center justify-center">

          {avatar && (
            <img
              src={avatar}
              alt="Foto de perfil"
              className="w-full h-full object-cover"
            />
          )}

        </div>

        <label className="inline-block px-5 py-3 bg-purple-600 hover:bg-purple-700 text-white rounded-lg cursor-pointer transition">
          Escolher foto

          <input
            type="file"
            accept="image/*"
            onChange={escolherFoto}
            className="hidden"
          />
        </label>

        {/* Nome de usuário */}
        <div className="mt-10 text-left">

          <label className="block text-gray-700 font-semibold mb-2">
            Nome de usuário
          </label>

          <input
            type="text"
            value={nome}
            onChange={(e) => setNome(e.target.value)}
            placeholder="Digite seu nome"
            className="w-full p-3 border border-gray-300 rounded-lg outline-none focus:ring-2 focus:ring-purple-400"
          />

        </div>

        <button
          onClick={salvarPerfil}
          className="w-full mt-8 py-3 bg-purple-600 hover:bg-purple-700 text-white font-bold rounded-lg transition"
        >
          Salvar alterações
        </button>

      </div>
    </div>
  );
}

export default Perfil;
