% =====================================================================
% QUERY CQ6, CQ8 | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
% =====================================================================

% CQ6 (inferensi, pengecualian): pengguna kursi roda, sebelum dan saat lift ditutup.
cq(6) :-
    judul('CQ6 (pengecualian) | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)',
          [hari, rute, tiba, status_kursi_roda, penyebab_gugur]),
    skenario(A, B, Jam, N), kandidat(A, B, Jam, N, Ks),
    forall(( member(Hari, [20261215, 20261216]), member(k(Tiba, _, Nama, L), Ks) ),
           ( status_rute(L, Hari, S), jam(Tiba, T),
             ( jalur_gugur(L, Hari, G) -> true ; G = null ),
             baris([Hari, Nama, T, S, G]) )).

% CQ8 (informasi tidak lengkap): unsur kandidat CQ5 yang status aksesnya belum tercatat.
cq(8) :-
    judul('CQ8 (informasi tidak lengkap) | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)',
          [unsur, jenis, dipakai_rute]),
    unsur_tak_tercatat(Ks),
    sort(Ks, Unik),
    forall(member(X, Unik),
           ( aggregate_all(count, member(X, Ks), N), instance(X, K), baris([X, K, N]) )).

% unsur_tak_tercatat(List): one entry per (route, entity) pair without a status.
unsur_tak_tercatat(Ks) :-
    skenario(A, B, Jam, N), kandidat(A, B, Jam, N, Kand),
    findall(X, ( member(k(_, _, _, L), Kand),
                 setof(Y, unsur(L, Y), Ys), member(X, Ys),
                 status_akses(X, 20261215, belum_tercatat) ), Ks).

% BEDA CQ8: naive negation as failure treats "not recorded" as "not accessible".
beda(8) :-
    judul('BEDA CQ8: negasi naif | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)',
          [cara, dianggap_tidak_aksesibel]),
    findall(J, ( instance(J, 'JalurTransfer'), \+ akses(J, ya) ), L), length(L, N),
    baris(['\\+ akses(J, ya)', N]).
