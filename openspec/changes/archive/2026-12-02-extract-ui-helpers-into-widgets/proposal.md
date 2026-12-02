# Proposal

## Why

Métodos que montam partes da interface aparecem em várias features do Cordato. Representar essas partes na árvore como widgets torna explícitos seus parâmetros e o contexto em que leem tema e outras dependências. Uma convenção comum permite fazer a migração em lotes revisáveis.

## What Changes

- Substituir métodos auxiliares que montam trechos da interface por composição direta de widgets, extraindo classes privadas no mesmo arquivo para componentes locais.
- Adotar `StatelessWidget` por padrão e `StatefulWidget` quando o componente precisar de estado local ou possuir um recurso com ciclo de vida próprio.
- Fazer a migração por feature, começando pelo Dashboard, separando cadastro/edição e listagem em Expense e deixando Core em um lote próprio.
- Registrar a exceção para widgets privados no `AGENTS.md` e documentar a convenção na arquitetura.

## Capabilities

### New Capabilities

- `ui-widget-composition`: Convenção verificável de composição de widgets, visibilidade e ownership de estado na apresentação Flutter.

### Modified Capabilities

Nenhuma. A mudança estabelece uma convenção de implementação; o comportamento do produto permanece o mesmo.

## Impact

Código de apresentação Flutter em `lib/features/`, orientação de contribuição e arquitetura. A extração preserva os contratos públicos existentes, ownership de Blocs, rotas, persistência, dependências e comportamento visual e interativo.
