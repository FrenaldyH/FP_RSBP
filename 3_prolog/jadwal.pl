% =====================================================================
% MODUL JADWAL, TRANSFER & RUTE | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
% Train timetable, derived bus times, walking paths, route search.
% =====================================================================

% ---------- Jadwal kereta GAPEKA 2026 [S2] ----------
% kereta(Trip, Route); jadwal(Trip, Station, Order, Arrive, Depart) as Hour:Minute.
kereta('KA 475', 'Supas').
kereta('KA 467', 'Arjonegoro').
kereta('KA 485', 'Jenggala').
kereta('KA 437', 'Dhoho').
kereta('KA 455', 'Penataran').
kereta('KA 477', 'Supas').
kereta('KA 499', 'Jenggala').
kereta('KA 479', 'Supas').
kereta('KA 481', 'Supas').

% KA 475 passes Wonokromo without stopping, so it has only one entry.
jadwal('KA 475', 'Stasiun Surabaya Gubeng', 1, 2:26, 2:28).
jadwal('KA 467', 'Stasiun Surabaya Gubeng', 1, 6:52, 6:55).
jadwal('KA 467', 'Stasiun Wonokromo', 2, 7:02, 7:05).
jadwal('KA 485', 'Stasiun Surabaya Gubeng', 1, 7:10, 7:13).
jadwal('KA 485', 'Stasiun Wonokromo', 2, 7:19, 7:21).
jadwal('KA 437', 'Stasiun Surabaya Gubeng', 1, 7:48, 7:51).
jadwal('KA 437', 'Stasiun Wonokromo', 2, 7:58, 8:01).
jadwal('KA 455', 'Stasiun Surabaya Gubeng', 1, 8:11, 8:16).
jadwal('KA 455', 'Stasiun Wonokromo', 2, 8:23, 8:32).
jadwal('KA 477', 'Stasiun Surabaya Gubeng', 1, 8:35, 8:38).
jadwal('KA 477', 'Stasiun Wonokromo', 2, 8:45, 8:51).
jadwal('KA 499', 'Stasiun Surabaya Gubeng', 1, 8:56, 9:08).
jadwal('KA 499', 'Stasiun Wonokromo', 2, 9:15, 9:25).
jadwal('KA 479', 'Stasiun Surabaya Gubeng', 1, 13:13, 13:15).
jadwal('KA 479', 'Stasiun Wonokromo', 2, 13:22, 13:25).
jadwal('KA 481', 'Stasiun Surabaya Gubeng', 1, 18:48, 18:51).
jadwal('KA 481', 'Stasiun Wonokromo', 2, 18:58, 19:05).
asal(K, sumber, s2) :- kereta(K, _).

% ---------- Perjalanan bus (TURUNAN, bukan jadwal resmi) ----------
% bus(Trip, Route, DepartureFromFirstStop). First service 05.30 [S1],
% assumed headway 15 minutes (observed: 12-20) [S5].
bus('FD07-0700', 'FD07', 7:00).
bus('FD07-0715', 'FD07', 7:15).
bus('FD07-0730', 'FD07', 7:30).
bus('FD11-0700', 'FD11', 7:00).
bus('FD11-0715', 'FD11', 7:15).
bus('FD11-0730', 'FD11', 7:30).
bus('FD03-0615', 'FD03', 6:15).
bus('FD03-0630', 'FD03', 6:30).
bus('FD03-0645', 'FD03', 6:45).
bus('FD03-0700', 'FD03', 7:00).
asal(B, turunan, s5) :- bus(B, _, _).

% Pace: FD07 takes 45-60 minutes end to end [S5]; midpoint 52.5 minutes
% over 55 segments = 21/22 minute per segment. Applied to FD03 and FD11 too.
laju(21, 22).

% ---------- Jalur transfer pejalan kaki (durasi SIMULASI) ----------
% jalur(Path, Stop, Station, Minutes): walkable in both directions.
jalur('Jalur Lift Gubeng', 'Halte Stasiun Gubeng Baru', 'Stasiun Surabaya Gubeng', 5).
jalur('Jalur Wonokromo', 'Halte Stasiun Wonokromo', 'Stasiun Wonokromo', 5).
jalur('Jalur Pasar Turi', 'Halte Stasiun Pasar Turi', 'Stasiun Surabaya Pasarturi', 5).
instance(J, 'JalurTransfer') :- jalur(J, _, _, _).
asal(J, simulasi, '-') :- jalur(J, _, _, _).

% Minutes needed to change vehicles at one and the same stop (simulasi).
:- dynamic jeda_pindah/1.
jeda_pindah(2).

% ---------- Jadwal ----------
menit(J:M, T) :- T is J * 60 + M.

% berhenti(Trip, Stop, Order, Arrive, Depart) in minutes after midnight.
berhenti(P, S, U, Tiba, Berangkat) :-
    jadwal(P, S, U, T, B), menit(T, Tiba), menit(B, Berangkat).
berhenti(P, H, U, T, T) :-                       % bus: start + order * pace, rounded up
    bus(P, R, Mulai), menit(Mulai, M0), melayani(R, H, U),
    laju(A, B), T is M0 + (U * A + B - 1) // B.

% ---------- Pencarian rute ----------
% pindah(Alight, Board, Minutes, Path): same stop, or walk along a transfer path.
pindah(H, H, Menit, '-') :- jeda_pindah(Menit).
pindah(A, B, Menit, J) :- jalan(A, B, Menit, J).
jalan(A, B, Menit, J) :- jalur(J, A, B, Menit).
jalan(A, B, Menit, J) :- jalur(J, B, A, Menit).

% rute_ke(From, To, EarliestTime, MaxTransfers, Arrival, Steps)
% Steps = [naik(Trip, Board, Alight, Depart, Arrive), jalan(Path, Minutes), ...]
rute_ke(Dari, Tujuan, Jam, N, Tiba, [naik(P, Dari, Turun, Brk, Tb) | Sisa]) :-
    N >= 0,
    berhenti(P, Dari, U1, _, Brk), Brk >= Jam,
    berhenti(P, Turun, U2, Tb, _), U2 > U1,
    lanjut(Turun, Tujuan, Tb, N, P, Tiba, Sisa).

% lanjut/7: arrived, walk to the destination, or change vehicle (recursive).
lanjut(Tujuan, Tujuan, Tb, _, _, Tb, []).
lanjut(Turun, Tujuan, Tb, _, _, Tiba, [jalan(J, M)]) :-
    jalan(Turun, Tujuan, M, J), Tiba is Tb + M.
lanjut(Turun, Tujuan, Tb, N, P, Tiba, Langkah) :-
    N > 0, N1 is N - 1,
    pindah(Turun, Naik, M, J), Siap is Tb + M,
    rute_ke(Naik, Tujuan, Siap, N1, Tiba, Sisa),
    Sisa = [naik(P2, _, _, _, _) | _], P2 \== P,
    ( J == '-' -> Langkah = Sisa ; Langkah = [jalan(J, M) | Sisa] ).

% pola_rute(Steps, Name): route names joined, e.g. 'FD11 > FD03'.
pola_rute(Langkah, Nama) :-
    findall(R, (member(naik(P, _, _, _, _), Langkah), mengikuti_rute(P, R)), Rs),
    atomic_list_concat(Rs, ' > ', Nama).

% kandidat(From, To, Time, MaxTransfers, Candidates): the earliest option for
% every route pattern, sorted by arrival. Ties: earliest first alighting.
kandidat(Dari, Tujuan, Jam, N, Kandidat) :-
    findall(Nama-k(Tiba, Turun1, Nama, L),
            ( rute_ke(Dari, Tujuan, Jam, N, Tiba, L), pola_rute(L, Nama),
              L = [naik(_, _, _, _, Turun1) | _] ),
            Semua),
    findall(Nama, member(Nama-_, Semua), Ns), sort(Ns, Pola),
    findall(K, ( member(Nama, Pola), findall(X, member(Nama-X, Semua), Xs),
                 msort(Xs, [K | _]) ), Terbaik),
    msort(Terbaik, Kandidat).

% ---------- Skenario bersama ----------
% skenario(From, To, EarliestTime, MaxTransfers): shared by CQ5, CQ6, CQ8, CQ9.
skenario('Terminal Bratang', 'Stasiun Wonokromo', 420, 1).      % 420 = 07.00
