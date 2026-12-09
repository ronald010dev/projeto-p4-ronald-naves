# [P4-ETAPA-08] Comparação entre funcional e lógico

Autor: Ronald Naves Bonfim

As duas implementações avaliam pedidos de empréstimo da biblioteca. Cada pedido pode ser aprovado, negado ou considerado inválido. A comparação a seguir mostra como a versão funcional em Java e a versão lógica em Prolog chegam a essas respostas.

## 1. Representação

No Java, o pedido é representado pelo `record Solicitacao`, com campos nomeados e tipados. A data usa `LocalDate`, a situação do leitor usa `boolean` e a quantidade de empréstimos ativos usa `int`. A resposta é um `record Resultado`, cuja data de devolução é representada por `Optional<LocalDate>`.

No Prolog, o pedido é representado pelo termo `pedido(Data, Ativo, Emprestimos, Atraso, Exemplares, Reserva)`. A posição indica o significado de cada argumento. A regra de leitor inativo, por exemplo, usa `pedido(_, falso, _, _, _, _)` para verificar o segundo campo por unificação. A resposta é um termo `resultado(Status, Motivo, DataDevolucao)`, com `sem_data` quando não há devolução.

## 2. Controle

No Java, o programador define a sequência de transformações. `converter` valida o texto de entrada e tenta produzir uma `Solicitacao`. `DECIDIR` chama `avaliar` quando a conversão tem sucesso ou produz `ENTRADA_INVALIDA` quando ela falha. `formatar` transforma o resultado em texto.

No Prolog, o programador declara as condições para cada resposta de `avaliar/2`. Por exemplo, a aprovação exige um pedido válido, ausência de impedimentos e uma data de devolução calculada. O mecanismo do Prolog tenta satisfazer os objetivos da consulta, usando a ordem das cláusulas e das condições escritas no código.

## 3. Busca

No Java, `avaliar` aplica as funções da lista `REGRAS` com `map`, passa adiante somente os motivos presentes com `flatMap(Optional::stream)` e usa `findFirst()` para selecionar o primeiro. A posição de cada função na lista define sua prioridade.

No Prolog, `impedimento(Pedido, Motivo)` permite buscar os motivos por backtracking. No teste com leitor inativo e empréstimo atrasado, a consulta devolveu primeiro `leitor_inativo` e, ao pedir outra solução, devolveu `emprestimo_atrasado`. A relação `impedimento_prioritario/2` usa `\+` para aceitar um motivo quando a busca por outro impedimento de número menor falha.

## 4. Recursão

A decisão de empréstimo em Java percorre a lista de regras com `Stream` e `findFirst()`, sem chamada recursiva explícita. Na versão em Prolog, os predicados que identificam os impedimentos também não se chamam recursivamente. O Prolog explora as cláusulas disponíveis por backtracking. A recursão estudada na Aula 24 poderia ser usada, por exemplo, em uma extensão que percorresse uma lista de pedidos.

## 5. Determinismo

No Java, a mesma entrada produz o mesmo resultado. Quando há vários bloqueios, `findFirst()` seleciona um só, de acordo com a ordem da lista.

No Prolog, uma consulta a `impedimento/2` pode devolver zero, um ou vários motivos para o mesmo pedido. Já `avaliar/2`, quando recebe um pedido concreto, devolve um único resultado final segundo as condições de validação e prioridade.

## 6. Legibilidade

No Java, nomes como `leitorAtivo` e `exemplaresDisponiveis` tornam os campos fáceis de identificar. A sequência de conversão, decisão e formatação ajuda a acompanhar o caminho da entrada até a saída.

No Prolog, as cláusulas de `impedimento/2` deixam visível a condição de cada bloqueio. Por exemplo, o padrão com `0` no campo de exemplares expressa diretamente a falta de estoque. Para ler esse padrão, é preciso conhecer a ordem dos argumentos de `pedido/6` e o significado de `_`.

## 7. Manutenção

Para adicionar um novo impedimento no Java, a condição e o código do motivo podem ser incluídos com `criarRegra` na posição adequada da lista `REGRAS`. A busca com `findFirst()` continua funcionando com a nova ordem.

No Prolog, a mudança exige uma cláusula em `impedimento/2` e um fato correspondente em `prioridade/2`. Isso permite consultar o novo impedimento individualmente ou junto dos outros. Para mudar somente a prioridade de uma regra existente, o Java exige reorganizar a lista e o Prolog exige ajustar os números dos fatos, mantendo a ordem desejada.

## 8. Expressividade

O Java funcional expressa bem a transformação de um texto em uma resposta formatada. `Optional` representa tanto a possibilidade de falha na conversão quanto a ausência de uma data de devolução. Para pedidos aprovados, `plusDays(14)` expressa diretamente o cálculo do prazo.

O Prolog expressa bem perguntas sobre as relações do problema. A mesma base permite consultar quais impedimentos se aplicam, qual deles tem prioridade e qual é o resultado final do pedido. Essas perguntas usam predicados diferentes sobre as mesmas regras da biblioteca.

## 9. Conclusão

O Java funcional foi mais direto para organizar o processamento completo de uma entrada de texto e gerar uma única resposta. O Prolog deu mais flexibilidade para examinar os impedimentos separadamente e entender por que um deles prevalece. Para acompanhar o caminho da entrada até a saída, a composição de funções do Java deixa as etapas visíveis. Para investigar um pedido com vários bloqueios, a consulta do Prolog permite explorar os motivos antes de consultar a decisão final.