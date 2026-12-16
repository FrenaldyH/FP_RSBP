% =====================================================================
% MODUL AKSESIBILITAS & GANGGUAN | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
% Recorded wheelchair access, disruptions, three-valued status.
% =====================================================================

% ---------- Akses kursi roda dan gangguan ----------
% akses(Entity, ya|tidak): only RECORDED statuses. No fact = not recorded.
:- dynamic akses/2.
akses('Jalur Lift Gubeng', ya).                  % simulasi

% gangguan(Name, AffectedEntity, FirstDay, LastDay), dates as YYYYMMDD.
:- dynamic gangguan/4.
gangguan('Lift Gubeng Ditutup', 'Jalur Lift Gubeng', 20261216, 20261216).   % simulasi
instance(G, 'GangguanAkses') :- gangguan(G, _, _, _).
asal(G, simulasi, '-') :- gangguan(G, _, _, _).

% ---------- Akses kursi roda: tiga nilai ----------
gangguan_aktif(X, Hari, G) :- gangguan(G, X, Mulai, Selesai), Hari >= Mulai, Hari =< Selesai.

% catatan_akses(Entity, Status): recorded directly, or inherited from the service class.
catatan_akses(X, S) :- akses(X, S).
catatan_akses(P, S) :-
    \+ akses(P, _), mengikuti_rute(P, R), mengoperasikan(L, R),
    instance(L, K), nilai_kelas(K, akses, S).

% status_akses(Entity, Day, Status): ya | tidak | belum_tercatat.
% An active disruption (exception) beats the recorded status. The status is computed
% first and unified last, so a call with a bound Status cannot skip a clause.
status_akses(X, Hari, Status) :-
    (   gangguan_aktif(X, Hari, _) -> S = tidak
    ;   catatan_akses(X, S0)       -> S = S0
    ;   S = belum_tercatat                       % negation as failure: nothing provable
    ),
    Status = S.

% unsur(Steps, Entity): every stop, trip and path a wheelchair user depends on.
unsur(Langkah, X) :-
    member(naik(P, Naik, Turun, _, _), Langkah), member(X, [Naik, P, Turun]).
unsur(Langkah, J) :- member(jalan(J, _), Langkah).

% status_rute(Steps, Day, Status): one 'tidak' rejects; otherwise one gap = uncertain.
status_rute(L, Hari, tidak) :- unsur(L, X), status_akses(X, Hari, tidak), !.
status_rute(L, Hari, belum_tercatat) :- unsur(L, X), status_akses(X, Hari, belum_tercatat), !.
status_rute(_, _, ya).

% jalur_gugur(Steps, Day, Reason): the disruption that rejects a route.
jalur_gugur(L, Hari, G) :- unsur(L, X), gangguan_aktif(X, Hari, G).
