# Design

## Context

O piloto é `lib/features/dashboard/presentation/widgets/metrics/metrics_section_widget.dart`: `_buildMessage` apresenta duas mensagens com o mesmo espaçamento e estilo. O `AGENTS.md` hoje exige que widgets novos sejam públicos e tenham arquivo próprio. O piloto deve estabelecer a exceção para componentes locais e manter as demais convenções de Dart, Material UI e camadas.

## Goals / Non-Goals

- Dar aos trechos extraídos uma interface explícita de dados e callbacks e um contexto de build próprio.
- Fechar a migração por área de apresentação, com revisão de equivalência em cada lote.
- Mudanças de UX, APIs públicas, ownership, persistência e desempenho medido estão fora do escopo.

## Decisions

1. **Extrair pelo papel do código.** A busca por `_build*` é um ponto de partida. A revisão inclui nomes diferentes, tipos concretos, retornos anuláveis e auxiliares que montam listas de filhos. A escolha de filhos opcionais e a montagem de coleções podem ficar na composição do pai; componentes que constroem seus próprios subtrechos ganham classes. Para métodos que apenas instanciam um widget existente, usar o construtor diretamente evita um wrapper sem responsabilidade. `build`, `BlocBuilder.builder`, `ListView.builder`, entrypoints de rota e de preview, handlers e formatadores mantêm o papel exigido por seus contratos.
2. **Manter visibilidade local por padrão.** No piloto, as duas mensagens usam `_MetricsMessageWidget` no próprio arquivo. Dar à classe o modificador `final`, sufixo `Widget`, parâmetros nomeados e construtor primário `const` quando elegível. Usar `const` no ponto de chamada quando as entradas permitirem. Componentes de fato compartilhados entre arquivos seguem a convenção pública existente.
3. **Transferir só a composição.** O filho lê tema no seu próprio `BuildContext` quando mantém acesso ao mesmo tema. O pai conserva controllers, nós de foco, Blocs e listeners que já possui e passa entradas ou callbacks explícitos. Uma classe `StatefulWidget` só é necessária quando o componente precisa de estado ou lifecycle próprio; promover todo componente interativo a `StatefulWidget` criaria ownership sem necessidade.
4. **Separar por alcance de revisão.** Dashboard valida a convenção; os dois fluxos de Expense são revisados separadamente; User é um lote; Metrics, Settings, Information e Root passam por varredura e podem agrupar os casos pontuais. Core fica para o final, pois sua composição é compartilhada por várias telas.

## Risks / Trade-offs

- Mudança no ponto da árvore onde se leem tema, `MediaQuery`, providers ou `Navigator` → conferir o escopo efetivo, preservando chaves e o parentesco exigido por widgets como `Expanded` e `Positioned`.
- Recriação de controller, reset indevido de estado ou duplicação de efeitos → manter donos, chaves e listeners existentes; conferir foco, rolagem, animações e as transições relevantes nos previews.
- Busca limitada a `_build*` → revisar declarações e pontos de composição por feature, incluindo mixins, funções auxiliares, getters e coleções de widgets que montam subárvores.

## Migration Plan

Atualizar a convenção no primeiro lote junto com o piloto. Validar cada lote com análise estática, testes existentes pertinentes e previews manuais dos estados afetados. Ao final, revisar os consumidores do Core e rodar a suíte completa. Cada lote deve ser revisável isoladamente; não há migração de dados ou etapa de publicação.
