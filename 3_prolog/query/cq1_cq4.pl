% =====================================================================
% QUERY CQ1, CQ4 | Penanggung jawab: Kamal Zaky Adinata (5025241153)
% =====================================================================

% CQ1 (fakta): urutan halte FD07 Bratang-Pasar Turi dan titik pindah ke kereta.
cq(1) :-
    judul('CQ1 (fakta) | Penanggung jawab: Kamal Zaky Adinata (5025241153)',
          [urutan, pemberhentian, pindah_ke]),
    forall(melayani('FD07', H, U),
           ( ( jalur(_, H, S, _) -> true ; S = null ), baris([U, H, S]) )).

% CQ4 (inferensi, transitif): stasiun terjangkau dari Gubeng lewat segmen rel.
cq(4) :-
    judul('CQ4 (inferensi) | Penanggung jawab: Kamal Zaky Adinata (5025241153)',
          [stasiun, jarak_segmen]),
    G = 'Stasiun Surabaya Gubeng',
    findall(N-S, ( terjangkau(G, S), jarak(G, S, N) ), L),
    sort(L, Urut), forall(member(N-S, Urut), baris([S, N])).

% BEDA CQ4: the same closure WITHOUT tabling loops forever on the Gubeng <-> Wonokromo
% cycle. The inference limit stops it so that the demo can finish.
beda(4) :-
    judul('BEDA CQ4: rekursi tanpa tabling | Penanggung jawab: Kamal Zaky Adinata (5025241153)',
          [versi, hasil]),
    call_with_inference_limit(
        findall(S, naif('Stasiun Surabaya Gubeng', S), _), 100000, Hasil),
    ( Hasil == inference_limit_exceeded -> T = 'tidak selesai (siklus)' ; T = selesai ),
    baris(['tanpa tabling', T]),
    findall(S, terjangkau('Stasiun Surabaya Gubeng', S), L), length(L, N),
    format(atom(T2), 'selesai, ~w stasiun', [N]), baris(['dengan tabling', T2]).

naif(A, B) :- segmen(A, B).
naif(A, B) :- segmen(A, C), naif(C, B).
