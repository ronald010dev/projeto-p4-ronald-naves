# [P4-ETAPA-07] Implementação lógica

Autor: Ronald Naves Bonfim

A implementação em SWI-Prolog avalia pedidos de empréstimo da biblioteca.
Os fatos definem as prioridades e os valores aceitos. As regras relacionam
o pedido aos impedimentos e ao resultado final. Quando há vários impedimentos,
o motivo prioritário é aquele para o qual o Prolog não encontra outro
impedimento com número menor.

## Como executar

Na raiz do projeto, execute no terminal:

```sh
swipl -s logico/emprestimo.pl
```

Quando aparecer `?-`, digite uma consulta por vez, incluindo o ponto final.
Se o Prolog aguardar após uma resposta, use `;` para pedir outra solução
ou Enter para encerrar a consulta.

## Consultas

| Nº | Consulta | Resultado esperado | Explicação |
| --- | --- | --- | --- |
| 1 | `prioridade(Motivo, 1).` | `Motivo = leitor_inativo` | A variável `Motivo` recebe o valor do fato que tem prioridade 1. |
| 2 | `impedimento(pedido('2026-09-21', falso, 1, verdadeiro, 2, sem_reserva), Motivo).` | `Motivo = leitor_inativo` e, após `;`, `Motivo = emprestimo_atrasado` | O pedido tem dois impedimentos. O Prolog encontra o segundo por backtracking. |
| 3 | `impedimento_prioritario(pedido('2026-09-21', verdadeiro, 3, falso, 0, de_outro_leitor), Motivo).` | `Motivo = limite_atingido` | O limite tem prioridade sobre a falta de exemplares e a reserva de outro leitor. |
| 4 | `campos_validos(pedido('2026-09-21', verdadeiro, 3, falso, 2, sem_reserva)).` | `true.` | Três empréstimos ativos é um valor aceito na entrada, embora impeça um novo empréstimo. |
| 5 | `data_valida('2028-02-29', _).` | `true.` | A data existe porque 2028 é bissexto. |
| 6 | `data_valida('2026-02-29', _).` | `false.` | A data é inválida porque 2026 não é bissexto. |
| 7 | `data_devolucao('2026-12-25', Devolucao).` | `Devolucao = '2027-01-08'` | O prazo de 14 dias corridos atravessa a virada do ano. |
| 8 | `avaliar(pedido('2026-09-21', verdadeiro, 0, falso, 2, sem_reserva), Resultado).` | `Resultado = resultado('APROVADO', 'EMPRESTIMO_PERMITIDO', '2026-10-05')` | O pedido é válido, não há impedimentos e a devolução é calculada. |
| 9 | `avaliar(pedido('2026-09-21', falso, 1, verdadeiro, 2, sem_reserva), Resultado).` | `Resultado = resultado('NEGADO', 'LEITOR_INATIVO', sem_data)` | O cadastro inativo tem prioridade sobre o atraso. |
| 10 | `avaliar(pedido('2026-02-29', falso, 0, falso, 2, sem_reserva), Resultado).` | `Resultado = resultado('ENTRADA_INVALIDA', 'DADOS_INVALIDOS', sem_data)` | A data inválida é identificada antes de avaliar o cadastro do leitor. |

O átomo `sem_data` representa a ausência de data de devolução.