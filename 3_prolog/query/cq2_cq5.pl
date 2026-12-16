% =====================================================================
% QUERY CQ2, CQ5 | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
% =====================================================================

% CQ2 (fakta): nomor, jam berangkat Gubeng, jam tiba Wonokromo untuk Supas.
% KA 475 does not stop at Wonokromo, so the second goal fails for it.
cq(2) :-
    judul('CQ2 (fakta) | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)',
          [perjalanan, berangkat_gubeng, tiba_wonokromo]),
    findall(B-[K, JB, JT],
            ( mengikuti_rute(K, 'Supas'),
              berhenti(K, 'Stasiun Surabaya Gubeng', U1, _, B),
              berhenti(K, 'Stasiun Wonokromo', U2, T, _), U2 > U1,
              jam(B, JB), jam(T, JT) ),
            L),
    keysort(L, Urut), forall(member(_-R, Urut), baris(R)).

% CQ5 (inferensi): rute paling awal tiba dengan maksimal satu kali ganti kendaraan.
cq(5) :-
    judul('CQ5 (inferensi) | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)',
          [rute, perjalanan, tiba, total_menit, jalan_kaki, tunggu]),
    skenario(A, B, Jam, N), kandidat(A, B, Jam, N, Ks),
    forall(member(k(Tiba, _, Nama, L), Ks),
           ( rincian(L, Jam, Tiba, Trip, Total, Jalan, Tunggu), jam(Tiba, T),
             baris([Nama, Trip, T, Total, Jalan, Tunggu]) )).

% rincian/7: splits the total time into riding, walking and waiting.
rincian(L, Jam, Tiba, Trip, Total, Jalan, Tunggu) :-
    findall(P, member(naik(P, _, _, _, _), L), Ps), atomic_list_concat(Ps, ' > ', Trip),
    aggregate_all(sum(M), member(jalan(_, M), L), Jalan),
    aggregate_all(sum(D), ( member(naik(_, _, _, X, Y), L), D is Y - X ), Naik),
    Total is Tiba - Jam, Tunggu is Total - Jalan - Naik.

% BEDA CQ5a: change the transfer limit with ONE argument; Cypher needs a new pattern.
beda(5) :-
    judul('BEDA CQ5: batas perpindahan sebagai argumen | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)',
          [maks_perpindahan, jumlah_pola, rute_terbaik, tiba]),
    skenario(A, B, Jam, _),
    forall(member(N, [0, 1, 2]),
           ( kandidat(A, B, Jam, N, Ks), length(Ks, J),
             ( Ks = [k(T0, _, Nama, _) | _] -> jam(T0, T) ; Nama = null, T = null ),
             baris([N, J, Nama, T]) )).

% BEDA CQ5b: sensitivity of the winner to the assumed transfer time at one stop.
beda(50) :-
    judul('BEDA CQ5: sensitivitas jeda pindah | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)',
          [berangkat, jeda_menit, rute_terbaik, tiba, tiba_lewat_kereta]),
    forall(( member(Jam, [420, 435]), member(Jeda, [2, 5, 10, 15]) ),
           setup_call_cleanup(
               ( retractall(jeda_pindah(_)), assertz(jeda_pindah(Jeda)) ),
               ( kandidat('Terminal Bratang', 'Stasiun Wonokromo', Jam, 1, Ks),
                 Ks = [k(T1, _, Nama, _) | _], jam(T1, J1), jam(Jam, J0),
                 once(( member(k(T2, _, Nm, _), Ks), sub_atom(Nm, 0, _, _, 'FD07') )), jam(T2, J2),
                 baris([J0, Jeda, Nama, J1, J2]) ),
               ( retractall(jeda_pindah(_)), assertz(jeda_pindah(2)) ))).
