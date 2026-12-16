// CQ6 (pengecualian) | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
// Pengguna kursi roda, sebelum (15 Des) dan saat lift Gubeng ditutup (16 Des).
WITH 420 AS jam                                                  // 420 = 07.00
MATCH (asal:Individual {name: 'Terminal Bratang'}), (tujuan:Individual {name: 'Stasiun Wonokromo'})
MATCH (asal)<-[n1:BERHENTI_DI]-(p1:Individual)-[t1:BERHENTI_DI]->(h1:Individual),
      (p1)-[:MENGIKUTI_RUTE]->(r1:Individual)
WHERE n1.berangkat >= jam AND t1.urutan > n1.urutan
CALL (p1, t1, h1) {
  RETURN null AS j1, null AS h2, null AS n2, null AS p2, null AS r2, t1 AS ta, h1 AS akhir
UNION ALL                                                        // one change of vehicle
  CALL (h1) {
    RETURN null AS j1, h1 AS h2, 2 AS jeda                       // same stop: 2 minutes
  UNION ALL
    MATCH (h1)-[:TRANSFER_KE]->(j1:Individual)-[:TRANSFER_KE]->(h2:Individual)
    WHERE h2 <> h1 RETURN j1, h2, j1.menit AS jeda
  }
  MATCH (h2)<-[n2:BERHENTI_DI]-(p2:Individual)-[ta:BERHENTI_DI]->(akhir:Individual),
        (p2)-[:MENGIKUTI_RUTE]->(r2:Individual)
  WHERE p2 <> p1 AND n2.berangkat >= t1.tiba + jeda AND ta.urutan > n2.urutan
  RETURN j1, h2, n2, p2, r2, ta, akhir
}
CALL (akhir, tujuan) {
  WITH akhir, tujuan WHERE akhir = tujuan RETURN null AS j2
UNION ALL                                                        // last walk to the station
  MATCH (akhir)-[:TRANSFER_KE]->(j2:Individual)-[:TRANSFER_KE]->(tujuan)
  WHERE akhir <> tujuan RETURN j2
}
WITH r1.name + coalesce(' > ' + r2.name, '') AS rute, ta.tiba + coalesce(j2.menit, 0) AS tiba,
     jam, asal, n1, p1, t1, h1, j1, h2, n2, p2, ta, akhir, j2
ORDER BY tiba, t1.tiba
WITH rute, collect({tiba: tiba, jam: jam, n1: n1, p1: p1, t1: t1, n2: n2, p2: p2, ta: ta,
       j1: j1, j2: j2, unsur: [asal, p1, h1, j1, h2, p2, akhir, j2]})[0] AS k   // best per pattern
UNWIND [20261215, 20261216] AS hari
UNWIND [x IN k.unsur WHERE x IS NOT NULL] AS x
OPTIONAL MATCH (x)-[:TERDAMPAK_GANGGUAN]->(g:Individual)
WHERE g.mulai <= hari <= g.selesai
CALL (x) {
  OPTIONAL MATCH path = (x)-[:MENGIKUTI_RUTE]->(:Individual)<-[:MENGOPERASIKAN]-(:Individual)
                 -[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(c:Class)
  WHERE c.akses IS NOT NULL
  WITH c ORDER BY length(path) LIMIT 1
  RETURN c.akses AS warisan
}
WITH hari, rute, k, collect(g.name)[0] AS gangguan,
     collect(CASE WHEN g IS NOT NULL THEN 'tidak'                  // exception first
                  ELSE coalesce(x.akses, warisan, 'belum_tercatat') END) AS semua
RETURN hari, rute, right('0' + k.tiba / 60, 2) + '.' + right('0' + k.tiba % 60, 2) AS tiba,
       CASE WHEN 'tidak' IN semua THEN 'tidak'
            WHEN 'belum_tercatat' IN semua THEN 'belum_tercatat'
            ELSE 'ya' END AS status_kursi_roda,
       gangguan AS penyebab_gugur
ORDER BY hari, k.tiba, rute;

// CQ8 (informasi tidak lengkap) | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
// Unsur kandidat CQ5 yang status aksesnya belum tercatat (property kosong = null).
WITH 420 AS jam                                                  // 420 = 07.00
MATCH (asal:Individual {name: 'Terminal Bratang'}), (tujuan:Individual {name: 'Stasiun Wonokromo'})
MATCH (asal)<-[n1:BERHENTI_DI]-(p1:Individual)-[t1:BERHENTI_DI]->(h1:Individual),
      (p1)-[:MENGIKUTI_RUTE]->(r1:Individual)
WHERE n1.berangkat >= jam AND t1.urutan > n1.urutan
CALL (p1, t1, h1) {
  RETURN null AS j1, null AS h2, null AS n2, null AS p2, null AS r2, t1 AS ta, h1 AS akhir
UNION ALL                                                        // one change of vehicle
  CALL (h1) {
    RETURN null AS j1, h1 AS h2, 2 AS jeda                       // same stop: 2 minutes
  UNION ALL
    MATCH (h1)-[:TRANSFER_KE]->(j1:Individual)-[:TRANSFER_KE]->(h2:Individual)
    WHERE h2 <> h1 RETURN j1, h2, j1.menit AS jeda
  }
  MATCH (h2)<-[n2:BERHENTI_DI]-(p2:Individual)-[ta:BERHENTI_DI]->(akhir:Individual),
        (p2)-[:MENGIKUTI_RUTE]->(r2:Individual)
  WHERE p2 <> p1 AND n2.berangkat >= t1.tiba + jeda AND ta.urutan > n2.urutan
  RETURN j1, h2, n2, p2, r2, ta, akhir
}
CALL (akhir, tujuan) {
  WITH akhir, tujuan WHERE akhir = tujuan RETURN null AS j2
UNION ALL                                                        // last walk to the station
  MATCH (akhir)-[:TRANSFER_KE]->(j2:Individual)-[:TRANSFER_KE]->(tujuan)
  WHERE akhir <> tujuan RETURN j2
}
WITH r1.name + coalesce(' > ' + r2.name, '') AS rute, ta.tiba + coalesce(j2.menit, 0) AS tiba,
     jam, asal, n1, p1, t1, h1, j1, h2, n2, p2, ta, akhir, j2
ORDER BY tiba, t1.tiba
WITH rute, collect({tiba: tiba, jam: jam, n1: n1, p1: p1, t1: t1, n2: n2, p2: p2, ta: ta,
       j1: j1, j2: j2, unsur: [asal, p1, h1, j1, h2, p2, akhir, j2]})[0] AS k   // best per pattern
UNWIND [x IN k.unsur WHERE x IS NOT NULL] AS x
WITH DISTINCT rute, x
CALL (x) {
  OPTIONAL MATCH path = (x)-[:MENGIKUTI_RUTE]->(:Individual)<-[:MENGOPERASIKAN]-(:Individual)
                 -[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(c:Class)
  WHERE c.akses IS NOT NULL
  WITH c ORDER BY length(path) LIMIT 1
  RETURN c.akses AS warisan
}
WITH rute, x, warisan
WHERE x.akses IS NULL AND warisan IS NULL
MATCH (x)-[:INSTANCE_OF]->(c:Class)
RETURN x.name AS unsur, c.name AS jenis, count(rute) AS dipakai_rute
ORDER BY unsur;

// BEDA CQ8: negasi naif | Penanggung jawab: Ahsin Khuluqil Karim (5025241063)
// null <> 'ya' is null, not true, so rows without a status silently disappear.
MATCH (j:Individual)-[:INSTANCE_OF]->(:Class {name: 'JalurTransfer'})
RETURN "akses <> 'ya'" AS cara,
       count(CASE WHEN j.akses <> 'ya' THEN 1 END) AS dianggap_tidak_aksesibel;
