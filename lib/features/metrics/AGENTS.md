# Metrics

Para mudanças no acesso a dados ou em seus testes, leia também o
[guia de persistência](../core/infrastructure/clients/database/AGENTS.md).
Para mudanças na publicação nativa, consulte [Root e widgets nativos](../root/AGENTS.md).

Metrics é projeção local somente leitura de `expenses`, sem tabela própria,
cache, triggers ou escritas em Expense. MetricsRepository recebe MetricsDao e
IWidgetClient. MetricsDao em `infrastructure/daos/metrics_dao.dart` estende
DatabaseAccessor sobre o DatabaseClient compartilhado, registrado singleton lazy
no metricsModule. Não crie interface, service ou wrapper CRUD para o DAO.
Uma única consulta parametrizada filtra perfil por subconsulta e os dois limites
civis inclusivos do mês, usando SUM(amount), MIN(amount), GROUP BY e ORDER BY category.
Os limites inclusivos suportam até dezembro de 9999. Não há View, alteração de
schema, loop, paginação ou transação explícita. O índice expenses_profile_date
atende ao filtro; a instrução oferece snapshot consistente.
Registros tipados ficam na infraestrutura; validação, response e falhas de
aplicação pertencem ao repository.
Sem datas usa o mês atual;
intervalos incompletos ou não mensais geram MetricsException antes da leitura.
Anos fora de 1–9999 geram ArgumentError antes de acessar banco/widget.

Total e distribuição vêm dos mesmos grupos; centavos são inteiros e percentuais
são calculados em Metrics sem arredondamento antecipado. Categorias têm ordem
textual determinística; ID sintético `monthly-yyyy-MM` é estável.
Grupos usam `ExpenseCategoryMetricsResponse` em `infrastructure/responses/`;
repository monta o resumo mensal, sem camada `projections/`.
Sem agrupamento categories é null; mês vazio agrupado tem lista vazia imutável.
Entidades mensal/de categoria e response usam `total` em centavos, não
`totalAmount`. Grupos são construídos em SQL, sem parser JSON de agregados;
despesas usam `amount`.
`ExpenseMetricsPagesExtension` está em `expense_metrics_categories_extension.dart`.
Paginação visual remove categorias não positivas, ordena por total decrescente
com desempate estável. No layout compacto agrupa até três; a dica só aparece
na última página com uma categoria quando existem várias páginas. No layout
largo agrupa até quatro em duas colunas, preenchendo a última vaga com a dica
quando a quantidade de categorias é ímpar.

Infrastructure valida categorias pelo enum puro de Expense, sem importar sua
implementação ou criar dependência reversa. Parsing inválido, categorias
desconhecidas, centavos não positivos, somas inválidas e overflow por categoria
ou mensal são inesperados. Overflow de SUM propaga como erro SQLite, sem
publicar zero fabricado; MIN(amount) permite rejeitar centavos não positivos
mesmo com soma positiva se constraints forem burladas. Isso não comprova auditoria de corrupção.

Falhas operacionais SQLite/filesystem seguem a classificação segura de [User](../user/AGENTS.md)
e [Expense](../expense/AGENTS.md),
com desembrulho de causas remotas do Drift e preservação de causa/stack inesperadas.
Sem mensagens nativas na UI, fallback para zero ou retry automático. Só o mês atual captura
revisão antes da leitura e aguarda publicação nativa, inclusive zero válido.
Publicação fica fora do tratamento de falhas de storage.
Testes usam SQLite real em memória/arquivo/isolate e MetricsQueryInterceptor em
`test/support/metrics/fakes/` para falhas, SQL/parâmetros e operações pendentes.
Preserve IMetricsRepository, UI, ownership, módulo único sem path, formatos e
revisões nativas.
