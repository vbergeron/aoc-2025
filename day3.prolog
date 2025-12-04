:- module(day3, []).

:- use_module(library(pio)).
:- use_module(library(dcg/basics)).

bank([]) --> [].
bank([H|T]) --> digit(D), { number_codes(H, [D]) }, bank(T).

banks([B|[]]) --> bank(B).
banks([B|Bs]) --> bank(B), "\n", banks(Bs).

mult_10(Elem, Acc, Res) :-
    Res is Acc * 10 + Elem.

base_10(Ds, X) :- foldl(mult_10, Ds, 0, X).

elem_joltage(Elem, PrevW, NextW) :-
    base_10(PrevW, PrevJ),
    subseq(PrevW, Sub, _), length(Sub, 11), 
    append(Sub, [Elem], W),
    base_10(W, NextJ),
    NextJ > PrevJ -> NextW = W ; NextW = PrevW.

bank_joltage(Bank, Value) :-
    append(Prefix, Rest, Bank), length(Prefix, 12),
    foldl(elem_joltage, Rest, Prefix, Final),
    base_10(Final, Value).

run(File, Result) :-
    phrase_from_file(banks(Banks), File),
    maplist(bank_joltage, Banks, Values),
    sum_list(Values, Result).