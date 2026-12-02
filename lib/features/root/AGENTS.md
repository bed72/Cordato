# Root e widgets nativos

Estas regras se aplicam ao Root, à integração com os widgets em `android/` e
`ios/` e aos testes correspondentes.

Root não depende de Session/Authentication. `main` abre Dashboard sem inicializar
perfil/storage; `/` é fallback visual e sua política pura aponta à Dashboard.
AppWidget possui somente WidgetLaunchBloc e WidgetSyncBloc por factories
estáveis, com fechamento no lifecycle.
Tipos de integração usam `WidgetLaunch*`/`WidgetSync*` e arquivos `widget_*`,
incluindo eventos, estados, repositories e testes, sem prefixo `Home`/`home_`.
O parâmetro nativo `homeWidget` da URI e o plugin `home_widget` permanecem.

O atalho fica pendente até Navigator estar disponível e abre Dashboard → criação,
preservando criações sem confundi-las com edição. Use RouteStates reais de
`popUntil`: no Modular 7, `routeState` representa a base e Page.name não identifica
rotas empilhadas. Não restaure políticas de sessão ou redirect deferral.

Launch usa IWidgetLaunchRepository para leitura/observação; infrastructure
filtra URIs antes de expor sinais. AppWidget não recebe client/streams nativos;
plugin não entra na apresentação.

WidgetSyncStartedEvent observa pedidos de atualização com `emit.onEach` em
handler contínuo e solicita o resumo inicial. Refreshes restartable habilitam a
publicação por IWidgetSyncRepository.enable antes de consultar Metrics.
O adapter usa `setMonthly(active: true)` apenas como habilitação do
client, não identidade ou sessão. Não há refresh periódico ou retry automático.

Expense sinaliza mutações pelo client compartilhado sem importar Metrics/Root.
Root compõe os contratos em WidgetSyncRepository. Preserve revisões e
serialização para bloquear respostas obsoletas. Snapshot contém somente mês e
centavos, sem credenciais; mês incompatível mostra “Abra para atualizar”.
iOS usa `group.com.bed.cordato` nos dois targets. Não faça HTTP ou cadastro em
background no widget nem converta dinheiro para double ao formatá-lo.
Não altere formatos/implementações nativas incidentalmente.
