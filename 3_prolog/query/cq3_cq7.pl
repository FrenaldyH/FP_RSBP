% =====================================================================
% QUERY CQ3, CQ7 | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)
% =====================================================================

% CQ3 (inferensi): perjalanan feeder berdasarkan rutenya, dan hierarki rutenya.
cq(3) :-
    judul('CQ3 (inferensi) | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)',
          [perjalanan, rute, hierarki_rute]),
    findall([P, R, J],
            ( termasuk(P, 'PerjalananFeeder'), mengikuti_rute(P, R), instance(R, K),
              jalur_kelas(K, 'RuteAngkutanJalan', Ks), atomic_list_concat(Ks, ' > ', J) ),
            L),
    sort(L, Urut), forall(member(X, Urut), baris(X)).

% jalur_kelas(Class, Ancestor, Path): the IS_A path, kept for the explanation.
jalur_kelas(K, K, [K]).
jalur_kelas(K, L, [K | Sisa]) :- subkelas(K, Induk), jalur_kelas(Induk, L, Sisa).

% CQ7 (inferensi, default dan exception): integrasi tarif setelah membayar feeder.
% 'kelas_sumber' is the closest class that defines 'integrasi'.
cq(7) :-
    judul('CQ7 (inferensi) | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)',
          [lanjut_dengan, menit, kelas_sumber, integrasi]),
    forall(member(L-Menit, ['Suroboyo Bus'-90, 'Suroboyo Bus'-120, 'Suroboyo Bus'-130,
                            'Commuter Line'-90]),
           ( instance(L, K), kelas_sumber(K, integrasi, Sumber),
             ( integrasi_berlaku('WiraWiri Suroboyo', L, Menit) -> V = ya ; V = tidak ),
             baris([L, Menit, Sumber, V]) )).

% kelas_sumber(Class, Attribute, Origin): where the inherited value comes from.
kelas_sumber(K, A, K) :- atribut_kelas(K, A, _), !.
kelas_sumber(K, A, S) :- subkelas(K, Induk), kelas_sumber(Induk, A, S).
