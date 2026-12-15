% =====================================================================
% SISTEM TRANSIT MULTIMODA SURABAYA - model rule-based (SWI-Prolog)
% Kelompok 8 | Pemuat bersama (Tahap 0), penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
% Each domain module and query file names its own owner in its header.
% Source codes [S1]..[S10] are explained in 2_data/sumber.md.
% Every individual has an origin label: sumber | turunan | simulasi.
% 
% Muat semua  : swipl 3_prolog/transit.pl
% Jalankan CQ : ?- cq(5).     (cq(1) sampai cq(9))
% Muat ulang  : ?- make.      (after editing any .pl file)
% =====================================================================

:- use_module(library(lists)).
:- use_module(library(apply)).
:- multifile instance/2, asal/3, cq/1, beda/1.
% instance/2 and asal/3 are spread over the modules, cq/1 and beda/1 over the query files.
:- discontiguous instance/2, asal/3, cq/1, beda/1.

% ---------- Modul domain, one per member ----------
:- include(layanan_tarif).     % Riyannizaar
:- include(topologi).          % Kamal
:- include(jadwal).            % Frenaldy
:- include(aksesibilitas).     % Ahsin

% ---------- Keluaran (shared output helpers) ----------
% jam(Minutes, Text): 445 -> '07.25'.
jam(T, Teks) :- J is T // 60, M is T mod 60, format(atom(Teks), "~|~`0t~d~2+.~|~`0t~d~2+", [J, M]).

% baris(List): prints one row in the same format as cypher-shell --format plain.
baris(Nilai) :- maplist(sel, Nilai, Teks), atomic_list_concat(Teks, ', ', B), writeln(B).
sel(X, X) :- number(X), !.
sel(null, 'NULL') :- !.
sel(X, T) :- format(atom(T), '"~w"', [X]).

% judul(Text, Columns): block heading plus the column names.
judul(Teks, Kolom) :-
    format("== ~w~n", [Teks]), atomic_list_concat(Kolom, ', ', K), writeln(K).

% ---------- Query CQ ----------
:- include('query/cq1_cq4').
:- include('query/cq2_cq5').
:- include('query/cq3_cq7').
:- include('query/cq6_cq8').
:- include('query/cq9').

% Clear stored tabling answers on every (re)load; otherwise ?- make. keeps old results.
:- abolish_all_tables.
