// =====================================================================
// MODUL JADWAL, TRANSFER & RUTE | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
// Run order: 00_schema -> 01_layanan_tarif -> 02_topologi -> 03_jadwal -> 04_aksesibilitas.
// Later files MATCH nodes made by earlier ones, and a MATCH that finds nothing fails silently.
// Safe to re-run: every node and relationship is created with MERGE.
// =====================================================================

// ---------- Jadwal kereta GAPEKA 2026 [S2] ----------
// Times are minutes after midnight, written as hour*60+minute.
// KA 475 passes Wonokromo without stopping, so it has only one BERHENTI_DI.
UNWIND [
  {ka: 'KA 475', rute: 'Supas',      gubeng: [2*60+26, 2*60+28],   wonokromo: null},
  {ka: 'KA 467', rute: 'Arjonegoro', gubeng: [6*60+52, 6*60+55],   wonokromo: [7*60+2, 7*60+5]},
  {ka: 'KA 485', rute: 'Jenggala',   gubeng: [7*60+10, 7*60+13],   wonokromo: [7*60+19, 7*60+21]},
  {ka: 'KA 437', rute: 'Dhoho',      gubeng: [7*60+48, 7*60+51],   wonokromo: [7*60+58, 8*60+1]},
  {ka: 'KA 455', rute: 'Penataran',  gubeng: [8*60+11, 8*60+16],   wonokromo: [8*60+23, 8*60+32]},
  {ka: 'KA 477', rute: 'Supas',      gubeng: [8*60+35, 8*60+38],   wonokromo: [8*60+45, 8*60+51]},
  {ka: 'KA 499', rute: 'Jenggala',   gubeng: [8*60+56, 9*60+8],    wonokromo: [9*60+15, 9*60+25]},
  {ka: 'KA 479', rute: 'Supas',      gubeng: [13*60+13, 13*60+15], wonokromo: [13*60+22, 13*60+25]},
  {ka: 'KA 481', rute: 'Supas',      gubeng: [18*60+48, 18*60+51], wonokromo: [18*60+58, 19*60+5]}
] AS x
MATCH (c:Class {name: 'Perjalanan'}), (r:Individual {name: x.rute})
MERGE (p:Individual {name: x.ka}) SET p.asal = 'sumber', p.sumber = 's2'
MERGE (p)-[:INSTANCE_OF]->(c)
MERGE (p)-[:MENGIKUTI_RUTE]->(r)
WITH p, x
UNWIND [['Stasiun Surabaya Gubeng', 1, x.gubeng], ['Stasiun Wonokromo', 2, x.wonokromo]] AS s
WITH p, s WHERE s[2] IS NOT NULL
MATCH (st:Individual {name: s[0]})
MERGE (p)-[b:BERHENTI_DI]->(st)
SET b.urutan = s[1], b.tiba = s[2][0], b.berangkat = s[2][1];

// ---------- Perjalanan bus (TURUNAN) [S5] ----------
// time = start + order * 21/22 minute, rounded up (integer division in Cypher).
UNWIND [
  ['FD07-0700', 'FD07', 7*60], ['FD07-0715', 'FD07', 7*60+15], ['FD07-0730', 'FD07', 7*60+30],
  ['FD11-0700', 'FD11', 7*60], ['FD11-0715', 'FD11', 7*60+15], ['FD11-0730', 'FD11', 7*60+30],
  ['FD03-0615', 'FD03', 6*60+15], ['FD03-0630', 'FD03', 6*60+30],
  ['FD03-0645', 'FD03', 6*60+45], ['FD03-0700', 'FD03', 7*60]
] AS x
MATCH (c:Class {name: 'Perjalanan'}), (r:Individual {name: x[1]})
MERGE (p:Individual {name: x[0]}) SET p.asal = 'turunan', p.sumber = 's5'
MERGE (p)-[:INSTANCE_OF]->(c)
MERGE (p)-[:MENGIKUTI_RUTE]->(r)
WITH p, r, x[2] AS mulai
MATCH (r)-[m:MELAYANI]->(h:Individual)
MERGE (p)-[b:BERHENTI_DI]->(h)
SET b.urutan = m.urutan, b.tiba = mulai + (m.urutan * 21 + 21) / 22,
    b.berangkat = mulai + (m.urutan * 21 + 21) / 22;

// ---------- Jalur transfer (SIMULASI) ----------
// A path is a node, not a relationship, so that a disruption can point to it.
UNWIND [
  ['Jalur Lift Gubeng', 'Halte Stasiun Gubeng Baru', 'Stasiun Surabaya Gubeng', 5],
  ['Jalur Wonokromo', 'Halte Stasiun Wonokromo', 'Stasiun Wonokromo', 5],
  ['Jalur Pasar Turi', 'Halte Stasiun Pasar Turi', 'Stasiun Surabaya Pasarturi', 5]
] AS x
MATCH (c:Class {name: 'JalurTransfer'}),
      (h:Individual {name: x[1]}), (s:Individual {name: x[2]})
MERGE (j:Individual {name: x[0]}) SET j.menit = x[3], j.asal = 'simulasi', j.sumber = '-'
MERGE (j)-[:INSTANCE_OF]->(c)
MERGE (h)-[:TRANSFER_KE]->(j)
MERGE (j)-[:TRANSFER_KE]->(s)
MERGE (s)-[:TRANSFER_KE]->(j)
MERGE (j)-[:TRANSFER_KE]->(h);
