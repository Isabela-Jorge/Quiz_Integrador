# Requisitos Funcionais — Quiz Master

## 1. Introdução

Os requisitos funcionais descrevem as funcionalidades e os serviços que o sistema Quiz Master deve disponibilizar aos seus usuários. Eles definem as ações que poderão ser realizadas na plataforma e os comportamentos esperados durante sua utilização.

O sistema tem como público-alvo os alunos, permitindo o acesso à plataforma, a realização de quizzes, o acompanhamento de resultados, a personalização do perfil e a visualização do ranking geral.

## 2. Requisitos Funcionais

### 2.1. Cadastro e autenticação

**RF01 – Cadastro de aluno:** O sistema deve permitir que o aluno realize seu cadastro utilizando as informações necessárias para criação de uma conta.

**RF02 – Login:** O sistema deve permitir que o aluno realize login utilizando suas credenciais de acesso.

**RF03 – Encerramento de sessão:** O sistema deve permitir que o aluno encerre sua sessão (logout).

### 2.2. Navegação e acesso às funcionalidades

**RF04 – Página inicial:** O sistema deve disponibilizar uma página inicial (Home) com acesso às principais funcionalidades da plataforma, além de apresentar um resumo do progresso e desempenho do aluno.

**RF05 – Navegação entre páginas:** O sistema deve disponibilizar um menu de navegação que permita ao aluno acessar as diferentes áreas da plataforma.

**RF06 – Seleção de disciplina:** O sistema deve permitir que o aluno visualize e selecione a disciplina na qual deseja realizar um quiz.

### 2.3. Realização dos quizzes

**RF07 – Iniciar quiz:** O sistema deve iniciar um quiz correspondente à disciplina selecionada.

**RF08 – Exibição das questões:** O sistema deve apresentar as questões e suas respectivas alternativas, correspondentes à disciplina selecionada.

**RF09 – Seleção de resposta:** O sistema deve permitir que o aluno selecione uma alternativa para cada questão.

**RF10 – Verificação da resposta:** O sistema deve verificar se a resposta selecionada pelo aluno está correta ou incorreta.

**RF11 – Controle de tempo:** O sistema deve controlar o tempo estipulado para responder cada questão.

**RF12 – Pontuação por dificuldade:** O sistema deve atribuir pontuações diferentes de acordo com o nível de dificuldade previamente definido para cada questão.

**RF13 – Avanço das questões:** O sistema deve permitir que o aluno avance para a próxima questão após responder à questão atual.

**RF14 – Finalização do quiz:** O sistema deve finalizar o quiz após a conclusão de todas as questões ou conforme as regras de tempo estabelecidas.

### 2.4. Resultados e pontuação

**RF15 – Cálculo da pontuação:** O sistema deve calcular a pontuação obtida pelo aluno ao finalizar o quiz, considerando os critérios de correção e dificuldade das questões.

**RF16 – Exibição do resultado:** O sistema deve apresentar ao aluno sua pontuação ao final do quiz.

**RF17 – Refazer quiz:** O sistema deve permitir que o aluno realize novamente um quiz, substituindo a pontuação da tentativa anterior pela pontuação da tentativa mais recente.

**RF18 – Registro de respostas:** O sistema deve registrar quais questões foram respondidas corretamente ou incorretamente pelo aluno, para controle dos resultados e cálculo da pontuação.

### 2.5. Perfil do aluno

**RF19 – Visualização do perfil:** O sistema deve permitir que o aluno visualize suas informações de perfil.

**RF20 – Edição do perfil:** O sistema deve permitir que o aluno atualize as informações de perfil disponibilizadas para edição.

**RF21 – Personalização de avatar:** O sistema deve permitir que o aluno selecione e altere seu avatar entre as opções disponíveis na plataforma.

### 2.6. Ranking

**RF22 – Ranking geral:** O sistema deve gerar e disponibilizar um ranking geral dos alunos, organizado de acordo com a pontuação total acumulada nos quizzes.

**RF23 – Visualização da posição:** O sistema deve permitir que o aluno visualize sua posição no ranking geral.

**RF24 – Visualização da pontuação acumulada:** O sistema deve permitir que o aluno consulte sua pontuação total acumulada nos quizzes realizados.

### 2.7. Progresso e desempenho

**RF25 – Acompanhamento do progresso:** O sistema deve permitir que o aluno acompanhe seu progresso na plataforma, considerando sua participação e evolução nos quizzes realizados.

**RF26 – Acompanhamento do desempenho:** O sistema deve apresentar informações que permitam ao aluno acompanhar seu desempenho nos quizzes, como resultados e pontuações obtidas.

**RF27 – Progresso por disciplina:** O sistema deve permitir que o aluno visualize informações sobre seu progresso e desempenho em cada disciplina.

## 3. Considerações

- O sistema terá o perfil de aluno como único perfil de usuário previsto no escopo atual.
- Não haverá funcionalidade de acompanhamento de desempenho de alunos por professores.
- Ao refazer um quiz, a pontuação anterior deverá ser substituída pela pontuação da tentativa mais recente.
- O ranking deverá considerar a pontuação vigente de cada quiz, sem somar novamente as tentativas anteriores.
- O sistema não disponibilizará uma funcionalidade de consulta ao histórico de tentativas anteriores.
- O registro das respostas será utilizado para o controle e processamento dos resultados, cálculo da pontuação e acompanhamento do progresso e desempenho do aluno.