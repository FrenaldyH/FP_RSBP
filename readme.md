# Sistem Transit Multimoda Surabaya

Final Project RSBP kelas E, Kelompok 8. Penanggung jawab file ini: Frenaldy Bestabba Hasugian (5025241156).

Proyek ini menjawab pertanyaan seperti: *"Saya di Terminal Bratang pukul 07.00. Rute mana yang paling cepat sampai di Stasiun Wonokromo, dan apakah bisa dilewati kursi roda?"* Jawabannya dibuat dua kali, dengan SWI-Prolog dan dengan Neo4j, supaya kedua cara menyimpan pengetahuan itu bisa dibandingkan.

Baca file ini dari atas kalau Anda baru mulai. Asal data ada di [2_data/sumber.md](2_data/sumber.md).

## 1. Menjalankan

Yang dibutuhkan: Docker. SWI-Prolog yang terpasang di laptop lebih nyaman untuk demo (`sudo apt install swi-prolog`, atau pemasang Windows dari swi-prolog.org). Di Windows, jalankan perintah `bash` lewat Git Bash atau WSL.

**Periksa semuanya sekaligus** (sekitar satu menit):

```bash
bash 5_uji/uji.sh
```

Baris terakhir harus berbunyi `SEMUA PEMERIKSAAN LOLOS`. Skrip ini juga menyalakan Neo4j dan memuat datanya.

**Prolog secara interaktif:**

```bash
swipl 3_prolog/transit.pl
# tanpa memasang SWI-Prolog:
docker run --rm -it -v "$PWD":/fp -w /fp swipl:stable swipl 3_prolog/transit.pl
```

```prolog
?- cq(5).      % cq(1) sampai cq(9)
?- beda(4).    % perbedaan antarmodel: beda(4), beda(5), beda(50), beda(8)
?- make.       % muat ulang setelah file .pl diubah
```

**Neo4j:** buka http://localhost:7474, masuk dengan `neo4j` / `transit2026` (hanya untuk container lokal). Salin satu query dari `4_neo4j/query/`, lalu jalankan. Kalau memakai Neo4j Desktop atau AuraDB, jalankan dulu kelima skrip `4_neo4j/00_schema.cypher` sampai `04_aksesibilitas.cypher` **berurutan sesuai nomornya**. Skrip yang lebih akhir mencari node buatan skrip sebelumnya, dan kalau urutannya salah, datanya tidak terbuat tanpa pesan error.

## 2. Isi folder

| Folder | Isi |
|---|---|
| `1_proposal/` | Proposal yang sudah dikumpulkan |
| `2_data/` | Asal setiap data |
| `3_prolog/` | Model Prolog. `transit.pl` memuat semua file lain |
| `4_neo4j/` | Model Neo4j, query, dan tangkapan layar |
| `5_uji/` | Pengujian otomatis kedua model |
| `6_laporan/`, `7_slide/` | Laporan dan slide |

Pengetahuan dibagi menjadi empat modul per irisan domain. Setiap modul dipegang satu anggota di kedua model:

| Modul | Prolog | Neo4j | CQ | Penanggung jawab |
|---|---|---|---|---|
| Layanan, hierarki & tarif | `layanan_tarif.pl` | `01_layanan_tarif.cypher` | 3, 7, 9 | Riyannizaar (CQ9 bersama Frenaldy) |
| Topologi & keterjangkauan | `topologi.pl` | `02_topologi.cypher` | 1, 4 | Kamal |
| Jadwal, transfer & rute | `jadwal.pl` | `03_jadwal.cypher` | 2, 5, 9 | Frenaldy |
| Aksesibilitas & gangguan | `aksesibilitas.pl` | `04_aksesibilitas.cypher` | 6, 8 | Ahsin |

File bersama: `3_prolog/transit.pl` (pemuat semua modul) dan `4_neo4j/00_schema.cypher` (constraint dan kelas inti). Di setiap folder `query/`, file diberi nama sesuai CQ yang dimuatnya (misalnya `cq1_cq4`), dan pemiliknya tertulis di kepala file serta di judul setiap query. File `.txt` di sebelahnya adalah hasil yang dibuat `uji.sh`.

## 3. Konsep dari nol

### Fakta dan aturan

**Fakta** adalah hal yang langsung dicatat: "KA 477 mengikuti rute Supas". **Aturan** menghasilkan pengetahuan baru dari fakta: "kalau suatu perjalanan mengikuti rute feeder, perjalanan itu adalah perjalanan feeder".

Hasil dari aturan disebut **inferensi**. Pada CQ3, tidak ada satu pun catatan bahwa `FD07-0700` adalah PerjalananFeeder. Sistem menyimpulkannya.

### Kelas, individu, dan pewarisan

**Kelas** adalah jenis (Feeder). **Individu** adalah benda nyatanya (WiraWiri Suroboyo). Sifat yang ditulis di kelas induk berlaku juga untuk turunannya.

```
Layanan (integrasi: tidak)
├── AngkutanJalan (integrasi: ya)
│   ├── BusKota (akses: ya)   ← Suroboyo Bus
│   └── Feeder                ← WiraWiri Suroboyo
└── AngkutanRel
    └── KeretaLokal           ← Commuter Line
```

Suroboyo Bus tidak punya catatan integrasi. Sistem naik satu tingkat ke AngkutanJalan dan menemukan `ya`. Commuter Line naik sampai Layanan dan menemukan `tidak`. Aturannya: **nilai dari kelas terdekat yang menang**. Nilai umum di atas disebut *default*, nilai yang menimpanya disebut *exception*.

### Rekursi

Aturan yang memanggil dirinya sendiri:

```prolog
leluhur(K, K).
leluhur(K, L) :- subkelas(K, Induk), leluhur(Induk, L).
```

Bayangkan menaiki tangga: naik satu anak tangga, lalu ulangi dari situ. Dengan dua baris ini hierarki sedalam apa pun tertangani. Di Cypher, hal yang sama ditulis `[:IS_A*0..]`, artinya "ikuti panah IS_A nol kali atau lebih".

### Siklus dan tabling

Kereta bisa ke Wonokromo lalu kembali ke Gubeng. Rekursi biasa akan bolak-balik selamanya. **Tabling** (`:- table`) membuat Prolog mencatat jawaban yang sudah ditemukan sehingga tidak menghitungnya lagi.

Cypher tidak berputar karena satu panah tidak boleh dilewati dua kali dalam satu lintasan.

### Belum tercatat bukan berarti tidak

Ini bagian yang paling sering ditanyakan. Misalkan tidak ada catatan apakah Jalur Wonokromo bisa dilewati kursi roda.

- Prolog memakai **closed world**: yang tidak bisa dibuktikan dianggap salah. `\+ akses(J, ya)` akan berhasil, sehingga jalur itu terlihat "tidak bisa dilewati". Cara kerja `\+` ini disebut *negation as failure*.
- Cypher memakai **null**. Pertanyaan `j.akses <> 'ya'` menghasilkan null, bukan benar, sehingga jalur itu menghilang dari hasil tanpa peringatan.

Dua-duanya keliru. Karena itu status kami ada tiga: `ya`, `tidak`, dan `belum_tercatat`.

## 4. Membaca hasilnya

| CQ | Pertanyaan | Hasil | Arti |
|---|---|---|---|
| 1 | Urutan halte FD07 | 56 halte | Pindah ke kereta di Gubeng Baru (urutan 23) atau Pasar Turi (55) |
| 2 | Jadwal Supas | KA 477, 479, 481 | KA 475 tidak muncul karena tidak berhenti di Wonokromo |
| 3 | Perjalanan feeder | 10 perjalanan | Disimpulkan dari rutenya |
| 4 | Stasiun terjangkau dari Gubeng | 14 stasiun | Terjauh Probolinggo, 9 segmen |
| 5 | Rute paling awal tiba | FD11 > FD03, 07.26 | Kereta tercepat tiba 07.58 |
| 6 | Lift Gubeng ditutup | 4 rute gugur | FD11 > FD03 tersisa, aksesnya belum tercatat |
| 7 | Integrasi tarif | 90 ya, 120 ya, 130 tidak | Commuter Line tidak ikut integrasi |
| 8 | Akses yang belum tercatat | 14 unsur | Kolom `dipakai_rute` menunjukkan berapa rute yang terdampak |
| 9 | Rute termurah | FD11 > FD03, Rp5.000 | Bus kedua gratis karena tiket masih berlaku |

Contoh membaca satu baris CQ5:

```
"FD07 > Dhoho", "FD07-0700 > KA 437", "07.58", 58, 5, 24
```

Naik FD07 pukul 07.00, sampai Gubeng 07.22, jalan kaki 5 menit, menunggu KA 437 selama 24 menit, lalu tiba 07.58. Totalnya 58 menit.

**Mengapa kereta kalah?** Waktu di kendaraan hanya beda 10 menit (29 dan 19). Yang membuatnya jauh adalah menunggu: 24 menit dibanding 2 menit.

## 5. Latihan modifikasi langsung

Dosen akan meminta satu fakta, individu, atau aturan baru, lalu hasilnya dijelaskan. Tiga contoh ini sudah dicoba di kedua model oleh `uji.sh`.

Setelah mengubah file Prolog, simpan lalu ketik `?- make.`

### Fakta baru: Jalur Wonokromo juga ditutup

Prolog, di `aksesibilitas.pl` tepat di bawah `gangguan('Lift Gubeng Ditutup', ...)`:

```prolog
gangguan('Jalur Wonokromo Ditutup', 'Jalur Wonokromo', 20261216, 20261216).
```

Neo4j:

```cypher
MATCH (c:Class {name: 'GangguanAkses'}), (j:Individual {name: 'Jalur Wonokromo'})
MERGE (g:Individual {name: 'Jalur Wonokromo Ditutup'}) SET g.mulai = 20261216, g.selesai = 20261216
MERGE (g)-[:INSTANCE_OF]->(c)
MERGE (j)-[:TERDAMPAK_GANGGUAN]->(g);
```

Jalankan CQ6. FD11 > FD03 pada 16 Desember berubah menjadi `tidak`, karena jalur itu dipakai untuk berjalan ke stasiun. Tanggal 15 tidak berubah karena gangguannya belum aktif.

### Individu baru: KA 999

Prolog, di `jadwal.pl`, masing-masing di kelompok `kereta(...)` dan `jadwal(...)`:

```prolog
kereta('KA 999', 'Supas').
jadwal('KA 999', 'Stasiun Surabaya Gubeng', 1, 7:26, 7:28).
jadwal('KA 999', 'Stasiun Wonokromo', 2, 7:35, 7:36).
```

Neo4j (446 berarti 07.26, dihitung 7 × 60 + 26):

```cypher
MATCH (c:Class {name: 'Perjalanan'}), (r:Individual {name: 'Supas'}),
      (g:Individual {name: 'Stasiun Surabaya Gubeng'}), (w:Individual {name: 'Stasiun Wonokromo'})
MERGE (p:Individual {name: 'KA 999'})
MERGE (p)-[:INSTANCE_OF]->(c)
MERGE (p)-[:MENGIKUTI_RUTE]->(r)
MERGE (p)-[:BERHENTI_DI {urutan: 1, tiba: 446, berangkat: 448}]->(g)
MERGE (p)-[:BERHENTI_DI {urutan: 2, tiba: 455, berangkat: 456}]->(w);
```

Jalankan CQ5. FD07 > Supas naik ke urutan dua dengan tiba 07.35. Pemenangnya tetap, karena 07.26 masih lebih awal. Kereta ini terkejar karena penumpang sampai di peron pukul 07.27.

### Aturan baru: kereta lokal ikut integrasi

Prolog, di `layanan_tarif.pl` bersama `atribut_kelas` lain:

```prolog
atribut_kelas('KeretaLokal', integrasi, ya).
```

Neo4j:

```cypher
MATCH (c:Class {name: 'KeretaLokal'}) SET c.integrasi = 'ya';
```

Jalankan CQ7. Commuter Line menjadi `ya`, dan `kelas_sumber` berubah dari Layanan ke KeretaLokal. Nilai yang lebih dekat menimpa default.

### Mengembalikan

Di Prolog, hapus baris yang ditambah lalu `?- make.` Di Neo4j:

```cypher
MATCH (n:Individual) WHERE n.name IN ['KA 999', 'Jalur Wonokromo Ditutup'] DETACH DELETE n;
MATCH (c:Class {name: 'KeretaLokal'}) REMOVE c.integrasi;
```

## 6. Pertanyaan yang mungkin muncul

**Hasil kedua model sama. Lalu apa bedanya?**
Cara menjawab dan biaya mengubahnya. Batas perpindahan di Prolog adalah satu angka. Di query Cypher kami, batas itu ditulis sebagai bentuk pola di empat query.

**Mana yang lebih baik?**
Untuk domain ini Prolog, karena keputusannya bergantung pada aturan bertingkat. Neo4j lebih baik jika pertanyaannya menelusuri jaringan, datanya besar, atau perlu dilihat sebagai gambar.

**Mengapa jalur transfer menjadi node, bukan relasi?**
Gangguan harus bisa menunjuk ke jalur itu. Di Neo4j, relasi tidak bisa menjadi tujuan relasi lain.

**Mengapa Cypher tidak terjebak siklus?**
Satu relasi hanya boleh dipakai sekali dalam satu lintasan. Untuk CQ4 mesin bahkan memangkas pencariannya, yang terlihat dengan `PROFILE` sebagai `VarLengthExpand(Pruning,BFS)`.

**Apakah Cypher tidak bisa mengulang langkah?**
Bisa, dengan *quantified path pattern* `{1,2}`. Versi yang kami coba ada di `query/cq2_cq5.cypher`. Angkanya tidak bisa diganti parameter, dan versi itu hanya mencakup pindah di halte yang sama.

**Apakah jam busnya asli?**
Tidak. Jam bus dihitung dari waktu tempuh FD07 45–60 menit. Kesimpulan CQ5 tetap sama di seluruh rentang itu.

**Mengapa lift ditutup tidak mengubah pemenang CQ5?**
Pemenangnya tidak lewat Gubeng. Yang berubah adalah pilihan bagi pengguna kursi roda: semua rute kereta gugur.

**Bagaimana tahu kedua model benar-benar sama?**
`uji.sh` membandingkan seluruh individu, hierarki, jadwal, dan hasil CQ baris demi baris. Saat satu jam sengaja diubah satu menit, pengujiannya gagal seperti seharusnya.

## 7. Kalau ada masalah

| Gejala | Penyebab dan solusi |
|---|---|
| `Cannot connect to the Docker daemon` | Docker belum menyala |
| `port is already allocated` | Neo4j lain memakai port 7474 atau 7687. Hentikan dulu yang itu |
| Hasil Prolog tidak berubah setelah diedit | File belum disimpan, atau `?- make.` belum dijalankan |
| `Clauses of ... are not together` | Fakta baru diletakkan jauh dari kelompoknya. Pindahkan ke dekat fakta sejenis |
| Neo4j menolak sandi | Container lama memakai sandi lain. Cek dengan `docker ps` |
