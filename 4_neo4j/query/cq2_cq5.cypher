// CQ2 (fakta) | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
// Perjalanan Supas Gubeng-Wonokromo. KA 475 has no stop at Wonokromo, so the
// pattern does not match it.
MATCH (p:Individual)-[:MENGIKUTI_RUTE]->(:Individual {name: 'Supas'}),
      (p)-[a:BERHENTI_DI]->(:Individual {name: 'Stasiun Surabaya Gubeng'}),
      (p)-[b:BERHENTI_DI]->(:Individual {name: 'Stasiun Wonokromo'})
WHERE b.urutan > a.urutan
RETURN p.name AS perjalanan,
       right('0' + a.berangkat / 60, 2) + '.' + right('0' + a.berangkat % 60, 2) AS berangkat_gubeng,
       right('0' + b.tiba / 60, 2) + '.' + right('0' + b.tiba % 60, 2) AS tiba_wonokromo
ORDER BY a.berangkat;

// CQ5 (inferensi) | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
// Rute paling awal tiba, maksimal satu kali ganti kendaraan. The limit is fixed by the
// shape of the pattern: two changes would need another UNION ALL branch.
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
RETURN rute, k.p1.name + coalesce(' > ' + k.p2.name, '') AS perjalanan,
       right('0' + k.tiba / 60, 2) + '.' + right('0' + k.tiba % 60, 2) AS tiba,
       k.tiba - k.jam AS total_menit,
       coalesce(k.j1.menit, 0) + coalesce(k.j2.menit, 0) AS jalan_kaki,
       k.tiba - k.jam - coalesce(k.j1.menit, 0) - coalesce(k.j2.menit, 0)
         - CASE WHEN k.p2 IS NULL THEN k.ta.tiba - k.n1.berangkat
                ELSE (k.t1.tiba - k.n1.berangkat) + (k.ta.tiba - k.n2.berangkat) END AS tunggu
ORDER BY k.tiba, rute;

// BEDA CQ5: quantified path pattern | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
// Repeats one riding step {1,2} times instead of writing a branch per transfer. It only covers
// changes at the same stop, {1,2} must be a literal (a parameter is a syntax error), and the
// waiting time is checked after a path is built.
MATCH (asal:Individual {name: 'Terminal Bratang'})
      ((a:Individual)<-[n:BERHENTI_DI]-(p:Individual)-[t:BERHENTI_DI]->(b:Individual)
        WHERE t.urutan > n.urutan){1,2}
      (akhir:Individual)-[:TRANSFER_KE]->(j:Individual)-[:TRANSFER_KE]->
      (:Individual {name: 'Stasiun Wonokromo'})
WHERE n[0].berangkat >= 420
  AND all(i IN range(1, size(n) - 1) WHERE n[i].berangkat >= t[i-1].tiba + 2)
RETURN [x IN p | x.name] AS perjalanan, min(t[-1].tiba + j.menit) AS tiba_menit
ORDER BY tiba_menit, perjalanan LIMIT 1;
