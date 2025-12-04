:- module(utils, [parse_file/3]).

:- use_module(library(dcg/basics)).
:- use_module(library(readutil)).

:- meta_predicate parse_file(+, 1, -).

parse_file(File, Grammar, Terms) :-
    setup_call_cleanup(
        open(File, read, In),
        read_all_lines(In, Grammar, Terms),
        close(In)
    ).

read_all_lines(In, Grammar, Terms) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  Terms = []
    ;   parse_line(Line, Grammar, Term),
        Terms = [Term | Rest],
        read_all_lines(In, Grammar, Rest)
    ).

parse_line(Line, Grammar, Term) :-
    string_codes(Line, Codes),
    % Grammar may be module-qualified, e.g. day1:grammar
    strip_module(Grammar, M, P),   % M = day1, P = grammar
    Goal =.. [P, Term],            % Goal = grammar(Term)
    (   phrase(M:Goal, Codes)      % phrase(day1:grammar(Term), Codes)
    ->  true
    ;   throw(error(syntax_error(Line), _))
    ).