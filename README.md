# 🚗 FleetCare — Gestão Inteligente e Registro de Manutenção de Frotas

Bem-vindo ao repositório oficial do **FleetCare** (`W3Labs-FleetCare`)! 

O **FleetCare** é um aplicativo desktop desenvolvido para tornar o controle de frota, leitura de odômetro e acompanhamento de manutenção preventiva uma tarefa simples, rápida e visual. Sem burocracias desnecessárias, ele resolve a dor real de quem precisa saber exatamente a quilometragem atual dos veículos e ser avisado imediatamente quando uma revisão vence.

Este projeto foi arquitetado seguindo os princípios da **Clean Architecture (Arquitetura Limpa)** e **DDD (Domain-Driven Design)** aplicados ao ecossistema Delphi moderno, garantindo que o código seja fácil de ler, testar e evoluir.

> **Nota Importante sobre Ambiente e Integração:**
> * **IDE Oficial:** Este projeto é compilado e executado diretamente no **Embarcadero Delphi 10.3 Ou Superior** (sem necessidade de componentes de terceiros pagos ou complexos).
> * **Integração Externa Única:** Para consulta de dados e valores de referência de veículos a partir do Código FIPE, o sistema consome **exclusivamente a API pública da Tabela FIPE fornecida pela BrasilAPI** (`https://brasilapi.com.br/api/fipe/...`). Nenhuma outra API externa é utilizada.

---

## 📋 Índice

1. [Visão Geral e Funcionalidades Reais](#-visão-geral-e-funcionalidades-reais)
2. [Como Usar o Sistema na Prática (Fluxo de Telas)](#-como-usar-o-sistema-na-prática-fluxo-de-telas)
3. [Pré-requisitos do Ambiente](#-pré-requisitos-do-ambiente)
4. [Como Abrir, Compilar e Executar no Embarcadero Delphi 13](#-como-abrir-compilar-e-executar-no-embarcadero-delphi-13)
5. [Guia Prático de Debug (Depuração)](#-guia-prático-de-debug-depuração)
6. [A Integração com a BrasilAPI (Tabela FIPE)](#-a-integração-com-a-brasilapi-tabela-fipe)
7. [Anatomia do Projeto: Explicação Pasta por Pasta e Arquivo por Arquivo](#-anatomia-do-projeto-explicação-pasta-por-pasta-e-arquivo-por-arquivo)
8. [Banco de Dados (SQLite)](#-banco-de-dados-sqlite)
9. [Solução de Problemas Comuns (Troubleshooting)](#-solução-de-problemas-comuns-troubleshooting)

---

## 🎯 Visão Geral e Funcionalidades Reais

Embora seja uma aplicação leve e direta ao ponto, o FleetCare foi estruturado com rigor técnico e regras de negócio claras:

* **Painel Principal de Gestão de Frota (`FleetCare - Gestão de Frota`):** Grade visual completa exibindo **Placa**, **Veículo (Marca/Modelo/Ano)**, **Código FIPE**, **Valor FIPE**, **Odômetro Atual** e **Status Manutenção**.
* **Destaque Visual de Alerta (Manutenção Vencida):** Veículos que atingem ou ultrapassam o limite de quilometragem/prazo do plano de manutenção têm toda a sua linha destacada automaticamente em **vermelho negrito** com o status `Manutenção vencida`, enquanto veículos regulares permanecem com status `Em dia`.
* **Cadastro de Veículos com Consulta FIPE:** Permite informar a placa, consultar o veículo diretamente pelo **Código FIPE** (ex: `001004-9`) via BrasilAPI ou preencher manualmente Marca, Modelo, Ano Modelo e Quilometragem Atual.
* **Plano Padrão de Troca de Óleo Automático:** Durante o cadastro, o sistema já oferece a opção marcada por padrão: *"Criar plano padrão de troca de óleo (10.000 km / 180 dias)"*, automatizando o controle preventivo desde o primeiro dia do veículo na frota.
* **Registro Rápido de Odômetro:** Com um clique em **Registrar Odômetro**, você atualiza a quilometragem do veículo selecionado. O sistema avalia imediatamente as regras de manutenção e dispara um alerta na tela (`"Leitura registrada! Atenção: este veículo possui manutenção vencida."`) caso o limite tenha sido atingido.
* **Persistência Desacoplada:** Suporte nativo para banco de dados local **SQLite** (`fleetcare.db`) com criação automática de tabelas, além de repositório em memória para testes rápidos.

---

## 🖥️ Como Usar o Sistema na Prática (Fluxo de Telas)

Para entender o comportamento esperado do aplicativo após compilar, veja como as três janelas principais interagem:

### 1. Tela Principal (`FleetCare - Gestão de Frota`)
Ao abrir o sistema, você encontra três botões de ação no topo:
* **`Novo Veículo`**: Abre o modal de cadastro de automóvel.
* **`Registrar Odômetro`**: Abre uma caixa de diálogo rápida (*"Informe a nova quilometragem (km):"*) para o veículo atualmente selecionado na grade.
* **`Atualizar`**: Recarrega os dados e reavalia os status diretamente do banco `fleetcare.db`.

![Tela Principal - FleetCare Gestão de Frota](assets/Captura%20de%20tela%202026-12-08%20234431.png)

### 2. Modal `Cadastrar Veículo`
* Informe a **Placa** no campo superior.
* Digite o **Código FIPE** (ex: `001004-9`) e clique em **`Consultar FIPE`**. O indicador inferior (`FIPE: Não consultada`) será atualizado assim que a BrasilAPI responder.
* Preencha ou confira **Marca**, **Modelo**, **Ano Modelo** e **Quilometragem Atual (km)**.
* Mantenha marcada a caixa **`Criar plano padrão de troca de óleo (10.000 km / 180 dias)`** se desejar que o sistema controle automaticamente a próxima revisão a partir da quilometragem inicial informada, e clique em **`Salvar`**.

![Modal Cadastrar Veículo](assets/Captura%20de%20tela%202026-12-08%20234441.png)

### 3. Lançamento de Odômetro e Alerta Preventivo
* Selecione um veículo na grade e clique em **`Registrar Odômetro`**.
* Digite a nova quilometragem (por exemplo, `70000` km) e clique em **`OK`**.

![Modal Registrar Odômetro](assets/Captura%20de%20tela%202026-12-08%20234507.png)

* Caso essa nova leitura ultrapasse a meta configurada no plano de manutenção do veículo, o sistema exibirá a janela de aviso:
  > *"Leitura registrada! Atenção: este veículo possui manutenção vencida."*

![Alerta de Manutenção Vencida](assets/Captura%20de%20tela%202026-12-08%20234530.png)

* Ao fechar o aviso, a grade principal atualizará o odômetro do veículo e pintará a linha inteira em **vermelho** com o status **`Manutenção vencida`**.

---

## 🛠️ Pré-requisitos do Ambiente

Para rodar o FleetCare sem dor de cabeça, certifique-se de ter:

1. **Sistema Operacional:** Windows 10 ou Windows 11 (64-bit).
2. **IDE:** **Embarcadero Delphi 13** instalado (com suporte a compilação Win32/Win64 e componentes padrão **FireDAC** e **REST Client / System.Net.HttpClient**).
3. **Acesso à Internet:** Necessário apenas no momento em que você clicar no botão **`Consultar FIPE`** dentro do cadastro de veículos. Todo o restante (cadastro manual, lançamento de odômetro e alertas de manutenção) funciona 100% offline.
4. **DLL do SQLite (`sqlite3.dll`):** O FireDAC utiliza o driver nativo do SQLite. Normalmente o próprio Windows ou a pasta do Delphi já possui essa DLL, mas caso execute o `.exe` fora da IDE em uma máquina limpa, mantenha a `sqlite3.dll` (mesma arquitetura do executável: 32 ou 64 bits) na raiz ao lado do `FleetCare.exe`.

---

## 🚀 Como Abrir, Compilar e Executar no Embarcadero Delphi 13

Esqueça scripts complicados de linha de comando. Todo o ciclo de vida do FleetCare foi pensado para funcionar nativamente dentro da IDE da Embarcadero. Siga o passo a passo rigoroso abaixo:

### Passo 1: Abrindo o Projeto
1. Abra o **Embarcadero Delphi 13**.
2. No menu superior, clique em **`File` > `Open Project...`** (ou pressione `Ctrl + F11`).
3. Navegue até a pasta raiz do projeto (`W3Labs-FleetCare`).
4. Selecione o arquivo **`FleetCare.dproj`** (ou `FleetCare.dpr`) e clique em **Abrir**.
5. Observe no painel direito (**Project Manager**) que toda a árvore de arquivos será carregada.

### Passo 2: Conferindo a Configuração de Build (Target e Platform)
Antes de compilar, verifique no **Project Manager** (canto superior direito):
1. Expanda **`Build Configurations`**:
   * Escolha **`Debug`** se você está desenvolvendo ou quer inspecionar o código passo a passo.
   * Escolha **`Release`** se você quer gerar o executável final otimizado para uso em produção.
2. Expanda **`Target Platforms`**:
   * Selecione **`Windows 32-bit`** (padrão mais compatível com qualquer `sqlite3.dll`) ou **`Windows 64-bit`**.

### Passo 3: Compilando (Compile vs. Build)
* **Compilação Incremental (`Ctrl + F9`):** Clique em **`Project` > `Compile FleetCare`**. O Delphi compilará apenas as units (`.pas`) que sofreram alterações recentes, gerando os respectivos arquivos `.dcu`.
* **Reconstrução Completa (`Shift + F9`):** Clique em **`Project` > `Build FleetCare`**. Recomendado sempre que você baixar alterações novas do repositório. Isso força o Delphi a recompilar todas as camadas (`Domain`, `Application`, `Infrastructure` e `Presentation`) do zero e gerar um `FleetCare.exe` limpo.

### Passo 4: Executando a Aplicação
* Pressione **`F9`** (ou clique no ícone verde de *Play* **Run** na barra superior) para compilar e rodar o sistema acoplado ao depurador.
* Se quiser rodar o sistema sem o depurador da IDE (mais rápido para testes visuais), pressione **`Ctrl + Shift + F9`** (**Run Without Debugging**) ou dê um duplo clique diretamente no arquivo **`FleetCare.exe`** gerado na raiz do projeto.

---

## 🐞 Guia Prático de Debug (Depuração)

Como o FleetCare é dividido em camadas bem definidas, saber onde colocar seus *Breakpoints* economiza muito tempo durante a manutenção do código:

1. **Ative o modo Debug:** No *Project Manager*, dê um duplo clique em **`Debug`** dentro de *Build Configurations* (ele ficará em negrito).
2. **Marcando Breakpoints:** Clique na margem esquerda do editor de código (ao lado do número da linha) ou pressione **`F5`** na linha desejada. Uma bolinha vermelha aparecerá.
   * *Para depurar o botão `Consultar FIPE`:* Coloque um breakpoint em `src/Infrastructure/External/FleetCare.Infra.External.BrasilApiFipe.pas`.
   * *Para depurar o cálculo de `Manutenção vencida` ao lançar odômetro:* Coloque um breakpoint em `src/Domain/Entities/FleetCare.Domain.Entities.pas` ou `src/Domain/Services/FleetCare.Domain.Services.pas`.
   * *Para depurar gravação no SQLite:* Coloque um breakpoint em `src/Infrastructure/Repositories/FleetCare.Infra.Repositories.SQLite.pas`.
3. **Iniciando a Depuração:** Pressione **`F9`**. Quando o fluxo do programa atingir a linha marcada, o Delphi pausará a execução e destacará a linha em azul.
4. **Teclas Essenciais de Navegação no Delphi 13:**
   * **`F8` (Step Over):** Executa a linha atual e avança para a próxima linha *sem* entrar dentro de funções/métodos chamados.
   * **`F7` (Trace Into):** Entra *dentro* do método ou função que está sendo chamado na linha atual (excelente para sair do clique do botão no `Form` e entrar no `UseCase`).
   * **`Shift + F8` (Run Until Return):** Sai do método atual e volta para quem o chamou.
   * **`Ctrl + F7` (Evaluate/Modify):** Com o cursor sobre uma variável (ou selecionando uma expressão), abra esta janela para ver o valor exato em memória ou até alterá-lo em tempo real durante o teste.
   * **`Ctrl + F2` (Program Reset):** Encerra imediatamente a execução do sistema caso você queira abortar o teste.

---

## 🌐 A Integração com a BrasilAPI (Tabela FIPE)

Para manter o projeto enxuto, gratuito e livre de chaves de API (*API Keys*) ou tokens pagos, o FleetCare utiliza **exclusivamente** a API pública da Tabela FIPE disponibilizada pela **BrasilAPI**.

* **Onde fica o código?** Toda a comunicação HTTP e o *parse* (leitura) do JSON retornado pela API estão isolados na unit `src/Infrastructure/External/FleetCare.Infra.External.BrasilApiFipe.pas`.
* **Como funciona na tela:** No modal `Cadastrar Veículo`, o usuário preenche o campo **Código FIPE** (no formato padrão `001004-9`) e aciona **`Consultar FIPE`**. A camada de apresentação chama o caso de uso correspondente, que aciona a BrasilAPI via requisição `GET` e preenche automaticamente os dados retornados (Marca, Modelo, Ano e Valor FIPE).
* **Por que esse isolamento é importante?** Se a BrasilAPI alterar qualquer estrutura no JSON de resposta no futuro, você não precisa mexer nas telas VCL nem nas regras de cálculo de odômetro — basta ajustar exclusivamente o arquivo `BrasilApiFipe.pas`.

---

## 📂 Anatomia do Projeto: Explicação Pasta por Pasta e Arquivo por Arquivo

Abaixo está o mapeamento completo de toda a estrutura de diretórios do `W3Labs-FleetCare` para que você saiba exatamente onde encontrar cada pedaço do sistema:

### 📁 Raiz do Projeto (`W3Labs-FleetCare/`)
* **`FleetCare.dpr`**: É o arquivo principal do programa Delphi (*Delphi Project*). Ele contém o bloco `begin ... end.` inicial, gerencia as referências de todas as units do projeto, inicializa a aplicação (`Application.Initialize`) e cria o formulário principal.
* **`FleetCare.dproj`**: Arquivo XML de configuração do projeto para o Embarcadero Delphi 13. Guarda opções de compilação, caminhos de busca (*Search Path*), definições de Debug/Release e plataformas alvo.
* **`FleetCare.dproj.local`**: Configurações locais específicas da sua máquina/usuário na IDE (não deve ser versionado no Git se estiver trabalhando em equipe).
* **`FleetCare.res`**: Arquivo binário de recursos do Windows (contém o ícone do aplicativo, informações de versão, manifesto, etc.).
* **`FleetCare.otares`**: Arquivo auxiliar de metadados/recursos gerado automaticamente pela IDE da Embarcadero.
* **`FleetCare.exe`**: O executável final compilado do sistema.
* **`fleetcare.db`**: O arquivo físico do banco de dados **SQLite** onde ficam salvos todos os veículos, planos de troca de óleo e leituras de odômetro.
* **`.vscode/` (`settings.json`, `tasks.json`)**: Configurações auxiliares caso você utilize o Visual Studio Code apenas para leitura rápida de texto, revisão de Markdown ou automações de tarefas paralelas.
* **`__history/` e `__recovery/`**: Pastas geradas automaticamente pelo Delphi para backup local de versões anteriores dos arquivos editados e recuperação em caso de queda de energia. *(Nota: arquivos `.~1~` dentro de `__history` são backups automáticos da IDE).*

---

### 📁 `src/` (Código-Fonte Principal)
Todo o coração do sistema vive aqui dentro, dividido em **4 camadas arquiteturais**:

#### 1. `src/Domain/` (O Coração e as Regras de Negócio)
Esta camada não sabe o que é banco de dados, não sabe o que é tela VCL e não sabe o que é BrasilAPI. Ela contém apenas Delphi puro com as regras fundamentais do negócio:
* **`Entities/FleetCare.Domain.Entities.pas`**: Define as entidades principais do sistema (como `TVeiculo`, planos de manutenção/troca de óleo e leituras de odômetro), suas propriedades, validações de quilometragem e a regra que determina se o status está `Em dia` ou `Manutenção vencida`.
* **`ValueObjects/FleetCare.Domain.ValueObjects.pas`**: Contém objetos de valor imutáveis que garantem integridade de dados (ex: formatação/validação de Placa no padrão antigo `AFK-9466` ou Mercosul `SFB-0C91`, Código FIPE `001004-9`, Valores Monetários e Quilometragem).
* **`Repositories/FleetCare.Domain.Repositories.pas`**: Define apenas as **Interfaces** (contratos, ex: `IVeiculoRepository`). Diz *o que* deve ser salvo ou buscado, sem dizer *como* será feito. *(Nota: a subpasta `SQLite/` dentro de Repositories serve apenas de organização estrutural).*
* **`Services/FleetCare.Domain.Services.pas`**: Contém serviços de domínio — regras de negócio complexas que envolvem cálculos de vencimento da frota (como a regra padrão de 10.000 km / 180 dias) que não pertencem a uma única classe isolada.

#### 2. `src/Application/` (Orquestração e Casos de Uso)
Faz a ponte entre o que o usuário pede na tela e o que o Domínio executa:
* **`DTOs/FleetCare.Application.DTOs.pas`**: *Data Transfer Objects*. São estruturas simples usadas para transportar dados entre a tela e os casos de uso (como os dados preenchidos no cadastro de veículo ou os itens listados na grade principal).
* **`UseCases/FleetCare.Application.UseCases.pas`**: Implementa as ações reais do sistema: *Cadastrar Veículo (com ou sem plano padrão de troca de óleo)*, *Consultar FIPE via BrasilAPI*, *Registrar Nova Leitura de Odômetro* e *Listar Veículos da Frota*.

#### 3. `src/Infrastructure/` (O Mundo Externo: Banco de Dados e APIs)
Aqui fica tudo que depende de tecnologia externa (FireDAC, SQLite, HTTP, JSON):
* **`External/FleetCare.Infra.External.BrasilApiFipe.pas`**: Implementação responsável por fazer as requisições HTTP para a **BrasilAPI** a partir do Código FIPE informado, tratar possíveis falhas de rede/timeout e converter o JSON retornado.
* **`Persistence/FleetCare.Infra.Persistence.Conexao.pas`**: Gerencia a conexão com o banco de dados via FireDAC (`TFDConnection`), apontando para o arquivo `fleetcare.db` na raiz e configurando os parâmetros do driver SQLite.
* **`Persistence/FleetCare.Infra.Persistence.SchemaBuilder.pas`**: Ao iniciar o sistema, esta unit verifica se as tabelas existem no `fleetcare.db` e executa os comandos `CREATE TABLE IF NOT EXISTS` automaticamente. Você não precisa rodar scripts SQL manuais para criar o banco.
* **`Repositories/FleetCare.Infra.Repositories.SQLite.pas`**: Implementação concreta das interfaces definidas no Domínio utilizando SQL e FireDAC para gravar e consultar dados reais no `fleetcare.db`.
* **`Repositories/FleetCare.Infra.Repositories.Memory.pas`**: Implementação alternativa em memória (usando `TList` / `TDictionary`). Extremamente útil para rodar testes unitários ultrarrápidos ou testar a interface sem sujar o banco de dados real.

#### 4. `src/Presentation/` (Interface Gráfica VCL)
Tudo que o usuário enxerga e interage na tela:
* **`Controllers/`**: Pasta reservada para controladores de tela, responsáveis por capturar eventos dos formulários e repassar para os *UseCases*, mantendo os arquivos `.pas` dos formulários limpos de regras de negócio.
* **`Forms/FleetCare.Presentation.Forms.Principal.pas` (e `.dfm`)**: A janela `FleetCare - Gestão de Frota`. Controla os botões **Novo Veículo**, **Registrar Odômetro** e **Atualizar**, além de desenhar a grade e aplicar a formatação condicional em **vermelho** quando o veículo está com `Manutenção vencida`.
* **`Forms/FleetCare.Presentation.Forms.CadastroVeiculo.pas` (e `.dfm`)**: A janela modal `Cadastrar Veículo`, contendo os campos de Placa, Código FIPE + botão `Consultar FIPE`, Marca, Modelo, Ano Modelo, Quilometragem Atual e o checkbox `Criar plano padrão de troca de óleo (10.000 km / 180 dias)`.

---

### 📁 `tests/` (Testes Automatizados)
* **`tests/Domain/FleetCare.Tests.Domain.pas`**: Unit dedicada a testar as regras de negócio, entidades e *Value Objects* da camada de Domínio, garantindo que o cálculo de vencimento de manutenção e validações de placa/odômetro funcionem perfeitamente.

---

## 🗄️ Banco de Dados (SQLite)

O FleetCare foi projetado sob a filosofia *Zero-Config* (configuração zero):
1. Na primeira vez que você compilar e executar o `FleetCare.exe`, a classe presente em `FleetCare.Infra.Persistence.SchemaBuilder.pas` entrará em ação.
2. Caso o arquivo **`fleetcare.db`** não exista na pasta do executável, ele será criado na hora, juntamente com todas as tabelas necessárias para veículos, planos de manutenção e histórico de odômetro.
3. Para fazer backup da sua frota, basta copiar o arquivo **`fleetcare.db`** para um local seguro. Se quiser zerar o sistema para novos testes, basta fechar o programa, apagar o `fleetcare.db` e abrir o `FleetCare.exe` novamente.

---

## 🔧 Solução de Problemas Comuns (Troubleshooting)

* **Erro ao abrir conexão: `[FireDAC][Phys][SQLite] ERROR: Library sqlite3.dll was not found`**
  * *Solução:* Baixe a DLL oficial do SQLite (`sqlite3.dll`) correspondente à arquitetura que você compilou (32-bit ou 64-bit) e coloque-a na mesma pasta do `FleetCare.exe` (ou na pasta `C:\Windows\System32` / `SysWOW64`).
* **O botão `Consultar FIPE` não preenche os dados ou retorna erro:**
  * *Solução:* Verifique se o código digitado segue o padrão da Tabela FIPE (ex: `001004-9`) e se há conexão ativa com a internet para alcançar a **BrasilAPI**. Caso a API pública esteja temporariamente indisponível, você pode digitar Marca, Modelo e Ano manualmente e salvar normalmente (o Valor FIPE ficará como `R$ 0,00` até uma futura consulta).
* **Aviso de arquivos `.dcu` desatualizados após mover pastas:**
  * *Solução:* No Delphi 13, execute um **`Project` > `Clean`** seguido de **`Project` > `Build FleetCare`** (`Shift + F9`).

---

Desenvolvido por **W3Labs** — *Todos os Direitos Reservados*