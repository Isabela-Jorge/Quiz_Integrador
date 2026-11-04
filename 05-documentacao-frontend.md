# Documentação do Front-end — Quiz Master

## 1. Introdução

O front-end do Quiz Master é responsável pela interface visual e pela interação dos alunos com a plataforma. É por meio dele que os usuários acessam suas contas, navegam pelas disciplinas, realizam quizzes, acompanham seus resultados, personalizam seus perfis e visualizam o ranking geral.

A aplicação foi desenvolvida utilizando React, com organização baseada em componentes e páginas, buscando facilitar a manutenção, reutilização de código e evolução do sistema.

## 2. Tecnologias utilizadas

As principais tecnologias utilizadas no desenvolvimento do front-end são:

- **React:** biblioteca JavaScript utilizada para construir a interface da aplicação por meio de componentes.
- **JavaScript:** linguagem utilizada para implementar a lógica e as funcionalidades da interface.
- **Tailwind CSS:** ferramenta utilizada para estilização dos elementos e construção dos layouts.
- **React Router:** biblioteca utilizada para organizar a navegação entre as páginas.
- **Lucide React:** biblioteca de ícones utilizada nos elementos visuais da aplicação.

## 3. Estrutura de pastas e arquivos

O front-end está organizado dentro da pasta `src`, que concentra os principais arquivos da aplicação.

```text
src/
├── assets/
│   ├── avatares/
│   └── Einteins/
│
├── componets/
│   ├── responsive/
│   │   ├── ResponsiveLogin.jsx
│   │   ├── ResponsiveHome.jsx
│   │   ├── ResponsiveDisciplinas.jsx
│   │   ├── ResponsivePerfil.jsx
│   │   └── ResponsiveRanking.jsx
│   │
│   └── Sidebar.jsx
│
├── Pages/
│   ├── Disciplinas.jsx
│   ├── Home.jsx
│   ├── Login.jsx
│   ├── Perfil.jsx
│   └── Ranking.jsx
│
├── App.css
├── App.jsx
├── index.css
└── main.jsx
```

### 3.1. Pasta assets

Armazena os recursos visuais utilizados na aplicação.

- **avatares:** contém as imagens disponibilizadas para personalização do perfil dos alunos.
- **Einteins:** contém imagens e elementos visuais relacionados ao personagem Einstein, utilizados na interface do sistema.

### 3.2. Pasta componets

Armazena os componentes reutilizáveis da aplicação, que podem ser utilizados em diferentes páginas.

- **Sidebar.jsx:** componente responsável pelo menu lateral de navegação entre as principais áreas da plataforma.
- **responsive/:** pasta destinada aos componentes responsáveis pela responsividade das telas do sistema, permitindo a adaptação da interface a diferentes tamanhos de dispositivos, como computadores, tablets e celulares.
  - **ResponsiveLogin.jsx:** componente responsável pela adaptação responsiva da tela de login e cadastro.
  - **ResponsiveHome.jsx:** componente responsável pela adaptação responsiva da página inicial (Home).
  - **ResponsiveDisciplinas.jsx:** componente responsável pela adaptação responsiva da página de disciplinas.
  - **ResponsivePerfil.jsx:** componente responsável pela adaptação responsiva da página de perfil do aluno.
  - **ResponsiveRanking.jsx:** componente responsável pela adaptação responsiva da página de ranking.

### 3.3. Pasta Pages

Armazena os arquivos correspondentes às páginas principais do sistema.

- **Disciplinas.jsx:** página destinada à visualização e seleção das disciplinas disponíveis.
- **Home.jsx:** página inicial da plataforma, responsável por apresentar o acesso às principais funcionalidades.
- **Login.jsx:** página relacionada à autenticação do aluno.
- **Perfil.jsx:** página destinada à visualização e personalização das informações do perfil do aluno.
- **Ranking.jsx:** página responsável por apresentar o ranking geral dos alunos.

### 3.4. Arquivos principais

- **App.jsx:** arquivo responsável pela organização principal da aplicação e pela composição das páginas.
- **App.css:** arquivo destinado às regras de estilização específicas da aplicação.
- **index.css:** arquivo de estilos globais.
- **main.jsx:** ponto de entrada da aplicação React, responsável por inicializar a renderização do sistema.

## 4. Organização do projeto

A organização do front-end busca separar as responsabilidades de cada parte da aplicação:

- As páginas concentram as interfaces de cada funcionalidade.
- Os componentes permitem reutilizar elementos em diferentes partes do sistema.
- A pasta de recursos visuais centraliza imagens utilizadas na interface.
- Os arquivos principais organizam a inicialização, estrutura e estilização geral da aplicação.