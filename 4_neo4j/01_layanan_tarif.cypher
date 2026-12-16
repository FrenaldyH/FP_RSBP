// =====================================================================
// MODUL LAYANAN, HIERARKI & TARIF | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)
// Run order: 00_schema -> 01_layanan_tarif -> 02_topologi -> 03_jadwal -> 04_aksesibilitas.
// Later files MATCH nodes made by earlier ones, and a MATCH that finds nothing fails silently.
// Safe to re-run: every node and relationship is created with MERGE.
// =====================================================================

// ---------- Hierarki kelas ----------
UNWIND [
  ['AngkutanJalan', 'Layanan'], ['AngkutanRel', 'Layanan'],
  ['BusKota', 'AngkutanJalan'], ['Feeder', 'AngkutanJalan'],
  ['KeretaLokal', 'AngkutanRel'],
  ['Halte', 'Pemberhentian'], ['Stasiun', 'Pemberhentian'],
  ['RuteAngkutanJalan', 'Rute'], ['RuteKeretaLokal', 'Rute'],
  ['RuteBusKota', 'RuteAngkutanJalan'], ['RuteFeeder', 'RuteAngkutanJalan'],
  ['PerjalananFeeder', 'Perjalanan'], ['PerjalananKeretaLokal', 'Perjalanan']
] AS p
MERGE (sub:Class {name: p[0]})
MERGE (sup:Class {name: p[1]})
MERGE (sub)-[:IS_A]->(sup);

// Default and exception: the closest class that defines the property wins.
MATCH (c:Class {name: 'Layanan'}) SET c.integrasi = 'tidak';       // default
MATCH (c:Class {name: 'AngkutanJalan'}) SET c.integrasi = 'ya';    // exception [S6]
MATCH (c:Class {name: 'BusKota'}) SET c.akses = 'ya';              // ramp on every unit [S7]
// 'Feeder' has no 'akses' property on purpose: no source records it (CQ8).

// ---------- Layanan dan rute ----------
UNWIND [
  {name: 'WiraWiri Suroboyo', kelas: 'Feeder', sumber: 's1'},
  {name: 'Suroboyo Bus', kelas: 'BusKota', sumber: 's7'},
  {name: 'Commuter Line', kelas: 'KeretaLokal', sumber: 's2'}
] AS x
MATCH (c:Class {name: x.kelas})
MERGE (i:Individual {name: x.name}) SET i.asal = 'sumber', i.sumber = x.sumber
MERGE (i)-[:INSTANCE_OF]->(c);

UNWIND [
  ['FD03', 'RuteFeeder', 'WiraWiri Suroboyo', 's1'],
  ['FD07', 'RuteFeeder', 'WiraWiri Suroboyo', 's1'],
  ['FD11', 'RuteFeeder', 'WiraWiri Suroboyo', 's1'],
  ['SB R1', 'RuteBusKota', 'Suroboyo Bus', 's9'],
  ['Supas', 'RuteKeretaLokal', 'Commuter Line', 's2'],
  ['Dhoho', 'RuteKeretaLokal', 'Commuter Line', 's2'],
  ['Penataran', 'RuteKeretaLokal', 'Commuter Line', 's2'],
  ['Jenggala', 'RuteKeretaLokal', 'Commuter Line', 's2'],
  ['Arjonegoro', 'RuteKeretaLokal', 'Commuter Line', 's2']
] AS x
MATCH (c:Class {name: x[1]}), (l:Individual {name: x[2]})
MERGE (r:Individual {name: x[0]}) SET r.asal = 'sumber', r.sumber = x[3]
MERGE (r)-[:INSTANCE_OF]->(c)
MERGE (l)-[:MENGOPERASIKAN]->(r);

// ---------- Aturan tarif ----------
UNWIND ['Penumpang Umum', 'Pengguna Kursi Roda'] AS nama
MATCH (c:Class {name: 'ProfilPenumpang'})
MERGE (p:Individual {name: nama}) SET p.asal = 'sumber', p.sumber = 's1'
MERGE (p)-[:INSTANCE_OF]->(c);

// No fare source was found for Jenggala and Arjonegoro: left unrecorded.
UNWIND [
  ['Tarif WiraWiri Umum', 'WiraWiri Suroboyo', 'Penumpang Umum', 5000, 120, 's6'],
  ['Tarif Suroboyo Bus Umum', 'Suroboyo Bus', 'Penumpang Umum', 5000, 120, 's6'],
  ['Tarif WiraWiri Disabilitas', 'WiraWiri Suroboyo', 'Pengguna Kursi Roda', 0, 120, 's1'],
  ['Tarif Supas', 'Supas', 'Penumpang Umum', 6000, 0, 's8'],
  ['Tarif Dhoho 0-47 km', 'Dhoho', 'Penumpang Umum', 10000, 0, 's9'],
  ['Tarif Penataran Minimum', 'Penataran', 'Penumpang Umum', 10000, 0, 's10']
] AS x
MATCH (c:Class {name: 'AturanTarif'}), (o:Individual {name: x[1]}), (p:Individual {name: x[2]})
MERGE (t:Individual {name: x[0]})
SET t.rupiah = x[3], t.jendela = x[4], t.asal = 'sumber', t.sumber = x[5]
MERGE (t)-[:INSTANCE_OF]->(c)
MERGE (o)-[:MEMILIKI_ATURAN_TARIF]->(t)
MERGE (t)-[:BERLAKU_UNTUK]->(p);
