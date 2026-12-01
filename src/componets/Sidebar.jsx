import { useState } from "react";
import {
  House,
  BookOpen,
  Trophy,
  UserRound,
  LogOut,
  Menu,
  X,
} from "lucide-react";
import { NavLink, useNavigate } from "react-router-dom";

export default function Sidebar() {
  const navigate = useNavigate();
  const [menuAberto, setMenuAberto] = useState(false);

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
    <aside className="flex w-full shrink-0 flex-col bg-[#172554] px-4 py-4 text-white lg:w-64 lg:min-h-screen lg:px-5 lg:py-6">
      {/* LOGO E BOTÃO DO MENU */}
      <div className="flex items-center justify-between gap-3 px-1 lg:mb-12 lg:px-3">
        <h1 className="text-xl font-bold tracking-wide lg:text-2xl">
          Quiz<span className="text-blue-400">Integrador</span>
        </h1>

        <button
          type="button"
          onClick={() => setMenuAberto((aberto) => !aberto)}
          aria-label={menuAberto ? "Fechar menu" : "Abrir menu"}
          aria-expanded={menuAberto}
          aria-controls="menu-principal"
          className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl text-white transition hover:bg-blue-900 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white lg:hidden"
        >
          {menuAberto ? (
            <X size={26} aria-hidden="true" />
          ) : (
            <Menu size={26} aria-hidden="true" />
          )}
        </button>
      </div>

      {/* MENU RECOLHÍVEL NO CELULAR */}
      <div
        id="menu-principal"
        onKeyDown={(evento) => {
          if (evento.key === "Escape") {
            setMenuAberto(false);

            evento.currentTarget.parentElement
              ?.querySelector('button[aria-controls="menu-principal"]')
              ?.focus();
          }
        }}
        className={`${menuAberto ? "flex" : "hidden"
          } mt-4 flex-col lg:mt-0 lg:flex lg:flex-1`}
      >
        <nav
          aria-label="Menu principal"
          className="flex flex-col gap-2 lg:flex-1 lg:gap-3"
        >
          {menuItems.map((item) => {
            const Icone = item.icone;

            return (
              <NavLink
                key={item.rota}
                to={item.rota}
                onClick={() => setMenuAberto(false)}
                className={({ isActive }) =>
                  `flex min-h-[48px] min-w-0 items-center gap-3
                  rounded-xl px-4 py-3 transition-all duration-200
                  lg:gap-4
                  ${isActive
                    ? "bg-blue-600 text-white shadow-lg"
                    : "text-slate-300 hover:bg-blue-900 hover:text-white"
                  }`
                }
              >
                <Icone size={21} className="shrink-0" />
                <span className="text-sm font-medium">{item.nome}</span>
              </NavLink>
            );
          })}
        </nav>

        {/* SAIR */}
        <div className="mt-3 border-t border-blue-900 pt-3 lg:mt-0 lg:pt-5">
          <button
            type="button"
            onClick={sair}
            className="flex min-h-[48px] w-full items-center gap-3 rounded-xl px-4 py-3 text-red-300 transition-all hover:bg-red-500/10 hover:text-red-200 lg:gap-4"
          >
            <LogOut size={21} className="shrink-0" />
            <span className="text-sm font-medium">Sair</span>
          </button>
        </div>
      </div>
    </aside>
  );
}