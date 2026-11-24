import { House, BookOpen, Trophy, UserRound, LogOut } from "lucide-react";
import { NavLink, useNavigate } from "react-router-dom";

export default function Sidebar() {
  const navigate = useNavigate();

  function sair() {
    localStorage.removeItem("token");
    localStorage.removeItem("usuario");

    navigate("/", { replace: true });
  }

  const menuItems = [
    { nome: "Home", icone: House, rota: "/Home" },
    { nome: "Ranking", icone: Trophy, rota: "/Ranking" },
    { nome: "Disciplinas", icone: BookOpen, rota: "/disciplinas" },
    { nome: "Meu perfil", icone: UserRound, rota: "/Perfil" },
  ];

  return (
    <aside className="flex flex-col w-64 min-h-screen shrink-0 bg-[#172554] text-white px-5 py-6">
      {/* LOGO */}
      <div className="mb-12 px-3">
        <h1 className="text-2xl font-bold tracking-wide">
          Quiz<span className="text-blue-400">Integrador</span>
        </h1>
      </div>

      {/* MENU */}
      <nav className="flex flex-col gap-3 flex-1">
        {menuItems.map((item) => {
          const Icone = item.icone;

          return (
            <NavLink
              key={item.rota}
              to={item.rota}
              className={({ isActive }) =>
                `flex items-center gap-4 px-4 py-3 rounded-xl
                transition-all duration-200
                ${
                  isActive
                    ? "bg-blue-600 text-white shadow-lg"
                    : "text-slate-300 hover:bg-blue-900 hover:text-white"
                }`
              }
            >
              <Icone size={21} />
              <span className="font-medium text-sm">{item.nome}</span>
            </NavLink>
          );
        })}
      </nav>

      {/* RODAPÉ */}
      <div className="border-t border-blue-900 pt-5">
        <button
          type="button"
          onClick={sair}
          className="w-full flex items-center gap-4 px-4 py-3 rounded-xl text-red-300 hover:bg-red-500/10 hover:text-red-200 transition-all"
        >
          <LogOut size={21} />
          <span className="text-sm font-medium">Sair</span>
        </button>
      </div>
    </aside>
  );
}
