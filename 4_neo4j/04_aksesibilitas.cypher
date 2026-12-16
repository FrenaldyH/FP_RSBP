// =====================================================================
// MODUL AKSESIBILITAS & GANGGUAN | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
// Run order: 00_schema -> 01_layanan_tarif -> 02_topologi -> 03_jadwal -> 04_aksesibilitas.
// Later files MATCH nodes made by earlier ones, and a MATCH that finds nothing fails silently.
// Safe to re-run: every node and relationship is created with MERGE.
// =====================================================================

// ---------- Akses dan gangguan (SIMULASI) ----------
// Only recorded statuses are stored; a missing property means "not recorded".
MATCH (j:Individual {name: 'Jalur Lift Gubeng'}) SET j.akses = 'ya';

MATCH (c:Class {name: 'GangguanAkses'}), (j:Individual {name: 'Jalur Lift Gubeng'})
MERGE (g:Individual {name: 'Lift Gubeng Ditutup'})
SET g.mulai = 20261216, g.selesai = 20261216, g.asal = 'simulasi', g.sumber = '-'
MERGE (g)-[:INSTANCE_OF]->(c)
MERGE (j)-[:TERDAMPAK_GANGGUAN]->(g);
