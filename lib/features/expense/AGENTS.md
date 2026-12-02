# Expense

Para mudanças no acesso a dados ou em seus testes, leia também o
[guia de persistência](../core/infrastructure/clients/database/AGENTS.md).
Para mudanças no refresh nativo, consulte [Root e widgets nativos](../root/AGENTS.md).

ExpenseRepository recebe DatabaseClient, IWidgetClient e SuggestionsDao
diretamente. O DAO em `expense/infrastructure/daos/` estende DatabaseAccessor,
usa o mesmo banco e é registrado como singleton lazy no expenseModule. Não crie
interface, service ou wrapper CRUD para o DAO. Ele retorna registros tipados
somente para infrastructure; mapeamento e falhas de aplicação ficam no repository.
O arquivo do DAO é `expense/infrastructure/daos/suggestions_dao.dart`.
Expense usa `expenses`, IDs int autoincrementais e `profile_id` inteiro com cascade.
Categorias usam o enum puro `CategoryEnum` em `expense/domain/enums/category_enum.dart`;
não restaure o nome anterior ExpenseCategoryEnum nos consumidores atuais.
IDs de entidades, sugestões, contratos, eventos, estados e argumentos de edição
são int; Metrics mantém seu ID sintético textual. Não exponha profile_id na UI.
Criação usa INSERT SELECT FROM profiles RETURNING, sem SELECT preparatório;
ausente gera ExpenseException com
`profile_not_found`, sem criar perfil nem depender de UserRepository. A inicialização
continua pertencendo a User. Abrir o formulário antes de User inicializar não
garante criação: falha segura permite retry manual, sem bootstrap incidental.

Centavos inteiros positivos, categoria padrão other, descrição anulável e data
civil `YYYY-MM-DD` são preservados. O default hoje pertence ao SQLite, usando
date('now', 'localtime'), não DateTime.now no repository. Create sem data omite
a coluna para usar o default; data explícita preserva seus componentes civis.
Validação de centavos pertence ao repository. Datas fora dos anos 1–9999 são
ArgumentError. Descrição nula vira
texto vazio na projeção; trim ocorre somente na criação/edição.

Listagem filtra, ordena e pagina no SQL, usando offset/limite mais um. Ordenações
aceitam somente campos conhecidos; padrão data/ID decrescentes, desempate de
outras ordenações por ID numérico ascendente. Descrição nula ordena como vazia.
Filtros incluem os dois dias civis e o perfil por subconsulta, aproveitando o
índice expenses_profile_date; não há snapshot entre páginas da listagem.

Sugestões usam uma consulta SQL no DAO, sem loop, OFFSET ou transação explícita.
CTE materializada filtra perfil, descrições válidas e correspondência literal com
instr(cordato_lower(description), parâmetro lowercase), ordena por data/ID
decrescentes e limita a 30. ROW_NUMBER por descrição lowercase deduplica depois
do limite, preservando a ocorrência mais recente e a ordem final. Query é sempre
parâmetro vinculado, não LIKE ou regex; Unicode segue Dart sem remoção de acentos
ou normalização adicional. A instrução já fornece snapshot consistente; uma
busca sem correspondências pode percorrer o histórico, mas só retorna até 30
registros. Aceitar sugestão aplica categoria inclusive other, preservando data/valor.

ID inexistente gera ExpenseException com expense_not_found pelo retorno vazio
de UPDATE RETURNING ou pela contagem zero do DELETE. Updates gravam somente
campos fornecidos em uma instrução, preservando perfil/demais campos inclusive
sob concorrência. Create/update mantêm transação para reverter se o mapeamento
do retorno falhar e publicar somente após commit. DELETE é uma instrução atômica
sem leitura ou transação explícita adicional.
A verificação de campos fornecidos usa null, não valor verdadeiro/texto não vazio.
Sem campos apenas leem, sem refresh; descrição vazia e categoria other são updates.
Mutações solicitam refresh nativo somente
após commit, fora do tratamento de falhas de storage e sem alterar formato nativo.
Falhas operacionais SQLite/filesystem seguem a classificação segura de [User](../user/AGENTS.md);
SQL, constraints, corrupção, parsing e programação propagam, sem retry ou reset.
ExpenseResponse/ExpenseSuggestionResponse mapeiam registros tipados, sem JSON
legado. Testes usam SQLite real e ExpenseQueryInterceptor em suporte da feature
para falhas/operações pendentes. Expense/Expenses preservam ownership pela screen
e sugestões pelo provide. IExpenseExportRepository e ExpenseExportRepository
exportam todo o histórico em um SELECT no Drift, ordenado por data/ID crescente,
com filtro do perfil por subconsulta e sem criar perfil, paginação ou escritas.
Ausência de despesas retorna null, sem CSV vazio. ExpenseCsvSerializer produz
UTF-8 com BOM, separador ponto e vírgula, CRLF, datas civis dd/MM/yyyy,
categoria textual estável e valores calculados de centavos sem double.
Textos potencialmente interpretados como fórmulas recebem apóstrofo somente
na exportação. Falhas não geram arquivos parciais apresentados como sucesso.
