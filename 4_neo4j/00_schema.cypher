// =====================================================================
// SISTEM TRANSIT MULTIMODA SURABAYA - knowledge graph (Neo4j 5.26)
// Kelompok 8 | Skema bersama (Tahap 0), penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
// Names are identical to the atoms in 3_prolog/. Sources: 2_data/sumber.md.
// Mapping (TM-09): concept -> :Class, instance -> :Individual,
// is-a -> IS_A, instance-of -> INSTANCE_OF, attribute -> property.
// Run order: 00_schema -> 01_layanan_tarif -> 02_topologi -> 03_jadwal -> 04_aksesibilitas.
// Later files MATCH nodes made by earlier ones, and a MATCH that finds nothing fails silently.
// Safe to re-run: every node and relationship is created with MERGE.
// =====================================================================

// ---------- Constraint keunikan nama ----------
CREATE CONSTRAINT class_name IF NOT EXISTS
FOR (c:Class) REQUIRE c.name IS UNIQUE;
CREATE CONSTRAINT individual_name IF NOT EXISTS
FOR (i:Individual) REQUIRE i.name IS UNIQUE;

// ---------- Kelas inti (21) ----------
// IS_A links and default values are added by 01_layanan_tarif.cypher.
UNWIND [
  'Layanan', 'AngkutanJalan', 'AngkutanRel', 'BusKota', 'Feeder', 'KeretaLokal',
  'Pemberhentian', 'Halte', 'Stasiun', 'Rute', 'RuteAngkutanJalan', 'RuteKeretaLokal',
  'RuteBusKota', 'RuteFeeder', 'Perjalanan', 'PerjalananFeeder', 'PerjalananKeretaLokal', 'JalurTransfer',
  'AturanTarif', 'ProfilPenumpang', 'GangguanAkses'
] AS nama
MERGE (:Class {name: nama});
