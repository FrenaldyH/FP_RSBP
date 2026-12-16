# Sumber data

Penanggung jawab: Ahsin Khuluqil Karim (5025241063). Semua halaman diakses 13 Desember 2026.

Setiap individual di kedua model punya label asal:

| Label | Arti | Contoh |
|---|---|---|
| `sumber` | Diambil dari publikasi pada tabel di bawah | halte FD07, jam KA 477, tarif Supas |
| `turunan` | Dihitung dari angka yang dipublikasikan | jam bus di tiap halte |
| `simulasi` | Dibuat kelompok untuk menguji aturan | durasi jalan kaki, keberadaan dan penutupan lift Gubeng |

## Daftar sumber

Kode `s1` sampai `s10` sama dengan kode di modul Prolog (`3_prolog/*.pl`) dan property `sumber` di skrip `4_neo4j/0*.cypher`.

| Kode | Isi yang dipakai | Sumber |
|---|---|---|
| s1 | Urutan halte FD03, FD07, FD11; jam operasi 05.30–21.00; tarif umum Rp5.000; penumpang disabilitas gratis | [detikJatim, 12 Nov 2025](https://www.detik.com/jatim/berita/d-8207116/jadwal-rute-dan-tarif-wirawiri-suroboyo-terbaru-november-2025) |
| s2 | Nomor KA serta jam tiba dan berangkat di Gubeng dan Wonokromo (GAPEKA 2026) | 168Railway: [Gubeng](https://168railway.com/jadwal-stasiun/surabaya-gubeng), [Wonokromo](https://168railway.com/jadwal-stasiun/wonokromo) |
| s3 | Urutan stasiun Supas sampai Probolinggo | [Antara, 30 Sep 2024](https://m.antaranews.com/amp/berita/4367467/jadwal-commuter-line-surabaya-dan-sekitarnya); [Kompas, 13 Mar 2026](https://www.kompas.com/jawa-timur/read/2026/03/13/060000388/jadwal-commuter-line-supas-yang-kini-layani-surabaya-probolinggo) |
| s4 | Urutan stasiun Jenggala: Gubeng–Pasarturi–Tandes–Kandangan–Indro | [Kompas TV, 8 Jan 2026](https://www.kompas.tv/info-publik/642497/jadwal-krl-wilayah-8-surabaya-dan-sekitarnya-pada-januari-2026) |
| s5 | FD07 menempuh 45–60 menit; jarak antarbus di lapangan 12–20 menit | [Widyarti & Supriyatno, Jurnal Mitrans Unesa 4(1), Apr 2026](https://journal.unesa.ac.id/index.php/mitrans/article/view/50733) |
| s6 | Tiket terintegrasi dua jam antara feeder dan Suroboyo Bus | [Pemkot Surabaya, 2 Agu 2024](https://surabaya.go.id/id/berita/22727/penumpang-feeder-wira-wiri-terus-bertambah-dishub-surabaya-segera-tambah-rute-di-akhir-tahun-2024) |
| s7 | Semua Suroboyo Bus punya ramp; untuk WiraWiri hanya disebut kursi prioritas | [Pikiran Rakyat, Des 2026](https://jatim.pikiran-rakyat.com/jawa-timur/pr-37410593320/hari-disabilitas-internasional-2026-menilik-keterhubungan-trotoar-bus-dan-gedung-publik-di-surabaya) |
| s8 | Tarif Supas Rp6.000 | [keretaapikita](https://keretaapikita.com/jadwal-dan-harga-tiket-ka-komuter-surabaya-pasuruan/) |
| s9 | Tarif Dhoho 0–47 km Rp10.000; keberadaan Suroboyo Bus R1 | Dealls: [Dhoho](https://dealls.com/pengembangan-karir/rute-dhoho-penataran), [Suroboyo Bus](https://dealls.com/pengembangan-karir/rute-suroboyo-bus) |
| s10 | Tarif Penataran mulai Rp10.000 | [Jelajah Blitar](https://jelajahblitar.com/ka-penataran/) |

Sumber pendukung:

- GAPEKA 2026 berlaku sejak 1 Desember 2026: [detikJatim](https://www.detik.com/jatim/berita/d-8739830/jadwal-kereta-api-berubah-mulai-awal-desember-2026).
- Jam Supas di s2 sama dengan [keretaapikita](https://keretaapikita.com/jadwal-kereta-api-komuter-surabaya-porong/) yang diperbarui 1 Desember 2026.
- FD07 terhubung ke Stasiun Gubeng Baru: [Pemkot Surabaya](https://surabaya.go.id/id/berita/10384/feeder-wirawiri-suroboyo-buka-layanan-dua-rute-baru).
- Cara memodelkan jalur pejalan kaki sebagai objek sendiri: [GTFS Pathways](https://gtfs.org/documentation/schedule/examples/pathways/).

## Angka turunan

Jam bus bukan jadwal resmi. WiraWiri tidak menerbitkan jam per halte, jadi kelompok menghitungnya:

1. FD07 punya 56 halte, berarti 55 segmen.
2. Waktu tempuhnya 45–60 menit. Nilai tengahnya 52,5 menit.
3. Laju per segmen = 52,5 ÷ 55 = 21/22 menit, dibulatkan ke atas di setiap halte.
4. FD03 dan FD11 memakai laju yang sama karena tidak ada pengukuran tersendiri.
5. Bus pertama berangkat 05.30, lalu setiap 15 menit. Angka 15 berada di dalam rentang 12–20 menit dari s5.

Contoh: FD07 berangkat 07.00. Halte Stasiun Gubeng Baru ada di urutan ke-23, jadi 23 × 21/22 = 21,95, dibulatkan menjadi 22 menit. Bus tiba 07.22.

## Angka simulasi

| Data | Nilai | Alasan |
|---|---|---|
| Jalan kaki halte–stasiun | 5 menit untuk tiap jalur | Belum diukur di lapangan |
| Jeda pindah di halte yang sama | 2 menit | Diuji juga dengan 5, 10, dan 15 menit |
| Akses jalur lift Gubeng | `ya` | Diperlukan agar penutupannya bermakna |
| Penutupan lift Gubeng | 16 Desember 2026 | Skenario CQ6 |

## Data yang sengaja dibiarkan kosong

| Data | Alasan |
|---|---|
| Akses kursi roda WiraWiri, halte, stasiun, kereta, dan dua jalur transfer lain | Tidak ada sumber yang menyatakannya per unit atau per titik. Dipakai CQ8 |
| Tarif Jenggala dan Arjonegoro | Tidak ditemukan di sumber yang dibuka. CQ9 menjawab "tarif belum tercatat" |
| Akses lift Pasar Turi dan Wonokromo | Tidak ditemukan |

## Keterbatasan

- Situs resmi Commuter Line tidak merespons dan PDF jadwal KAI Commuter dilindungi pemeriksaan anti-bot. Jadwal karena itu diambil dari dua sumber sekunder yang saling cocok.
- Jadwal Februari 2025 yang disebut di proposal sudah tidak berlaku, sehingga diganti GAPEKA 2026.
- Urutan halte FD03 dan FD11 hanya potongan yang dipakai pada skenario Bratang–Wonokromo.
- Keberadaan rute Suroboyo Bus R1 hanya dilihat dari cuplikan hasil pencarian. Rute ini tidak dipakai untuk menjawab CQ mana pun.
- Jam kereta bisa berubah. Cek ulang s2 sebelum data dipakai di luar tugas ini.
