
import {
  BrowserRouter,
  Routes,
  Route,
  Navigate,
  Outlet,
} from "react-router-dom";

import RotaProtegida from "./componets/RotaProtegida";

// Páginas
import Login from "./Pages/Login";
import Home from "./Pages/Home";
import Ranking from "./Pages/Ranking";
import Disciplinas from "./Pages/Disciplinas";
import Perfil from "./Pages/Perfil";
import Quiz from "./Pages/Quiz";
import RedefinirSenha from "./Pages/RedefinirSenha";
import RecuperarSenha from "./Pages/RecuperarSenha";

// Componentes
import Sidebar from "./componets/Sidebar";

// Layout das páginas internas
function LayoutPrincipal() {
  return (
    <div className="flex min-h-screen flex-col lg:flex-row">
      {/* Sidebar única */}
      <Sidebar />

      {/* Conteúdo das páginas */}
      <main className="w-full min-w-0 flex-1">
        <Outlet />
      </main>
    </div>
  );
}

function App() {
  return (
    <BrowserRouter>
      <Routes>

        {/* Login */}
        <Route path="/" element={<Login />} />

        <Route path="/redefinir-senha" element={<RedefinirSenha />} />

        <Route path="/recuperar-senha" element={<RecuperarSenha />} />

        {/* Páginas internas */}
        <Route element={<RotaProtegida />}>

          <Route element={<LayoutPrincipal />}>

            <Route path="/home" element={<Home />} />

            <Route path="/ranking" element={<Ranking />} />

            <Route path="/disciplinas" element={<Disciplinas />} />

            <Route path="/perfil" element={<Perfil />} />

            {/* Página do Quiz */}
            <Route path="/quiz/:quizId" element={<Quiz />} />

          </Route>

        </Route>


        {/* Rota inexistente */}
        <Route
          path="*"
          element={<Navigate to="/" replace />}
        />

      </Routes>
    </BrowserRouter>
  );
}

export default App;
