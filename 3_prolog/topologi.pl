% =====================================================================
% MODUL TOPOLOGI & KETERJANGKAUAN | Penanggung jawab: Kamal Zaky Adinata (5025241153)
% Stop order per route, rail segments, reachability with tabling.
% =====================================================================

% ---------- Urutan halte [S1] ----------
% halte_rute(Route, FirstIndex, Stops). FD03 (inbound) and FD11 are excerpts;
% FirstIndex keeps the original position so that travel times stay correct.
halte_rute('FD07', 0,
  ['Terminal Bratang', 'Ruko Barata Jaya', 'Pegadaian Bratang Binangun',
   'Maybank Bratang Binangun', 'Ngagel Jaya Tengah', 'Ngagel Jaya Utara',
   'Kalibokor Selatan', 'Menur', 'Manyar Airdas', 'Manyar Dukuh',
   'Manyar Sabrangan', 'Kertajaya', 'Kertajaya Masjid', 'Bank BTPN Kertajaya',
   'Flores', 'Biliton 2', 'Biliton 1', 'Sulawesi', 'Sumbawa', 'Raya Gubeng',
   'Taman Lansia', 'Ruko Gubeng', 'Banda', 'Halte Stasiun Gubeng Baru',
   'Sumatera', 'Monkasel', 'Pemuda', 'Yos Sudarso', 'Sedap Malam', 'Jimerto',
   'Jaksa Agung Suprapto', 'Monumen Jenderal Sudirman', 'Taman Prestasi',
   'Gondosuli', 'Kantor Dinas Pendidikan', 'Genteng Kali', 'Cak Durasim',
   'MPP Siola', 'Siola', 'Tunjungan', 'Embong Malang', 'Embong Malang 2',
   'Sindoro', 'Blauran', 'Pirngadi', 'SMKN 7', 'Graha Bunda PAUD', 'Gemblongan',
   'Alun-Alun Contong', 'Carikan', 'Penghela', 'Museum Dr. Soetomo', 'Koblen',
   'SMPN 43', 'Raden Saleh', 'Halte Stasiun Pasar Turi']).
halte_rute('FD11', 0,
  ['Terminal Bratang', 'Simpang Barata Jaya 1', 'Simpang Barata Jaya 2',
   'Hotel Narita Barata Jaya', 'Nginden', 'Nginden Kota', 'Manyar', 'Taman Flora']).
halte_rute('FD03', 55,
  ['Manyar', 'Taman Flora', 'UBAYA Ngagel', 'Ngagel Madya', 'Bilka',
   'Ngagel Jaya Selatan', 'Ngagel Jaya Barat', 'TMP Ngagel', 'Bung Tomo',
   'Marvel', 'Ngagel 1', 'Novotel', 'SPBU Ngagel', 'SDN Ngagel',
   'Halte Stasiun Wonokromo']).

% melayani(Route, Stop, Order): one fact per stop, generated from the lists.
melayani(R, H, U) :- halte_rute(R, Awal, Daftar), nth0(I, Daftar, H), U is Awal + I.
instance(H, 'Halte') :- setof(X, R^U^melayani(R, X, U), Semua), member(H, Semua).
asal(H, sumber, s1) :- instance(H, 'Halte').

% ---------- Stasiun dan segmen rel ----------
% petak(A, B, Source): adjacent commuter stops, served in BOTH directions.
petak('Stasiun Surabaya Kota', 'Stasiun Surabaya Gubeng', s3).
petak('Stasiun Surabaya Gubeng', 'Stasiun Wonokromo', s3).
petak('Stasiun Wonokromo', 'Stasiun Waru', s3).
petak('Stasiun Waru', 'Stasiun Gedangan', s3).
petak('Stasiun Gedangan', 'Stasiun Sidoarjo', s3).
petak('Stasiun Sidoarjo', 'Stasiun Tanggulangin', s3).
petak('Stasiun Tanggulangin', 'Stasiun Porong', s3).
petak('Stasiun Porong', 'Stasiun Bangil', s3).
petak('Stasiun Bangil', 'Stasiun Pasuruan', s3).
petak('Stasiun Pasuruan', 'Stasiun Probolinggo', s3).
petak('Stasiun Surabaya Gubeng', 'Stasiun Surabaya Pasarturi', s4).
petak('Stasiun Surabaya Pasarturi', 'Stasiun Tandes', s4).
petak('Stasiun Tandes', 'Stasiun Kandangan', s4).
petak('Stasiun Kandangan', 'Stasiun Indro', s4).

% segmen(From, To): directed rail segment. Two directions create a cycle.
segmen(A, B) :- petak(A, B, _).
segmen(A, B) :- petak(B, A, _).
instance(S, 'Stasiun') :- setof(X, Y^segmen(X, Y), Semua), member(S, Semua).
asal(S, sumber, s3) :- instance(S, 'Stasiun').

% ---------- Keterjangkauan rel ----------
% Tabling stores answers already found, so the cycle in segmen/2 terminates.
:- table jarak(_, _, min).
jarak(A, B, 1) :- segmen(A, B).
jarak(A, B, N) :- jarak(A, C, M), segmen(C, B), N is M + 1.

% terjangkau(From, To): transitive closure over one or more segments.
terjangkau(A, B) :- jarak(A, B, _), A \== B.
