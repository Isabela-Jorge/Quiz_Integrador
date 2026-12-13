# 🎓 Quiz Integrador

Sistema web de perguntas e respostas desenvolvido como projeto integrador do curso Técnico em Desenvolvimento de Sistemas da **ETEC Albert Einstein**.

**Projeto concluído e apresentado em 26 de novembro de 2026.**

## 📌 Sobre o projeto

O Quiz Integrador permite que os alunos revisem conteúdos do curso por meio de quizzes organizados por disciplina, com questões sorteadas, tempo controlado e acompanhamento dos resultados.

O desenvolvimento reuniu as equipes de **Frontend, Backend, Banco de Dados, Testes e Documentação**, aplicando os conhecimentos adquiridos durante o curso em uma aplicação integrada.

## 🌐 Aplicação publicada

**Acesse:** [quizmaster-etec.netlify.app](https://quizmaster-etec.netlify.app)

O frontend foi publicado no Netlify. A API e o banco de dados foram hospedados em um servidor Linux.

> A disponibilidade da aplicação depende da manutenção dos serviços de hospedagem e do servidor.

## 🎯 Objetivo

Oferecer uma ferramenta de revisão de conteúdos e demonstrar, na prática, a integração entre interface web, API REST e banco de dados relacional.

## ✅ Funcionalidades entregues

- Cadastro e autenticação de usuários.
- Acesso a rotas protegidas por token.
- Recuperação de senha por e-mail.
- Listagem de disciplinas e quizzes.
- Sorteio de 10 questões por tentativa.
- Limite de **30 segundos por questão**.
- Validação das alternativas enviadas.
- Bloqueio de respostas duplicadas na mesma tentativa.
- Retomada da tentativa com preservação do tempo restante.
- Registro de respostas, acertos e pontuação.
- Exibição de resultados e ranking por quiz.
- Perfil do usuário.
- Interface adaptada para computadores e dispositivos móveis.

## 🛠️ Tecnologias utilizadas

| Área | Tecnologias |
| --- | --- |
| Frontend | React, Vite, JavaScript, HTML e Tailwind CSS |
| Navegação | React Router |
| Backend | Node.js e Express |
| Banco de dados | MySQL |
| Acesso ao banco | mysql2 |
| Autenticação | JSON Web Token e bcryptjs |
| Envio de e-mails | Nodemailer |
| Configuração de ambiente | dotenv |
| Controle de versão | Git e GitHub |
| Publicação do frontend | Netlify |
| Servidor da API e do banco | Linux Ubuntu |

## ⚙️ Organização do backend

O backend foi organizado em camadas:

- **Routes:** definem os endpoints da API e encaminham as requisições.
- **Controllers:** recebem os dados, validam as entradas e coordenam as respostas.
- **Models:** executam consultas ao MySQL e implementam as regras de persistência e do quiz.
- **Middlewares:** verificam autenticação e outras condições antes do processamento.
- **Config:** reúne as configurações de conexão com o banco e envio de e-mails.

A API conecta a interface aos dados de usuários, disciplinas, questões, tentativas, respostas e ranking.

## 🗄️ Banco de dados

O MySQL armazena os dados da aplicação por meio das seguintes tabelas principais:

| Tabela | Finalidade |
| --- | --- |
| `usuario` | Dados de cadastro e autenticação |
| `disciplina` | Disciplinas disponíveis |
| `quiz` | Quizzes associados às disciplinas |
| `questao` | Enunciados, dificuldade, pontuação e tempo limite |
| `alternativa` | Alternativas de cada questão |
| `tentativa` | Execuções dos quizzes pelos usuários |
| `tentativa_questao` | Questões sorteadas e sua ordem em cada tentativa |
| `resposta_aluno` | Respostas registradas durante o quiz |
| `recuperacao_senha` | Controle dos tokens de recuperação de senha |

O projeto inclui scripts de instalação, consultas, procedures, triggers e migrações, além de materiais de modelagem e documentação.

O ranking é obtido a partir dos dados das tentativas, sem uma tabela exclusiva para armazená-lo.

## 🌿 Organização do repositório

Os arquivos foram organizados em branches por área de trabalho:

| Branch | Conteúdo |
| --- | --- |
| `main` | Integrações aprovadas e apresentação do projeto |
| `Front-end` | Interface web em React |
| `Back-end` | API e regras de negócio |
| `Database` | Scripts e materiais do banco de dados |
| `Testes` | Materiais de testes |
| `Documentação` | Documentação do projeto |

Na branch `main`, os diretórios disponíveis são:

- [`backend/`](./backend): código da API.
- [`database/`](./database): scripts SQL, modelagem e documentação do banco.

O código da interface está disponível na branch [Front-end](https://github.com/Isabela-Jorge/Quiz_Integrador/tree/Front-end).

Durante o desenvolvimento, as alterações foram organizadas em branches de funcionalidades e encaminhadas para revisão por meio de **Pull Requests**.

## 🧪 Validação

Foram realizados testes manuais da API e da aplicação integrada, incluindo:

- Cadastro e login.
- Acesso com e sem token de autenticação.
- Recuperação e redefinição de senha.
- Sorteio e apresentação das questões.
- Registro de respostas e bloqueio de duplicidade.
- Expiração do tempo por questão.
- Aceitação de respostas após 15 segundos e antes do novo limite de 30 segundos.
- Retomada de tentativas sem reiniciar a contagem.
- Finalização do quiz e exibição dos resultados.
- Consulta ao ranking.
- Navegação em diferentes tamanhos de tela.

## 🔐 Cuidados de segurança

- Senhas armazenadas como hash.
- Autenticação com tokens JWT.
- Verificação de sessão nas rotas protegidas.
- Tokens de recuperação com validade e uso único.
- Invalidação de sessões anteriores após redefinição de senha.
- Limitação de requisições em endpoints.
- Credenciais configuradas por variáveis de ambiente.
- Backups do banco de dados no servidor.

> Arquivos `.env`, senhas e demais credenciais não devem ser publicados no repositório.

## 👥 Trabalho em equipe

O projeto foi desenvolvido de forma colaborativa, com responsabilidades distribuídas entre:

- **Frontend:** interface, navegação e integração com a API.
- **Backend:** endpoints, autenticação e regras de negócio.
- **Banco de Dados:** modelagem, scripts SQL e integridade dos dados.
- **Testes:** verificação dos fluxos e das regras do sistema.
- **Documentação:** registros e materiais de apoio.

O histórico de commits e Pull Requests registra as contribuições realizadas durante o desenvolvimento.

## 📅 Entrega

O Quiz Integrador foi concluído e apresentado aos professores em **26 de novembro de 2026**, com a aplicação publicada e o fluxo de cadastro, autenticação, realização do quiz e consulta de resultados funcionando.

Sugestões de melhoria na interface foram registradas pela equipe para possíveis atualizações.

---

Projeto acadêmico desenvolvido no curso Técnico em Desenvolvimento de Sistemas da ETEC Albert Einstein.
