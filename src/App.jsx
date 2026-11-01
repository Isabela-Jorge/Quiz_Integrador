import {
  BrowserRouter,
  Routes,
  Route,
  Navigate,
  Outlet,
} from "react-router-dom";

// Páginas
import Login from "./Pages/Login";
import Home from "./Pages/Home";
import Ranking from "./Pages/Ranking";
import Disciplinas from "./Pages/Disciplinas";
import Perfil from "./Pages/Perfil";

// Componentes
import Sidebar from "./componets/Sidebar";

// Layout das páginas internas
function LayoutPrincipal() {
  return (
    <div className="flex min-h-screen">
      {/* Sidebar fixa na estrutura */}
      <Sidebar />

      {/* Conteúdo das páginas */}
      <main className="flex-1 min-w-0">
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

        {/* Páginas internas */}
        <Route element={<LayoutPrincipal />}>
          <Route path="/home" element={<Home />} />
          <Route path="/ranking" element={<Ranking />} />
          <Route path="/disciplinas" element={<Disciplinas />} />
          <Route path="/perfil" element={<Perfil />} />
        </Route>

        {/* Rota inexistente */}
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;
