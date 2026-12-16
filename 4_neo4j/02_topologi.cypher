// =====================================================================
// MODUL TOPOLOGI & KETERJANGKAUAN | Penanggung jawab: Kamal Zaky Adinata (5025241153)
// Run order: 00_schema -> 01_layanan_tarif -> 02_topologi -> 03_jadwal -> 04_aksesibilitas.
// Later files MATCH nodes made by earlier ones, and a MATCH that finds nothing fails silently.
// Safe to re-run: every node and relationship is created with MERGE.
// =====================================================================

// ---------- Urutan halte [S1] ----------
// 'awal' keeps the original position of an excerpt (FD03 inbound starts at 55).
UNWIND [
  {rute: 'FD07', awal: 0, halte: [
    'Terminal Bratang', 'Ruko Barata Jaya', 'Pegadaian Bratang Binangun',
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
    'SMPN 43', 'Raden Saleh', 'Halte Stasiun Pasar Turi']},
  {rute: 'FD11', awal: 0, halte: [
    'Terminal Bratang', 'Simpang Barata Jaya 1', 'Simpang Barata Jaya 2',
    'Hotel Narita Barata Jaya', 'Nginden', 'Nginden Kota', 'Manyar', 'Taman Flora']},
  {rute: 'FD03', awal: 55, halte: [
    'Manyar', 'Taman Flora', 'UBAYA Ngagel', 'Ngagel Madya', 'Bilka',
    'Ngagel Jaya Selatan', 'Ngagel Jaya Barat', 'TMP Ngagel', 'Bung Tomo',
    'Marvel', 'Ngagel 1', 'Novotel', 'SPBU Ngagel', 'SDN Ngagel',
    'Halte Stasiun Wonokromo']}
] AS x
MATCH (r:Individual {name: x.rute}), (c:Class {name: 'Halte'})
UNWIND range(0, size(x.halte) - 1) AS i
MERGE (h:Individual {name: x.halte[i]}) SET h.asal = 'sumber', h.sumber = 's1'
MERGE (h)-[:INSTANCE_OF]->(c)
MERGE (r)-[m:MELAYANI]->(h) SET m.urutan = x.awal + i;

// ---------- Stasiun dan segmen rel [S3][S4] ----------
// Each pair is served in both directions, so the graph contains cycles.
UNWIND [
  ['Stasiun Surabaya Kota', 'Stasiun Surabaya Gubeng'],
  ['Stasiun Surabaya Gubeng', 'Stasiun Wonokromo'],
  ['Stasiun Wonokromo', 'Stasiun Waru'],
  ['Stasiun Waru', 'Stasiun Gedangan'],
  ['Stasiun Gedangan', 'Stasiun Sidoarjo'],
  ['Stasiun Sidoarjo', 'Stasiun Tanggulangin'],
  ['Stasiun Tanggulangin', 'Stasiun Porong'],
  ['Stasiun Porong', 'Stasiun Bangil'],
  ['Stasiun Bangil', 'Stasiun Pasuruan'],
  ['Stasiun Pasuruan', 'Stasiun Probolinggo'],
  ['Stasiun Surabaya Gubeng', 'Stasiun Surabaya Pasarturi'],
  ['Stasiun Surabaya Pasarturi', 'Stasiun Tandes'],
  ['Stasiun Tandes', 'Stasiun Kandangan'],
  ['Stasiun Kandangan', 'Stasiun Indro']
] AS x
MATCH (c:Class {name: 'Stasiun'})
MERGE (a:Individual {name: x[0]}) SET a.asal = 'sumber', a.sumber = 's3'
MERGE (b:Individual {name: x[1]}) SET b.asal = 'sumber', b.sumber = 's3'
MERGE (a)-[:INSTANCE_OF]->(c)
MERGE (b)-[:INSTANCE_OF]->(c)
MERGE (a)-[:SEGMEN_KE]->(b)
MERGE (b)-[:SEGMEN_KE]->(a);
