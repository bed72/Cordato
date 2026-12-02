# Tasks

Para cada lote com código, formatar os arquivos Dart alterados, executar `flutter analyze` e os testes existentes da feature e de `test/architecture`. Executar `flutter pub get` antes da primeira análise. Usar os previews já disponíveis para verificar os fluxos indicados; registrar bloqueios e cenários não verificados. Não criar testes de UI, goldens ou flows Maestro. Ler os guias das áreas afetadas antes das respectivas alterações.

## 1. Dashboard — piloto

- [x] 1.1 Migrar a seção de métricas, incluindo `_buildMessage`, e registrar a convenção em `AGENTS.md` e `ARCHITECTURE.md`. Verificar que os dois documentos distinguem widgets privados locais de widgets compartilhados e que as mensagens de período sem despesas e distribuição indisponível preservam texto, estilo e espaçamento. Conferir também skeleton, animação do total, carrossel e troca de período.
- [x] 1.2 Migrar os demais auxiliares visuais elegíveis do Dashboard, incluindo despesas, apresentação do perfil e seletor de mês. Conferir meses disponíveis, carregamento, lista vazia, ações e navegação de retorno.

## 2. Expense — cadastro e edição

- [x] 2.1 Migrar os auxiliares da tela e dos componentes de formulário, incluindo a calculadora. Conferir carregamento, foco e teclado, sugestões, retenção de entrada após falha, submissão e retorno confirmado.

## 3. Expense — listagem e filtros

- [x] 3.1 Migrar os auxiliares da listagem, dos filtros e do feedback. Conferir rolagem, atualização manual, alteração de filtros, estados vazio e de falha, e atualização ao voltar da edição.

## 4. User e demais features

- [x] 4.1 Migrar os auxiliares visuais de User. Conferir perfil, avatar, carregamento, edição, foco, tratamento de falha e retorno.
- [x] 4.2 Revisar Metrics, Settings, Information e Root. Migrar os trechos elegíveis e verificar os estados afetados nos previews existentes; registrar as áreas sem ocorrências. Conferir que métodos de formatação e entrypoints mantêm seus contratos.

## 5. Core

- [x] 5.1 Migrar os auxiliares visuais em Core, incluindo campos, menus, botões e `ErrorScreen`. Conferir foco, erros, ações, estado desabilitado, rolagem, fonte ampliada e semântica nos consumidores afetados.

## 6. Verificação integrada

- [x] 6.1 Revisar `lib/features/` em busca de auxiliares de composição restantes, incluindo retornos concretos, anuláveis e coleções de filhos. Confirmar pelo diff que as funções mantidas exercem um papel permitido pela spec e que as extrações preservam chaves, ownership, layout e efeitos.
- [x] 6.2 Executar `flutter pub get`, `flutter analyze` e `flutter test --reporter failures-only`, nessa ordem, e registrar os resultados e eventuais bloqueios.

## Verificação

- Metrics, Settings, Information e Root não tiveram trechos elegíveis; a apresentação do resumo mensal renderizada pelo Dashboard foi tratada no piloto.
- `flutter pub get` concluiu; `flutter analyze` não encontrou problemas; `flutter test --reporter failures-only` passou com 1.131 testes.
- Previews web conferidos: carregamento, resumo mensal e troca para o mês anterior no Dashboard; formulário em tela baixa e listagem filtrada vazia e com falha em Expense; perfil e avatar em User; campo com erro, botão de segurar e tela de erro em Core.
- A mensagem de distribuição indisponível foi conferida pelo diff. A verificação dos previews foi amostral: não cobriu de ponta a ponta navegação entre rotas, submissão com falha e retorno, sugestões ou teclado nativo.
