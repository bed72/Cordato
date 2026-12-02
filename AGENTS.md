# AGENTS.md

## Fonte de verdade e escopo atual

Estas regras orientam alterações no Cordato. As convenções de implementação e
testes do app Flutter estão abaixo; o site tem seu próprio guia.
A arquitetura canônica está em [ARCHITECTURE.md](ARCHITECTURE.md); execução,
estado do produto e pendências estão em [README.md](README.md).
Resultados anteriores estão no [histórico local](docs/history/local-transition.md)
e no [registro Drift](docs/history/drift-transition.md).

O aplicativo usa persistência exclusivamente local. `tostore` é o nome histórico
da branch de transição, não o banco vigente. Commit e push exigem solicitação
explícita; uma autorização passada não se estende a tarefas futuras.
Authentication, Session, Welcome, PocketBase, backend, worker, áudio, IA e Insight foram
removidos pelo usuário. CSV local e compartilhamento foram reintroduzidos
por solicitação explícita, sem restaurar a integração remota antiga.
Não restaure código, dependências, testes ou doubles dos demais fluxos
para satisfazer specs históricas ou sanar referências legadas.

O destino aprovado da persistência é Drift/SQLite, com a
fundação em `lib/features/core/infrastructure/clients/database/` e User/Expense/Metrics
migrados. O `coreModule` registra `DatabaseClient` como singleton lazy;
MetricsDao e SuggestionsDao usam a mesma instância. Composição global e suporte
de testes não importam Localstore; não restaure a dependência removida.
Não há identidade autenticada, `owner`,
sessão, backend ou backup/restauração pelo aplicativo.
Budget e Family são planejados. Não crie `identity` para reproduzir o backend
legado; `chat` está fora do escopo. Kotlin legado é referência de domínio,
não de estrutura Flutter.

Specs arquivadas e registros de execução são históricos. Em conflitos prevalecem
estas regras e ARCHITECTURE.md; consulte [openspec/README.md](openspec/README.md).
Não restaure Supabase/RPC, CommandIt, Either, data sources ou ownership antigo.
Pendências documentadas não autorizam mudanças incidentais de comportamento.

## Instruções por área

Antes de alterar uma das áreas abaixo, leia o guia correspondente, inclusive
quando a tarefa começar na raiz ou atingir testes, composição ou código nativo
fora do diretório do guia. No Codex, a descoberta automática vai da raiz até o
diretório de trabalho inicial.

| Área afetada | Guia |
| --- | --- |
| SQLite/Drift, schema, `DatabaseClient`, bootstrap e composição do banco | [Persistência](lib/features/core/infrastructure/clients/database/AGENTS.md) |
| Perfil local e edição | [User](lib/features/user/AGENTS.md) |
| Despesas, sugestões e exportação CSV | [Expense](lib/features/expense/AGENTS.md) |
| Resumo mensal e agregações | [Metrics](lib/features/metrics/AGENTS.md) |
| Root, atalhos e sincronização dos widgets Android/iOS | [Root e widgets nativos](lib/features/root/AGENTS.md) |
| Site público e workflows do site | [Site](site/AGENTS.md) |

## Site público

`site/` contém o site HTML/CSS estático, independente de Flutter e sem backend.
Não há framework, JavaScript de runtime ou build para publicar. Siga também
[`site/AGENTS.md`](site/AGENTS.md) e [`site/ARQUITECTURE.md`](site/ARQUITECTURE.md)
ao alterá-lo. As regras de camadas, widgets e proibição de testes de UI deste
arquivo se referem ao app Flutter; HTML e E2E/acessibilidade do site
seguem os contratos próprios, sem introduzir testes visuais em `test/`.

Dependências npm são somente ferramentas opcionais de teste; lockfile, assets e
artefatos ficam dentro de `site/`. Publique apenas `site/public/`, sem build.
Não misture pubspec, DI ou targets nativos com o site. Preserve os arquivos
importados do site; código novo continua sem comentários explicativos.
Os workflows `site-test.yml` e `site-pages.yml` ficam em `.github/workflows/`;
mudanças neles exigem actionlint. Não altere o release Android incidentalmente.
Não publique, mude DNS ou visibilidade do repositório sem autorização explícita.
Os textos do site e de Information devem permanecer coerentes com o app local.

## Antes de alterar

- Leia a feature afetada, os componentes compartilhados usados e seus testes.
- Confira `git status` e preserve alterações existentes, inclusive fora do escopo.
- Faça a menor alteração que satisfaça a tarefa; não reformate áreas não relacionadas.
- Não faça commit, push, reset ou exclusões destrutivas sem solicitação explícita.
- Atualize contratos, consumidores, bindings e testes na mesma mudança.
- Registre bloqueios reais de análise, compilação e testes, sem ocultá-los.
- Não adicione comentários de linha, bloco ou documentação ao código. Explicações
  ficam em Markdown; preserve comentários existentes fora do escopo.
- Não amplie uma tarefa localizada para migrar outras features ou ownerships.

## Dashboard, Settings e Information

Dashboard não contém áudio, speech, gravação, toque longo ou dependências de
microfone, inclusive em previews. O botão manual usa IconButtonWidget do core,
sem controller/lifecycle de captura.
ActionButtonDashboardWidget abre Expense por BuildContext com retorno tipado e
`returnToPrevious`; só solicita DashboardExpensesChanged após retornar despesa
confirmada, com contexto montado e mesma instância viva do DashboardBloc.

Settings usa módulo único sem path e rotas completas, sem autenticação.
SettingsScreen permanece StatelessWidget, sem ownership de Bloc, e navega por
BuildContext. A seção Dados contém ExportExpensesWidget. A rota registra
ExportBloc via provide/addBloc e lê com context.read para BlocProvider.value,
sem bind global ou fechamento pela screen. Submissões são droppable.
ExportExpensesWidget mantém somente o título, sem descrição, e usa
CircularProgressIndicatorWidget no lugar da seta durante ExportPreparing e
ExportSharing, com onPressed nulo. Loading deriva de ExportState.isBusy, sem
flags locais; estados finais liberam nova solicitação manual.
Fechar a rota antes do compartilhamento descarta o arquivo preparado e não
abre sheet tardia. Falhas preservam ErrorsEntity; inesperadas usam addError.
ExportRepository de Settings compõe o contrato de Expense e IShareClient.
IShareClient/ShareClient ficam juntos em core/infrastructure/clients/share/
share_client.dart, com share_client_exception.dart na mesma pasta.
O client encapsula share_plus, arquivos privados temporários e origem fixa
no canto superior esquerdo para iPad, sem SDK ou coordenadas em
application/presentation. Arquivos abandonados
são descartados; os oferecidos ao compartilhamento ficam no cache por até
24 horas antes de se tornarem elegíveis à limpeza na próxima preparação,
exceto enquanto a operação nativa estiver ativa. Não apague cópias externas
nem interprete fechamento da sheet como confirmação de salvamento.
`prepare` retorna caminho String no client e String? no repository de Settings,
com null para histórico vazio; share/discard recebem path nomeado, sem entidade
para envolver o caminho ou value object para coordenadas. Ao adicionar/atualizar
o plugin, reinicie a execução com compilação nativa; hot reload/restart não
instala o plugin. Não desinstale nem apague dados para corrigir esse caso.
Não restaure LogoutBloc, confirmação de saída ou callbacks de navegação na rota.

Information é somente apresentação. Os documentos 2.2 de 24/11/2026 descrevem
perfil/dados locais e exportação CSV, sem cadastro, backend, e-mails
transacionais ou IA. CSV não é criptografado nem um backup restaurável.
Distinga arquivos exportados anteriormente de backup restaurável, suporte de
acesso remoto ao banco, cópias do sistema de backup próprio e apoio Pix de
processamento de pagamentos. Não prometa criptografia, recuperação ou
conformidade jurídica já verificadas. Backup/restore nativo será tarefa posterior.

## Camadas e arquivos

```text
lib/features/<feature>/
  <feature>_module.dart
  domain/
    entities/
    enums/
    value_objects/
  application/
    exceptions/
    repositories/interface_<feature>_repository.dart
  infrastructure/
    repositories/<feature>_repository.dart
    responses/
    daos/
  presentation/
    screens/<screen>/
      <screen>_screen.dart
      bloc/
      mixins/
      widgets/
    validators/
    widgets/
    previews/
```

- Crie somente diretórios necessários; features visuais não precisam de domínio
  ou repository. Não adicione use cases, inputs, outputs, services, data sources,
  BaseBloc ou stores globais sem necessidade concreta aprovada.
- Domain é puro: sem Flutter, Bloc, SDK, storage ou application.
- Application contém contratos e exceções, sem adapters/UI. Contratos de
  repository não ficam em `domain/repositories/`.
- Infrastructure implementa contratos, usa DatabaseClient (User/Expense) ou
  MetricsDao sobre o banco compartilhado (Metrics) e converte
  payloads em tipos próprios. Capacidades nativas usam clients do core.
  `IWidgetClient` e `WidgetClient` ficam no mesmo
  `core/infrastructure/clients/widget_client.dart`; isso não muda a localização
  dos contratos de repository em application nem permite importar clients na UI.
- Presentation conhece contratos/exceções, nunca repositories concretos ou clients.
- Módulos fazem composição e podem importar implementações concretas.
- Core contém capacidades compartilhadas; não mova regras para contornar limites.
- Dashboard pode compor contratos consultados. Expense não depende de outros
  contextos financeiros. Family futura consulta contextos por contratos/adapters,
  sem dependência reversa.

Dinheiro é inteiro em centavos de BRL, nunca double. Gasto não referencia
orçamento; pertencimento deriva da data civil. Orçamentos vivos da mesma pessoa
não podem se sobrepor. Família não concede escrita nos dados de outro membro;
sair/encerrar família não altera dados individuais. Visões combinadas são derivadas.
Essas invariantes futuras não comprovam funcionalidades implementadas.

## Repositories e falhas

- Use parâmetros nomeados e tipos simples. Repository/Bloc não normalizam
  entradas que pertencem ao formulário.
- Retorne Future<void> quando somente a conclusão importa; não exponha DTO,
  envelope ou tipo do SDK na apresentação/application.
- Parsing e payload pertencem a infrastructure, com casts estritos. Não esconda
  TypeError/FormatException como falhas de negócio.
- Converta somente falhas esperadas para exceções específicas de aplicação.
  Não introduza catch genérico para mascarar erros inesperados.
- Preserve ordem e metadados dos erros em ErrorsEntity, incluindo code, pointer
  e parameter quando presentes. Não converta falhas de storage em sucesso.
- UI usa mensagens locais em português, nunca diagnósticos nativos diretamente.
  Formatação por campo/operação pertence a formatters puros da feature.
  ErrorMessageFormatter contém somente mensagens compartilhadas.
- Preserve ErrorsEntity original nos contratos/estados e teste formatters sem UI.
- Não coloque segredos, tokens ou credenciais em código, fixtures reais ou logs.

## Bloc, screens e lifecycle

- Use Bloc para operações assíncronas, sem commands. Eventos/estados ficam junto
  ao Bloc da screen; prefira eventos concretos e estados sealed imutáveis.
- Derive disponibilidade das ações do estado; não espelhe loading/erro/resultado
  em flags locais. Defina concorrência explicitamente.
- Submissões droppable descartam eventos durante envio; sucesso bloqueia novos
  envios e falha permite retry manual, sem retry automático.
- Falha esperada preserva ErrorsEntity. Inesperada usa fallback seguro e
  `addError(error, stackTrace)`, sem client/callback de telemetry no Bloc.
- Após await respeite `isClosed` e `emit.isDone`. Fechamento não cancela storage.
  Use lifecycle nativo, sem flags paralelas ou override de close para imitá-lo.
- Blocs de página novos/explicitamente migrados usam `provide` e
  `scope.addBloc<MyBloc>(MyBloc.new)` pela BlocScopedExtension. Rota lê com
  `context.read` e entrega à screen; Modular é o único dono do fechamento.
  Não duplique bind no módulo. Testes/previews têm owner externo explícito.
- Fluxos ainda com ownership pela screen recebem factory estável, criam em
  initState, fecham em dispose e substituem em didUpdateWidget somente se a
  factory mudar. Rebuild não cria outro Bloc. BlocProvider.value não muda o owner.
- Use BlocBuilder para renderizar e listeners/consumers para efeitos únicos.
  Não navegue, envie operação ou mostre toast durante build.
- Formulário mantém entrada, validação e erros por campo; preserve entrada na
  falha e limpe somente o erro do campo editado. Desabilite conforme o estado.
- Ação next aponta explicitamente ao FocusNode do próximo campo por
  onEditingComplete. Mixin possui/descarta nós; ação final preserva submissão.
- Extraia lifecycle, controllers, timers e handlers substanciais para mixin
  específico com `on State<Widget>`. Screen mantém composição visual.
  Mixin não acessa repository/storage e descarta recursos que cria.
- Helpers usam context do próprio State, sem repasse redundante. Lógica pura
  de StatelessWidget pode usar mixin `on StatelessWidget`, sem recursos mutáveis
  ou operações assíncronas.

## Dart, imports e componentes

- Não use `var`, inclusive em testes/previews/ferramentas. Use final quando
  não há reatribuição e tipo explícito para variáveis mutáveis.
- Não nomeie variáveis, parâmetros, campos ou getters como `result`.
  Use nomes que expressem o dado/operação, não outro nome genérico.
- Métodos têm responsabilidade identificável. Separe validação, erros de campo,
  envio de eventos, feedback e navegação em handlers extensos.
- Separe etapas por linhas em branco. Use chaves em if/else/laços; prefira guard
  clauses e switch/pattern matching. Evite ternários aninhados e cascatas de if.
- Extraia alternativas visuais substanciais em widgets públicos em arquivos
  próprios, sem árvores de ternários; preserve foco/controllers/acessibilidade.
- Não crie services/stores/flags/hierarquias de mixins/helpers genéricos apenas
  para reduzir linhas. Revise consumidores sem deslocar complexidade.
- Plataformas mínimas: Android 12L (API 32) e iOS 16.0, incluindo o widget.
  Preserve o minSdk explícito e os deployment targets Debug/Profile/Release.
- Flutter >=3.50.0, Dart ^3.14.0. Use primary constructors em declarações novas
  elegíveis, campos imutáveis explícitos e final; preserve const.
  Parâmetros só de inicialização não induzem campos. Avalie semanticamente
  construtores com lifecycle/múltiplos caminhos generativos.
- Não introduza primary constructor vazio em interfaces, mixins, States ou mocks.
- Widgets novos são `final`, com sufixo `Widget`, parâmetros nomeados (`required`
  para entradas obrigatórias) e `const` quando possível. Componentes
  compartilhados são públicos, em arquivo próprio, com `super.key`;
  componentes de uso exclusivo de um arquivo são classes privadas no mesmo
  arquivo.
- Métodos auxiliares que montam trechos da interface dão lugar a widgets.
  Se o método só instancia um widget existente, use o construtor diretamente.
  `build`, builders exigidos por APIs, handlers e formatadores continuam
  funções. Use `StatelessWidget` por padrão e `StatefulWidget` quando o
  componente possuir estado local ou um recurso com lifecycle próprio.
- Imports da aplicação usam `package:cordato/`, não relativos de lib.
- UI Material usa `package:material_ui/material_ui.dart`, não flutter/material.
  Imports Flutter especializados são permitidos para símbolos não exportados.
  Remova imports sem uso; não crie barrels.
- Reutilize botões, fields, BounceWidget, animações/imagens do core.
  Botões compartilhados incorporam bounce.
- Ícones usam Icons/IconData Material pelo IconWidget estático do core; não
  adicione bibliotecas/controllers/scopes/listeners para animá-los.
  Preserve semântica, tema e estado desabilitado.
- Use context.colors, context.typography e context.radius; sem tokens/extensões
  duplicados ou fundo fixo de Scaffold sem necessidade.
- Contratos de formatação `IDateFormatter`/`IMoneyFormatter` ficam junto às
  implementações em `date_formatter.dart`/`money_formatter.dart`, sem arquivos
  `interface_*` separados.
- Recuos externos de telas/bottom sheets são 16 pixels além de áreas seguras e
  teclado. Voltar de 48 ocupa leading de 80 com simetria horizontal de 16.
  Cabeçalho expandido começa 16 abaixo da toolbar. Preserve espaçamentos internos,
  reservas para ações flutuantes e largura de leitura.
- Animações respeitam MediaQuery.disableAnimationsOf (Android) ou reduceMotionOf
  (iOS), sem substituir uma preferência pela outra.
- Assets ficam em AssetEnum/pubspec.yaml; use ImageWidget.
- Reutilize ErrorScreen; preserve rolagem, fonte ampliada e exclusão semântica
  de imagens decorativas/skeletons.
  O arquivo atual é `core/presentation/screens/error_screen.dart`.

## Módulos e navegação

Use `createModule` do Modular 7. Registre contratos apontando a implementações.
Blocs screen-owned usam factory/tear-off estável como `inject<ExpensesBloc>`,
sem closures novas por rebuild nem singleton compartilhado entre telas.

Dependências entre features exigem binds disponíveis sem visitar rotas irmãs.
User, Expense, Metrics e Settings têm módulo único sem path; não fragmente nem
use path `/` em features irmãs. Módulos com paths exclusivos permanecem até
migração explícita. Teste resolução, não apenas catálogo.

Navegação nova pertence ao widget/mixin por BuildContext, não callbacks de rota
ou Modular.to. Preserve callbacks legados fora do escopo até migrar consumidores.
Argumentos transportam dados. Use `pushNamed<T>` e `pop` com retorno tipado
para dados confirmados. ExpensesScreen recebe ExpenseEntity? da edição.
Dashboard/Metrics recarregam ao voltar da listagem, mesmo sem alteração, sem
interceptar voltar/gesto para transportar flags. Callbacks visuais locais são permitidos.

Strings Android usam `<tipo>_<contexto>_<descricao>` em snake_case inglês,
`res/values/strings_<contexto>.xml`; strings.xml pertence a app.
Prefixos: failure_, success_, label_, action_, cd_, msg_, config_.
Agrupe tipos por linhas em branco sem comentários; não misture cores/estilos.
Configuração técnica usa translatable=false. Preserve placeholders posicionais,
URLs e referências XML/Kotlin/testes ao renomear. Consulte android/README.md.

## Testes obrigatórios

Espelhe produção em `test/features/<feature>/`. Não adicione Python.
Para cada arquivo testado, preserve o caminho relativo e acrescente `_test`
ao nome: `lib/features/.../widget_launch_bloc.dart` corresponde a
`test/features/.../widget_launch_bloc_test.dart`. Suítes separadas por
responsabilidade devem identificar a implementação comum, sem sugerir um
arquivo de produção inexistente. Testes arquiteturais, de ferramentas,
composição global e políticas nativas têm organização própria.
Os desalinhamentos existentes estão registrados em
[ARCHITECTURE.md](ARCHITECTURE.md#organização-e-espelhamento-dos-testes);
documentá-los não os torna padrão nem autoriza reorganização incidental.
Não mantenha/crie testes de UI, goldens, integração visual ou flows Maestro.
Previews manuais permanecem; preserve testes unitários e arquiteturais.

| Alvo | Cobertura mínima |
| --- | --- |
| Domain | Invariantes, imutabilidade e semântica, sem SDKs. |
| Application | Contratos puros e preservação de erros nas exceções. |
| Repository | SDK real, conversão, operações, parsing, falhas esperadas/inesperadas e persistência. |
| Bloc | Estado inicial, sequência, delegação, erros, concorrência, retry e fechamento pendente. |
| Modular/rotas | Catálogo, resolução e factories sem UI. |
| Architecture | Imports, camadas, contextos e contratos; DI/rotas têm testes próprios. |

- Use mocktail, bloc_test e flutter_test. Blocs mockam contrato de repository.
- User/Expense/Metrics usam Drift real com interceptors específicos de testes,
  conforme os guias por área. Feche o client antes de remover arquivos;
  não restaure doubles ou suporte de storage Localstore.
- Composição global não simula módulos inteiros; pode simular canal nativo,
  sem montar UI. Preserve cobertura real de Metrics/composição.
- Testes do core verificam formatadores/client nativo e registro do DatabaseClient.
  Teste do app verifica instância única no root e ausência de fechamento pela DI.
- Não restaure testes/doubles exclusivos de PocketBase, sessão/identidade,
  HTTP/Dio, recording ou áudio removidos. CSV/compartilhamento têm somente
  cobertura do novo fluxo local, sem identidade remota.
- Testes de acessibilidade não enumeram telas removidas, não fazem skip por
  existência nem relaxam asserções dos componentes atuais.
- Use Completer/sinais observáveis, não sleeps arbitrários para concorrência.
- Suítes extensas usam groups por responsabilidade. Separe preparo/ação/asserts;
  helpers locais reduzem montagem repetida. Cenários com expectativas distintas
  não usam condicionais nas asserções. Matrizes homogêneas têm nomes claros.
- Tempo/debounce usa fake_async sem WidgetTester; crie/descarte recursos na zona.
- Mocks/fakes/adapters públicos ficam em arquivo próprio em
  `test/support/<feature>/mocks/` ou `fakes/`, nunca em *_test.dart ou lib.
  Reutilize double por contrato; stubs/fixtures são locais. Imports de suporte
  usam relativos explícitos.
- Cancele subscriptions, conclua Futures controlados e descarte recursos.
- Políticas nativas usam JUnit em android/app/src/test e XCTest em test/native/ios,
  compilando produção sem UI. Execute `dart run tool/test_home_widget_native.dart`
  com argumento opcional android/ios. Swift exige macOS/Xcode.
  Não execute instâncias concorrentes de dart run: build hooks compartilham arquivos.

## Previews e verificação

Previews usam @CordatoPreview, tema real, localização e toast compartilhados em
presentation/previews. Fakes não usam rede/storage/mocktail. Cada recurso tem
owner único; sugestões de Expense recebem owner externo. Use PreviewResourceWidget
quando o recurso não pertence à tela. `dart run tool/widget_preview.dart` serve
o catálogo; `.widget_preview/` não é versionado.

Quando aplicável execute, nesta ordem:

```bash
flutter pub get
flutter analyze
flutter test --reporter failures-only
```

Verificação focada inclui test/architecture e a feature. Registre comandos,
resultados e bloqueios prévios. Não anuncie homologação nativa por testes
unitários. Mudança exclusivamente documental não exige app/suíte Flutter.

Release Android usa `.github/workflows/android-release.yml`, manual e somente
main, sem publicar no Play ou commits de versão. Versão visível vem do pubspec;
tool/android_release_version.sh define código por GITHUB_RUN_NUMBER + 5.
Reexecuções mantêm código; novo código exige novo dispatch. Não altere offset
ou recrie workflow sem considerar maior código já usado no Play.
Secrets pertencem a android-release. Mudanças de workflow exigem actionlint;
script exige shellcheck, além das verificações Flutter aplicáveis.
O YAML ainda contém o passo legado de `LOCALSTORE_READ_TOKEN`/helper Git para
`bed72/localstore`, embora o pubspec atual não use o fork. Não restaure a
dependência nem solicite cadastrar esse secret para instalar Drift. A revisão
do workflow é tarefa separada e exige as validações acima. Preserve os limites
de credenciais em revisões que ainda usam o helper: token só em variável de
ambiente, nunca em URL, arquivo ou log. Setup/estado estão em android/README.md.
BASE_URL não configura o banco local nem autoriza integração remota.

## Revisão e documentação

Mudanças estruturais atualizam ARCHITECTURE.md; convenções/testes atualizam
o AGENTS.md responsável; produto/configuração atualizam README.md; release
atualiza android/README.md.
Preserve specs/changes históricas; identifique precedência em openspec/README.md.
Resultados anteriores ficam em docs/history, sem se tornarem instruções vigentes.
Componentes usados exclusivamente em previews de recursos removidos, seus fakes e
testes não devem ser restaurados. Metrics não tem Bloc próprio: Dashboard e Root
consultam seu repository. ImageWidget recebe somente caminhos de assets locais.
Erros de formulário locais usam os códigos produzidos pelos repositories, sem
classificação HTTP ou pointers do backend antigo; preserve os metadados originais.

Antes de concluir confira camadas, contrato puro, Bloc sem SDK, efeitos fora do
build, ownership único, testes corretos, documentação coerente e ausência de
comentários novos no código. Não enfraqueça arquitetura para aparentar conformidade.

Welcome não possui arquivos, composição ou constante de rota; não restaure
referências nos testes. Rotas/associações de autenticação, permissões de microfone,
permissão de rede no manifest principal e BASE_URL no workflow foram removidos.
Preserve o scheme cordato e o App Group usados pelo widget nativo.
