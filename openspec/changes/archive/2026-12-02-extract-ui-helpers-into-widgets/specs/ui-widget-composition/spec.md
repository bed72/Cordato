# Composição de widgets da apresentação Flutter

## Purpose

Define como a apresentação do Cordato representa seus componentes visuais na árvore Flutter e como delimita visibilidade e ownership de estado em cada componente.

## ADDED Requirements

### Requirement: Composição por widgets

A apresentação Flutter SHALL representar cada trecho visual montado por um método auxiliar de produção por meio de uma classe de widget. Se o trecho apenas instancia um widget existente, a composição SHALL usar esse widget diretamente. A regra se aplica independentemente do nome do método e do tipo concreto, genérico ou anulável retornado.

#### Scenario: Trecho visual usado somente no arquivo pai
- **WHEN** um método auxiliar monta um trecho visual que só é consumido no próprio arquivo
- **THEN** o trecho é implementado por uma classe privada nesse mesmo arquivo
- **AND** os dados e callbacks necessários são recebidos por parâmetros explícitos

#### Scenario: Trecho compartilhado entre arquivos
- **WHEN** o mesmo componente visual tem consumidores em arquivos diferentes
- **THEN** os consumidores reutilizam o widget existente ou usam uma classe pública em arquivo próprio conforme as convenções da feature

#### Scenario: Delegação a widget existente
- **WHEN** o método apenas encaminha argumentos para um widget existente, sem montar um componente distinto
- **THEN** o ponto de composição instancia o widget existente diretamente
- **AND** nenhuma classe que apenas repasse os mesmos argumentos é adicionada

#### Scenario: Callbacks e operações auxiliares
- **WHEN** uma API exige um callback que retorna widget, ou um método trata um evento ou calcula um valor
- **THEN** o callback exigido e os métodos de lógica continuam sendo funções
- **AND** o callback compõe os widgets da interface sem delegar sua montagem a um método auxiliar

### Requirement: Tipo de widget segue o ownership de estado

Um componente extraído SHALL usar `StatelessWidget` quando depende apenas de entradas e do contexto. Ele SHALL usar `StatefulWidget` quando precisa manter estado próprio entre builds ou gerenciar o ciclo de vida de um recurso que ele possui. A extração por si só SHALL NOT transferir ownership.

#### Scenario: Componente sem estado próprio
- **WHEN** o componente exibe um texto, lê o tema ou dispara uma ação por callback sem manter estado próprio
- **THEN** ele usa `StatelessWidget` e lê as dependências ambientais no seu contexto de build, no mesmo escopo efetivo de antes

#### Scenario: Estado ou recurso mantido pelo pai
- **WHEN** a tela já possui um controller, um `FocusNode`, um Bloc ou outro recurso consumido pelo componente
- **THEN** a tela ou outro dono existente permanece responsável pelo ciclo de vida
- **AND** o componente recebe somente o recurso, os dados ou os callbacks de que precisa

#### Scenario: Recurso que já pertence ao componente
- **WHEN** o componente precisa preservar estado próprio entre builds ou possui um recurso que precisa inicializar e descartar
- **THEN** o componente usa `StatefulWidget` com ownership e descarte explícitos

### Requirement: Preservação do comportamento da interface

A extração SHALL preservar o comportamento visual e interativo dos trechos migrados, os contratos públicos existentes e as fronteiras entre camadas e features.

#### Scenario: Composição dependente de layout e identidade
- **WHEN** um trecho com chaves, contexto herdado, restrições de layout, foco ou rolagem é extraído
- **THEN** preserva-se a identidade necessária aos estados existentes e o escopo efetivo das dependências herdadas
- **AND** layout, foco, rolagem, semântica e comportamento acessível continuam equivalentes

#### Scenario: Estados e ações da tela
- **WHEN** o trecho participa de carregamento, estado vazio, falha, sucesso, animação ou navegação
- **THEN** os estados continuam apresentando o conteúdo e as ações correspondentes
- **AND** navegação, listeners e efeitos únicos conservam seus gatilhos e seu lifecycle

### Requirement: Convenção documentada

O Cordato SHALL documentar no guia de contribuição a composição por widgets, a exceção de visibilidade e arquivo para componentes locais e o critério de escolha entre widgets com e sem estado próprio.

#### Scenario: Contribuidor adiciona um componente visual local
- **WHEN** um componente é introduzido para uso exclusivo em um arquivo
- **THEN** o guia permite a classe privada no mesmo arquivo e mantém o padrão público em arquivo próprio para componentes usados entre arquivos
