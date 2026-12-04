prioridade(leitor_inativo, 1).
prioridade(emprestimo_atrasado, 2).
prioridade(limite_atingido, 3).
prioridade(sem_exemplar, 4).
prioridade(reservado_para_outro, 5).
impedimento(Pedido, leitor_inativo) :-
    Pedido = pedido(_, falso, _, _, _, _).
    impedimento(Pedido, emprestimo_atrasado) :-
    Pedido = pedido(_, _, _, verdadeiro, _, _).
    impedimento(Pedido, limite_atingido) :-
    Pedido = pedido(_, _, 3, _, _, _).

impedimento(Pedido, sem_exemplar) :-
    Pedido = pedido(_, _, _, _, 0, _).

impedimento(Pedido, reservado_para_outro) :-
    Pedido = pedido(_, _, _, _, _, de_outro_leitor).
    impedimento_prioritario(Pedido, Motivo) :-
    impedimento(Pedido, Motivo),
    prioridade(Motivo, Numero),
    \+ (
        impedimento(Pedido, OutroMotivo),
        prioridade(OutroMotivo, OutroNumero),
        OutroNumero < Numero
    ).
    booleano(verdadeiro).
booleano(falso).

reserva_valida(sem_reserva).
reserva_valida(do_proprio_leitor).
reserva_valida(de_outro_leitor).

campos_validos(pedido(_, Ativo, Emprestimos, Atraso, Exemplares, Reserva)) :-
    booleano(Ativo),
    integer(Emprestimos),
    between(0, 3, Emprestimos),
    booleano(Atraso),
    integer(Exemplares),
    between(0, 999, Exemplares),
    reserva_valida(Reserva).
    :- use_module(library(date)).

data_valida(Data, Instante) :-
    atom(Data),
    atomic_list_concat([AnoTexto, MesTexto, DiaTexto], '-', Data),
    parte_decimal(AnoTexto, 4, Ano),
    parte_decimal(MesTexto, 2, Mes),
    parte_decimal(DiaTexto, 2, Dia),
    between(1, 9999, Ano),
    between(1, 12, Mes),
    between(1, 31, Dia),
    date_time_stamp(date(Ano, Mes, Dia, 0, 0, 0, 0, 'UTC', false), Instante),
    stamp_date_time(Instante, date(Ano, Mes, Dia, _, _, _, _, _, _), 'UTC').

parte_decimal(Texto, Tamanho, Numero) :-
    atom_codes(Texto, Codigos),
    length(Codigos, Tamanho),
    maplist(digito_decimal, Codigos),
    number_codes(Numero, Codigos).

digito_decimal(Codigo) :-
    between(0'0, 0'9, Codigo).

    prazo_dias(14).

data_devolucao(Data, Devolucao) :-
    data_valida(Data, Instante),
    prazo_dias(Dias),
    InstanteDevolucao is Instante + Dias * 86400,
    stamp_date_time(InstanteDevolucao,
                    date(Ano, Mes, Dia, _, _, _, _, _, _), 'UTC'),
    format(atom(Devolucao), '~`0t~d~4+-~`0t~d~2+-~`0t~d~2+', [Ano, Mes, Dia]).

    pedido_valido(Pedido) :-
    ground(Pedido),
    Pedido = pedido(Data, _, _, _, _, _),
    campos_validos(Pedido),
    data_valida(Data, _).

avaliar(Pedido, resultado('ENTRADA_INVALIDA', 'DADOS_INVALIDOS', sem_data)) :-
    nonvar(Pedido),
    \+ pedido_valido(Pedido).

avaliar(Pedido, resultado('NEGADO', CodigoMotivo, sem_data)) :-
    pedido_valido(Pedido),
    impedimento_prioritario(Pedido, Motivo),
    upcase_atom(Motivo, CodigoMotivo).

avaliar(Pedido, resultado('APROVADO', 'EMPRESTIMO_PERMITIDO', Devolucao)) :-
    pedido_valido(Pedido),
    \+ impedimento(Pedido, _),
    Pedido = pedido(Data, _, _, _, _, _),
    data_devolucao(Data, Devolucao).