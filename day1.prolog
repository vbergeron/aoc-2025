:- module(day1, [run/1]).
:- use_module(library(dcg/basics)).
:- use_module(utils).

grammar(left(N))  --> "L", integer(N).
grammar(right(N)) --> "R", integer(N).

move_delta(left(N), Delta)  :- Delta is -N.
move_delta(right(N), Delta) :- Delta is  N.

normalize_move(Move, NormalizedDelta, Steps) :-
    move_delta(Move, Delta),
    NormalizedDelta is Delta rem 100,
    Steps           is abs(Delta //  100).

dial_normalized_move(Delta, 0, Position, 0) :-
    Position is Delta mod 100.

dial_normalized_move(Delta, Acc, Position, Crosses) :-
    Position is (Acc + Delta) mod 100,
    (   (Acc + Delta) >= 100  -> Crosses = 1
    ;   (Acc + Delta) =< 0    -> Crosses = 1
    ;                            Crosses = 0
    ).

loop([Head|Tail], Acc, Sum, Result) :-
    normalize_move(Head, Normalized, Cycles),
    dial_normalized_move(Normalized, Acc, NewAcc, Crosses),
    NewSum is Sum + Crosses + Cycles,
    loop(Tail, NewAcc, NewSum, Result).

loop([], _, Sum, Sum).

run(File) :-
    parse_file(File, grammar, Moves),
    loop(Moves, 50, 0, Result),
    writeln(Result).