# Instalação do Quiz Integrador para a escola

Este guia explica como instalar o banco e conectar a aplicação para uma demonstração local.

A instalação foi testada no MySQL 8.4.13. A execução na máquina da escola ainda precisa ser realizada.

## 1. O que este instalador faz

O arquivo `01_instalar_escola.sql` cria um banco novo chamado `quiz_ds_escola`, contendo:

- 8 tabelas.
- 3 procedures da aplicação.
- 1 procedure responsável pela carga inicial.
- 2 triggers.
- 20 disciplinas e 20 quizzes.
- 1.200 questões e 4.800 alternativas.

Cada quiz possui 60 questões: 20 fáceis, 20 médias e 20 difíceis. Cada questão possui quatro alternativas, com uma correta.

O banco começa sem usuários, tentativas ou respostas. O primeiro aluno deve ser cadastrado pela aplicação.

O banco antigo `quiz_ds_db` permanece separado.

## 2. Pré-requisitos

Na máquina utilizada para executar o projeto:

- MySQL Server instalado e em execução.
- MySQL Workbench para executar e conferir os scripts.
- Node.js e npm compatíveis com as versões utilizadas pelo projeto.
- Código do backend e frontend com as alterações de integração.
- Acesso ao servidor MySQL com permissão para criar o banco, tabelas, procedures e triggers.

O Workbench é uma ferramenta de acesso: instalar somente o Workbench não instala o servidor MySQL.

Os testes desta instalação utilizaram MySQL 8.4.13. MariaDB não foi validado como substituto.

Antes da apresentação, instale as dependências e realize um ensaio completo na máquina que será utilizada.

## 3. Arquivos da instalação

| Arquivo | Finalidade |
| --- | --- |
| `01_instalar_escola.sql` | Cria a estrutura e carrega todo o conteúdo |
| `02_verificar_instalacao.sql` | Confere os dados e objetos instalados |
| `origem_conteudo.csv` | Identifica os 60 arquivos usados na consolidação |
| `README.md` | Instruções de instalação e teste |
| `SHA256SUMS.txt` | Assinaturas dos arquivos do pacote; atualizar após editar |

Utilize o instalador consolidado para este banco novo.

Não execute junto dele o `schema.sql`, os seeds antigos ou as migrações 01 e 02. Os campos `avatar` e `iniciada_em` já estão incluídos na estrutura inicial.

Os arquivos originais continuam no projeto como referência e para manutenção.

## 4. Conferir a conexão e o banco de destino

Abra a conexão no Workbench e execute:

```sql
SELECT VERSION();

SELECT SCHEMA_NAME
FROM information_schema.SCHEMATA
WHERE SCHEMA_NAME = 'quiz_ds_escola';
```

A segunda consulta deve retornar zero linhas.

Se retornar `quiz_ds_escola`, o banco já existe. Confira a instalação existente antes de continuar. O instalador não deve ser reaplicado em um banco já criado.

O pacote não apaga bancos nem faz limpeza automática.

## 5. Executar a instalação

1. Na conexão aberta do Workbench, acesse **File → Open SQL Script…**.
2. Abra `database/sql/instalacao/01_instalar_escola.sql`.
3. Confira se o arquivo abriu como código SQL.
4. Configure o Workbench para interromper a execução ao encontrar erros.
5. Sem selecionar trechos, execute o arquivo inteiro pelo primeiro botão de raio.
6. Aguarde a conclusão e confira o painel **Action Output**.

Execute todo o arquivo na mesma conexão. Ele contém comandos `DELIMITER` e não depende de caminhos externos ou comandos `SOURCE`.

Se aparecer um erro, interrompa e registre a mensagem. Não execute novamente o instalador sobre a instalação parcial.

A transação protege a carga de conteúdo, mas não desfaz automaticamente a criação do banco e das tabelas.

## 6. Verificar a instalação

O final do instalador já contém consultas de conferência.

Para repetir apenas a verificação, abra e execute:

```text
database/sql/instalacao/02_verificar_instalacao.sql
```

As contagens esperadas são:

| Item | Quantidade |
| --- | ---: |
| Disciplinas | 20 |
| Quizzes | 20 |
| Questões | 1.200 |
| Alternativas | 4.800 |
| Tabelas | 8 |
| Procedures da aplicação | 3 |
| Procedure instaladora | 1 |
| Triggers | 2 |

As consultas que procuram inconsistências devem retornar zero linhas.

Elas verificam:

- Um quiz por disciplina.
- 60 questões por quiz.
- 20 questões de cada dificuldade por quiz.
- Quatro alternativas e uma correta por questão.
- Tempo de 15 segundos e pontuação compatível com a dificuldade.
- Ausência de enunciados duplicados no mesmo quiz.

Confira também a presença dos campos:

- `usuario.avatar`.
- `tentativa_questao.iniciada_em`.

Não execute novamente `CALL instalar_conteudo_escola()`. Essa procedure é utilizada somente na carga inicial.

## 7. Configurar o backend

Abra o arquivo local `backend/.env`.

As variáveis da conexão são:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=SEU_USUARIO_MYSQL
DB_PASSWORD=SUA_SENHA_MYSQL
DB_NAME=quiz_ds_escola
```

Substitua usuário e senha pelos dados reais da conexão.

`localhost` é adequado quando o backend e o MySQL estão na mesma máquina. Se o MySQL estiver em outro computador, utilize o endereço desse servidor e confirme o acesso pela rede.

Mantenha também as demais configurações exigidas pelo backend, incluindo a configuração de autenticação JWT usada pelo projeto.

O arquivo `.env` é local e não deve ser publicado no Git.

Na raiz do projeto, instale as dependências:

```bash
cd backend
npm ci
```

Confira os comandos disponíveis:

```bash
npm run
```

Execute o script de inicialização definido no `backend/package.json`. Por exemplo, utilize `npm run dev` somente se o script `dev` estiver definido.

Mantenha esse terminal aberto e confira se o servidor inicia sem erros.

Sempre reinicie o backend após alterar o `.env`.

## 8. Configurar o frontend

Na pasta `frontend`, crie um arquivo `.env` usando `.env.example` como referência:

```env
VITE_API_URL=http://localhost:3000/api
```

Esse endereço pressupõe que a API está na porta 3000 da mesma máquina do navegador.

Se a API estiver em outro computador ou porta, ajuste a URL, incluindo `/api`. Nesse caso, `localhost` apontaria para a máquina do navegador, não para o servidor remoto.

Variáveis `VITE_*` são públicas. Não coloque senhas ou segredos nelas.

Abra outro terminal, entre na pasta do frontend e execute:

```bash
cd frontend
npm ci
npm run dev
```

Abra o endereço exibido pelo Vite no terminal. Mantenha o backend e o frontend em execução.

Reinicie o Vite após alterar o `.env`. Ao gerar um build de produção, configure a variável antes da compilação.

### Alternativa para o ambiente Windows já testado

Se `npm run dev` falhar porque o processo não encontra `node`, mas `node -v` funcionar, o Vite pode ser iniciado diretamente:

```bash
node node_modules/vite/bin/vite.js
```

Para conferir o build:

```bash
node node_modules/vite/bin/vite.js build
```

Esses comandos devem ser executados dentro da pasta `frontend`.

## 9. Testar a aplicação com o banco novo

Se o navegador ainda estiver com uma sessão do banco anterior, saia da aplicação. Para um ensaio separado, utilize uma janela anônima.

Depois:

1. Cadastre um aluno novo.
2. Faça login.
3. Abra a Home e a lista de disciplinas.
4. Confira as 60 questões disponíveis por disciplina.
5. Inicie um quiz e responda às 10 questões sorteadas.
6. Confira o resultado, a Home e o ranking.
7. Altere nome e avatar no perfil, salve e atualize a página.
8. Refaça um quiz, confirmando a substituição da pontuação.
9. Teste atualizar com F5 e retomar pelas disciplinas.
10. Clique em Sair e tente acessar `/perfil` diretamente: deve voltar ao login.

Os usuários e as pontuações do banco antigo não são transferidos.

Os IDs do banco novo podem ser diferentes. Use os dados retornados pela API e a consulta de `materiaId` e `quizId` presente na verificação. Não fixe os IDs antigos dos testes.

## 10. Problemas comuns

| Problema | O que conferir |
| --- | --- |
| “The file is not a Workbench document” | Abrir por **File → Open SQL Script…** |
| Banco já existe | Conferir a instalação existente; não reaplicar o instalador |
| Acesso negado ao MySQL | Usuário, senha, host e permissões |
| Backend inicia, mas cadastro falha | Erro do terminal e configuração `DB_NAME` |
| “Failed to fetch” no navegador | Backend em execução, URL da API e DevTools fora do modo Offline |
| Usuário antigo não consegue entrar | Cadastrar um aluno no banco novo |
| Alteração no `.env` não surtiu efeito | Reiniciar o processo correspondente |
| Erro durante a carga | Registrar a primeira mensagem e não repetir sobre a instalação parcial |

## 11. Como os dados foram consolidados

A estrutura utiliza as oito tabelas originais, incorporando:

- `avatar VARCHAR(50) NULL` em `usuario`.
- `iniciada_em DATETIME(3) NULL` em `tentativa_questao`.

As três procedures e os dois triggers foram preservados, retirando referências ao banco antigo e comandos de substituição dos objetos.

As alternativas não dependem dos IDs antigos. Cada questão é inserida individualmente, e `LAST_INSERT_ID()` identifica o registro ao qual suas quatro alternativas pertencem.

As referências fixas às disciplinas de TCC foram substituídas por consultas por nome e módulo.

Os textos, alternativas, gabaritos, dificuldades, pontos e tempos foram preservados. As consultas auxiliares e os testes antigos não são executados na carga.

A carga utiliza transação com `ROLLBACK` e `RESIGNAL` em caso de erro e exige tabelas vazias.

## 12. Validação realizada

A instalação foi executada em um banco novo `quiz_ds_escola`, no MySQL 8.4.13.

Conferências confirmadas:

- 20 disciplinas, 20 quizzes, 1.200 questões e 4.800 alternativas.
- Todas as questões com quatro alternativas e uma correta.
- 8 tabelas, 3 procedures da aplicação, 1 procedure instaladora e 2 triggers.

O backend foi configurado com `DB_NAME=quiz_ds_escola`.

Cadastro, login e conclusão de quiz foram testados na aplicação. O aluno **Teste Banco** apareceu no ranking com **5 pontos**.

Antes da execução no MySQL, também foram verificadas as cargas por disciplina e dificuldade e simulados os vínculos com IDs diferentes dos originais.

### Próxima validação

Repetir a instalação e o ensaio funcional na máquina da escola, utilizando as versões de código que serão apresentadas ao professor.