:- module(day2, []).

:- use_module(library(pio)).
:- use_module(library(dcg/basics)).

range(range(Start, End)) --> integer(Start), "-", integer(End).

ranges([R|[]]) --> range(R).
ranges([R|Rs]) --> range(R), ",", ranges(Rs).

list_repeat(_, 0, _).

list_repeat(List, N, Result) :-
    append(List, Rest, Result),
    N1 is N - 1,
    list_repeat(List, N1, Rest).

list_silly(List) :-
    prefix(Prefix, List), length(List, N), length(Prefix, X),
    X > 0, X < N, N mod X =:= 0,
    Times is N // X,
    list_repeat(Prefix, Times, List).

silly_value(Value, Value) :-
    number_string(Value, Str),
    string_chars(Str, Chars),
    list_silly(Chars).

silly_value(_, 0).

range_value(range(Start, End), Total) :-
    numlist(Start, End, Numbers),
    maplist(silly_value, Numbers, Values),
    sum_list(Values, Total).

run(File, Result) :-
    phrase_from_file(ranges(Ranges), File),
    maplist(range_value, Ranges, Values),
    sum_list(Values, Result).