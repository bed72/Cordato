# DatabaseClient e transição para Drift

Estas regras se aplicam ao banco, à sua composição no app e aos seus testes.
Ao alterar os consumidores, consulte também os guias de
[User](../../../../user/AGENTS.md), [Expense](../../../../expense/AGENTS.md)
e [Metrics](../../../../metrics/AGENTS.md) conforme o impacto.

`DatabaseClient` estende o banco gerado pelo Drift; não é wrapper, CRUD genérico,
data source ou service locator. Não crie `IDatabaseClient`. Tabelas ficam em
`core/infrastructure/clients/database/tables/`; registros e companions gerados
ficam restritos à infraestrutura. Domain/application/presentation não importam
Drift. UserRepository e ExpenseRepository recebem a instância por construtor;
MetricsDao recebe a mesma instância compartilhada.

Schema atual versão 1: `profiles` tem `id`, `name`, `seed`; índice único sobre
constante permite no máximo um perfil. `expenses` possui `profile_id` obrigatório
com `ON DELETE CASCADE`. IDs das duas tabelas são inteiros gerados pelo SQLite com
`INTEGER PRIMARY KEY AUTOINCREMENT`; `profile_id` também é inteiro. Não gere
IDs no app nem reinicie sqlite_sequence. Despesas têm centavos inteiros positivos, categoria padrão
`other`, descrição anulável e data civil textual `YYYY-MM-DD` validada pelo SQLite,
com default SQL date('now', 'localtime') quando omitida.
A semântica das categorias continua pertencendo ao CategoryEnum de Expense.
`CategoryEnum.fromValue` faz parsing estrito por texto, sem normalizar ou usar
fallback para other; consumidores de Expense e Metrics usam esse parser.
`encodeDatabaseDate`, em `database_date_codec.dart` junto ao client, valida anos
1–9999 e serializa datas civis como YYYY-MM-DD, sem converter fuso. Expense e
Metrics usam a função; Metrics valida os limites antes de acessar banco/widget.
O core reforça integridade com CHECK SQL contendo os mesmos valores textuais,
sem importar Expense ou duplicar o enum. O teste arquitetural
`test/architecture/expense_category_schema_test.dart` compara as listas e testa
inserção de todas as categorias. Categoria desconhecida, vazia ou nula é rejeitada
pelo SQLite; novas categorias exigem atualização do enum, CHECK e migração.

A conexão padrão é lazy, em Application Support/cordato.sqlite, com execução em
isolate pelo NativeDatabase. Foreign keys são habilitadas antes do uso em toda
abertura, inclusive executors injetados. Testes usam SQLite real em memória ou
arquivo temporário, aguardam operações e fecham o client antes da limpeza.
`DatabaseClient.configureConnection` registra cordato_lower como função escalar
determinística usando String.toLowerCase de Dart, preservando Unicode sem remover
acentos. A conexão padrão instala o setup no isolate. Executors nativos injetados
que usam sugestões devem receber `setup: DatabaseClient.configureConnection`
antes de interceptors; SQL não registra funções Dart. O core não importa DAOs
das features. Essa função não altera schema nem exige migração.
Não há migração de Localstore/ToStore nem leitura/exclusão de seus arquivos.
`runDatabaseOperation`, em `database_operation.dart` junto ao client, centraliza
as falhas operacionais SQLite/filesystem e desembrulha DriftRemoteException.
Repositories fornecem a factory da exceção de aplicação; o core não importa
exceções das features. Preserve causa/stack inesperadas, sem retry ou reset.
A função não recebe banco nem inicia transações. Mantenha validações prévias e
publicação nativa fora do callback; consultas, mapeamento e transações existentes
permanecem sob responsabilidade dos repositories.
Sem usuários, o schema não publicado foi consolidado na versão 1 por decisão
do usuário, com autoincrement, default de data local e CHECK de categorias.
Não há migrações de versões SQLite experimentais anteriores nem seus testes/fixtures.
Arquivos experimentais incompatíveis, inclusive versões 2/3 ou versões 1 com
outras definições, precisam ser recriados manualmente; o app não os apaga,
não faz downgrade nem reset automático.
Novas versões do schema exigem migrações explícitas e testes; não faça reset
destrutivo como fallback. Regenere com `dart run build_runner build` e versione
`database_client.g.dart`. Comentários emitidos pelo gerador não são código manual.
Regras de nomenclatura manual não se aplicam a `*.g.dart`; não edite arquivos
gerados para remover nomes emitidos pelo Drift. O teste arquitetural de nomes
continua verificando todos os arquivos Dart escritos à mão.
Preserve o construtor convencional atual do client; mudanças nessa declaração
exigem validar a geração com drift_dev, não somente a análise Dart.

Contrato aprovado para a futura integração: antes de operar, existe um perfil
com ID novo, nome Cordato e seed aleatória. Editar nome/seed preserva ID.
Apagar os dados remove o perfil e seus dependentes por cascade e cria outro
perfil padrão com novo ID/seed, na mesma transação. Isso não é autenticação.
O schema garante no máximo um perfil; UserRepository o inicializa sob demanda,
sem bootstrap externo. Troca transacional por exclusão, invalidação de tarefas
antigas e limpeza do widget ainda não estão implementadas. Views e IA ficam
fora desta etapa.
O registro usa `addLazySingleton<DatabaseClient>(DatabaseClient.new)`; não abre
storage nem cria perfil ao resolver. O Modular 7 atual não expõe callback de
descarte no ModularContext: não presuma que dispose do injector aguarde `close`.
Testes que resolvem o client fecham explicitamente a instância. A coordenação do
fechamento assíncrono no root permanece pendente, sem ownership pelas screens.
Não prometa criptografia, apagamento físico irrecuperável ou backup.

### Bootstrap atual e limite do legado

`main` monta o app sem inicializar perfil ou storage. `appModule` é estático;
o core registra DatabaseClient lazy, formatadores e IWidgetClient. O registro
de Localstore foi removido. Metrics e composição global usam o mesmo SQLite,
sem wrappers ou inicializadores adicionais. O contrato do fork anterior e resultados antigos
ficam em docs/history, não são instruções de instalação para o checkout atual.
