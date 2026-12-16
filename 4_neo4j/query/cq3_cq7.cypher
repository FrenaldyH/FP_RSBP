// CQ3 (inferensi) | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)
// Perjalanan feeder disimpulkan dari rutenya lewat traversal IS_A (inheritance).
// No trip is stored as a PerjalananFeeder.
MATCH (p:Individual)-[:MENGIKUTI_RUTE]->(r:Individual)-[:INSTANCE_OF]->(k:Class),
      (k)-[:IS_A*0..]->(:Class {name: 'RuteFeeder'}),
      path = (k)-[:IS_A*0..]->(:Class {name: 'RuteAngkutanJalan'})
RETURN p.name AS perjalanan, r.name AS rute,
       reduce(s = '', n IN nodes(path) | s + CASE s WHEN '' THEN '' ELSE ' > ' END + n.name)
         AS hierarki_rute
ORDER BY perjalanan;

// CQ7 (inferensi) | Penanggung jawab: Riyannizaar Dwi Amarullah (5025241121)
// Integrasi tarif setelah membayar feeder. Default and exception (TM-09):
// the closest class that defines 'integrasi' wins.
UNWIND [['Suroboyo Bus', 90], ['Suroboyo Bus', 120], ['Suroboyo Bus', 130],
        ['Commuter Line', 90]] AS uji
MATCH path = (:Individual {name: uji[0]})-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(c:Class)
WHERE c.integrasi IS NOT NULL
WITH uji, c ORDER BY length(path)
WITH uji, collect(c)[0] AS terdekat
MATCH (:Individual {name: 'WiraWiri Suroboyo'})-[:MEMILIKI_ATURAN_TARIF]->(t:Individual)
      -[:BERLAKU_UNTUK]->(:Individual {name: 'Penumpang Umum'})
RETURN uji[0] AS lanjut_dengan, uji[1] AS menit, terdekat.name AS kelas_sumber,
       CASE WHEN terdekat.integrasi = 'ya' AND uji[1] <= t.jendela
            THEN 'ya' ELSE 'tidak' END AS integrasi
ORDER BY lanjut_dengan DESC, menit;
