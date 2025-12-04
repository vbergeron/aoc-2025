:- module(day4, []).

:- use_module(library(pio)).
:- use_module(library(dcg/basics)).

grid(Rows) --> rows(0, Rows).

rows(X, [Head])      --> row(X, 0, Head).
rows(X, [Head|Tail]) --> row(X, 0, Head), "\n", { X1 is X + 1 }, rows(X1, Tail).

row(X, Y, Coords)         --> ".", { Y1 is Y + 1 }, row(X, Y1, Coords).
row(X, Y, [(X,Y)|Coords]) --> "@", { Y1 is Y + 1 }, row(X, Y1, Coords).
row(_, _, []) --> [].

point_plus((X1, Y1), (X2, Y2), (XR, YR)) :- plus(X1, X2, XR), plus(Y1, Y2, YR).

deltas_prv([(-1, -1), (-1, 0), (-1, 1)]).
deltas_mid([( 0, -1),          ( 0, 1)]).
deltas_nxt([( 1, -1), ( 1, 0), ( 1, 1)]).

points_prv(P, Result) :- deltas_prv(Deltas), maplist(point_plus(P), Deltas, Result).
points_mid(P, Result) :- deltas_mid(Deltas), maplist(point_plus(P), Deltas, Result).
points_nxt(P, Result) :- deltas_nxt(Deltas), maplist(point_plus(P), Deltas, Result).

score_prv(Points, P, Score) :- points_prv(P, Ps), intersection(Points, Ps, Is), length(Is, Score).
score_mid(Points, P, Score) :- points_mid(P, Ps), intersection(Points, Ps, Is), length(Is, Score).
score_nxt(Points, P, Score) :- points_nxt(P, Ps), intersection(Points, Ps, Is), length(Is, Score).

score_point_neighbors((Prv, Mid, Nxt), P) :-
    score_prv(Prv, P, SPrv),
    score_mid(Mid, P, SMid),
    score_nxt(Nxt, P, SNxt),
    Score is SPrv + SMid + SNxt,
    Score < 4.

score_row_neighbors((Prv, Mid, Nxt), Ps) :-
    findall(P, (member(P, Mid), score_point_neighbors((Prv, Mid, Nxt), P)), Ps).

neighbors([Prev, Cur|Rest], [([],Prev,Cur)|Result])    :- neighbors(Prev, Cur, Rest, Result).
neighbors(Prev, Cur, [Next|Rest], [(Prev,Cur,Next)|R]) :- neighbors(Cur, Next, Rest, R).
neighbors(Prev, Cur, [], [(Prev,Cur, [])]).

grid_row_exclude(Deletes, Row, Result) :-
    subtract(Row, Deletes, Result).

step_grid(Grid, GridOut) :-
    neighbors(Grid, Contexts),
    maplist(score_row_neighbors, Contexts, Ps),
    flatten(Ps, Excludes),
    Excludes \= [] -> (maplist(grid_row_exclude(Excludes), Grid, G0), step_grid(G0, GridOut)); GridOut = Grid.

grid_size(Grid, Size) :-
    maplist(length, Grid, Sizes),
    sum_list(Sizes, Size).

grid_eval(Grid0, Score) :-
    step_grid(Grid0, Grid1),
    grid_size(Grid0, S1),
    grid_size(Grid1, S2),
    Score is S1 - S2.



