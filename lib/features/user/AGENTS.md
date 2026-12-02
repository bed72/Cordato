# User

Para mudanças no acesso a dados ou em seus testes, leia também o
[guia de persistência](../core/infrastructure/clients/database/AGENTS.md).

UserEntity possui `id`, `name` e `seed` obrigatórios, sem e-mail ou autenticação.
IUserRepository expõe `get` e `update({name, seed})`, sem exclusão de conta.
UserRepository recebe DatabaseClient e usa a tabela `profiles`. `get` consulta
e cria o perfil ausente em transação, com nome Cordato e seed de 16 bytes de
Random.secure em hexadecimal. O ID é inteiro, gerado pelo banco e obtido por
insertReturning; UserEntity e UserResponse usam int para ID. Leituras seguintes
preservam o perfil; chamadas concorrentes no banco compartilhado não duplicam a criação.
Não crie inicializador externo, identidade, sessão ou cache adicional.
Dados antigos não são migrados. UserResponse converte o registro tipado do Drift
em entidade pura, sem parser JSON legado. `seed` não é anulável; texto vazio é
preservado. UI usa seed, mantendo avatar como conceito visual.

Updates executam leitura/criação, atualização somente dos campos fornecidos e
leitura do perfil final na mesma transação, preservando ID e campos omitidos.
Sem campos apenas leem (ou inicializam se ausente), sem UPDATE. Não crie fila de
Futures ou estado pendente. Falhas operacionais BUSY, LOCKED, READONLY, IOERR,
FULL, CANTOPEN e FileSystemException viram UserException segura. Erros SQL,
constraints, corrupção, parsing e programação propagam; erros remotos do Drift
são desembrulhados preservando causa/stack. Não há retry automático nem reset.
Mensagens nativas do banco não chegam à UI.

Testes usam SQLite real em memória/arquivo, inclusive isolate, transações,
concorrência e persistência. `ProfileQueryInterceptor` em `test/support/user/fakes/`
permite falhas e operações pendentes sem mockar o repository concreto.

User/Edit mantêm factories estáveis e ownership dos Blocs pela screen.
Dashboard consulta somente o contrato atualizado. Rotas User não exigem sessão.
User possui um único `userModule`, sem path, com binds e rotas completas.
Não separe dependências em outro módulo nem restrinja o repository ao lifecycle
da rota: Dashboard o consome sem visitar User.
Nome é validado na apresentação com 2–32 code points Unicode após trim;
Bloc/repository não normalizam a entrada.
