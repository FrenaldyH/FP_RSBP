% =====================================================================
% MODUL LAYANAN, HIERARKI & TARIF | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)
% Classes with default/exception values, services and routes, fares.
% Class names are identical to the :Class nodes in 4_neo4j/00_schema.cypher.
% =====================================================================

% ---------- Hierarki kelas ----------
% subkelas(Sub, Super): direct IS_A link between two classes.
subkelas('AngkutanJalan', 'Layanan').
subkelas('AngkutanRel', 'Layanan').
subkelas('BusKota', 'AngkutanJalan').
subkelas('Feeder', 'AngkutanJalan').
subkelas('KeretaLokal', 'AngkutanRel').

subkelas('Halte', 'Pemberhentian').
subkelas('Stasiun', 'Pemberhentian').

subkelas('RuteAngkutanJalan', 'Rute').
subkelas('RuteKeretaLokal', 'Rute').
subkelas('RuteBusKota', 'RuteAngkutanJalan').   
subkelas('RuteFeeder', 'RuteAngkutanJalan').

% Trip classes are DEFINED by the route a trip follows (see termasuk/2 below),
% so no trip is ever asserted as a 'PerjalananFeeder'.
subkelas('PerjalananFeeder', 'Perjalanan').
subkelas('PerjalananKeretaLokal', 'Perjalanan').

% atribut_kelas(Class, Attribute, Value): default inherited by subclasses.
% A value on a closer class overrides the farther one (exception).
atribut_kelas('Layanan', integrasi, tidak).      % default: every service has its own fare
atribut_kelas('AngkutanJalan', integrasi, ya).   % exception: feeder + Suroboyo Bus are integrated [S6]
atribut_kelas('BusKota', akses, ya).             % all Suroboyo Bus units have a ramp [S7]
% 'Feeder' has NO 'akses' value on purpose: no source records it (CQ8).

% ---------- Layanan dan rute ----------
% instance(Individual, Class): direct INSTANCE_OF link.
instance('WiraWiri Suroboyo', 'Feeder').
instance('Suroboyo Bus', 'BusKota').
instance('Commuter Line', 'KeretaLokal').

% rute(Route, RouteClass, Service, Source)
rute('FD03', 'RuteFeeder', 'WiraWiri Suroboyo', s1).
rute('FD07', 'RuteFeeder', 'WiraWiri Suroboyo', s1).
rute('FD11', 'RuteFeeder', 'WiraWiri Suroboyo', s1).
rute('SB R1', 'RuteBusKota', 'Suroboyo Bus', s9).
rute('Supas', 'RuteKeretaLokal', 'Commuter Line', s2).
rute('Dhoho', 'RuteKeretaLokal', 'Commuter Line', s2).
rute('Penataran', 'RuteKeretaLokal', 'Commuter Line', s2).
rute('Jenggala', 'RuteKeretaLokal', 'Commuter Line', s2).
rute('Arjonegoro', 'RuteKeretaLokal', 'Commuter Line', s2).

instance(R, Kelas) :- rute(R, Kelas, _, _).
mengoperasikan(Layanan, R) :- rute(R, _, Layanan, _).
asal(R, sumber, S) :- rute(R, _, _, S).
asal('WiraWiri Suroboyo', sumber, s1).
asal('Suroboyo Bus', sumber, s7).
asal('Commuter Line', sumber, s2).

% ---------- Aturan tarif ----------
% tarif(Rule, ServiceOrRoute, Profile, Rupiah, WindowMinutes, Source)
% WindowMinutes = 0 means no free transfer window.
tarif('Tarif WiraWiri Umum', 'WiraWiri Suroboyo', 'Penumpang Umum', 5000, 120, s6).
tarif('Tarif Suroboyo Bus Umum', 'Suroboyo Bus', 'Penumpang Umum', 5000, 120, s6).
tarif('Tarif WiraWiri Disabilitas', 'WiraWiri Suroboyo', 'Pengguna Kursi Roda', 0, 120, s1).
tarif('Tarif Supas', 'Supas', 'Penumpang Umum', 6000, 0, s8).
tarif('Tarif Dhoho 0-47 km', 'Dhoho', 'Penumpang Umum', 10000, 0, s9).
tarif('Tarif Penataran Minimum', 'Penataran', 'Penumpang Umum', 10000, 0, s10).
% No fare source was found for Jenggala and Arjonegoro: left unrecorded.
instance(T, 'AturanTarif') :- tarif(T, _, _, _, _, _).
asal(T, sumber, S) :- tarif(T, _, _, _, _, S).

instance('Penumpang Umum', 'ProfilPenumpang').
instance('Pengguna Kursi Roda', 'ProfilPenumpang').
asal('Penumpang Umum', sumber, s1).
asal('Pengguna Kursi Roda', sumber, s1).

% ---------- Hierarki dan inheritance ----------
% leluhur(Class, Ancestor): reflexive-transitive closure of subkelas/2 (recursive).
leluhur(K, K).
leluhur(K, L) :- subkelas(K, Induk), leluhur(Induk, L).

% mengikuti_rute(Trip, Route): functional, every trip follows one route.
mengikuti_rute(P, R) :- kereta(P, R).
mengikuti_rute(P, R) :- bus(P, R, _).
instance(P, 'Perjalanan') :- mengikuti_rute(P, _).

% termasuk(Individual, Class): membership, direct, inherited, or by definition.
termasuk(X, K) :- instance(X, K0), leluhur(K0, K).
termasuk(P, 'PerjalananFeeder') :- mengikuti_rute(P, R), termasuk(R, 'RuteFeeder').
termasuk(P, 'PerjalananKeretaLokal') :- mengikuti_rute(P, R), termasuk(R, 'RuteKeretaLokal').

% nilai_kelas(Class, Attribute, Value): the closest class that defines it wins.
nilai_kelas(K, A, V) :- atribut_kelas(K, A, V).
nilai_kelas(K, A, V) :- \+ atribut_kelas(K, A, _), subkelas(K, Induk), nilai_kelas(Induk, A, V).

% ---------- Tarif ----------
% integrasi_berlaku(ServiceA, ServiceB, MinutesSincePayment)
% Assumption: the two-hour limit is inclusive (minute 120 still counts).
integrasi_berlaku(L1, L2, Menit) :-
    terintegrasi(L1), terintegrasi(L2),
    tarif(_, L1, 'Penumpang Umum', _, Jendela, _), Menit =< Jendela.
terintegrasi(L) :- instance(L, K), nilai_kelas(K, integrasi, ya).

% tarif_perjalanan(Route, Service, Profile, Rupiah): route fare, else service fare.
tarif_perjalanan(R, _, Profil, Rp) :- tarif(_, R, Profil, Rp, _, _), !.
tarif_perjalanan(_, L, Profil, Rp) :- tarif(_, L, Profil, Rp, _, _).

% biaya(Steps, Profile, Total): Total is 'belum_tercatat' if any fare is missing.
biaya(Langkah, Profil, Total) :-
    findall(P-Brk, member(naik(P, _, _, Brk, _), Langkah), Naik),
    bayar(Naik, Profil, belum, 0, Total), !.
biaya(_, _, belum_tercatat).

% bayar/5: walks through the boardings, remembering the last paid ticket.
bayar([], _, _, Total, Total).
bayar([P-Brk | Sisa], Profil, Tiket, Acc, Total) :-
    mengikuti_rute(P, R), mengoperasikan(L, R),
    (   Tiket = tiket(L0, T0), Lama is Brk - T0, integrasi_berlaku(L0, L, Lama)
    ->  bayar(Sisa, Profil, Tiket, Acc, Total)                 % free transfer
    ;   tarif_perjalanan(R, L, Profil, Rp), Acc1 is Acc + Rp,
        bayar(Sisa, Profil, tiket(L, Brk), Acc1, Total)
    ).

% ---------- Penjelasan ----------
% jelaskan(Steps): prints every step and the rule behind the fare.
jelaskan(Langkah) :-
    forall(member(X, Langkah), jelaskan_langkah(X)),
    biaya(Langkah, 'Penumpang Umum', B), format("  Biaya umum: ~w~n", [B]),
    (   Langkah = [naik(P1, _, _, B1, _) | Sisa], member(naik(P2, _, _, B2, _), Sisa),
        layanan(P1, L1), layanan(P2, L2), Lama is B2 - B1
    ->  (   integrasi_berlaku(L1, L2, Lama)
        ->  format("  Tiket terintegrasi: ~w -> ~w, menit ke-~w <= 120~n", [L1, L2, Lama])
        ;   format("  Tanpa integrasi: ~w -> ~w, bayar lagi~n", [L1, L2]) )
    ;   true ).
jelaskan_langkah(naik(P, A, B, T1, T2)) :-
    jam(T1, J1), jam(T2, J2), format("  ~w naik ~w di ~w, turun ~w ~w~n", [J1, P, A, B, J2]).
jelaskan_langkah(jalan(J, M)) :- format("  Jalan kaki lewat ~w, ~w menit~n", [J, M]).
layanan(P, L) :- mengikuti_rute(P, R), mengoperasikan(L, R).
