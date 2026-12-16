// CQ1 (fakta) | Penanggung jawab: Kamal Zaky Adinata (5025241153)
// Urutan halte FD07 Bratang-Pasar Turi dan titik pindah ke kereta.
MATCH (:Individual {name: 'FD07'})-[m:MELAYANI]->(h:Individual)
OPTIONAL MATCH (h)-[:TRANSFER_KE]->(:Individual)-[:TRANSFER_KE]->(s:Individual)
         -[:INSTANCE_OF]->(:Class {name: 'Stasiun'})
RETURN m.urutan AS urutan, h.name AS pemberhentian, s.name AS pindah_ke
ORDER BY urutan;

// CQ4 (inferensi) | Penanggung jawab: Kamal Zaky Adinata (5025241153)
// Stasiun terjangkau dari Gubeng: transitivity through a variable-length path.
// One relationship is never used twice in a path, so cycles still terminate.
MATCH path = (g:Individual {name: 'Stasiun Surabaya Gubeng'})-[:SEGMEN_KE*1..]->(s:Individual)
WHERE s <> g
RETURN s.name AS stasiun, min(length(path)) AS jarak_segmen
ORDER BY jarak_segmen, stasiun;

// BEDA CQ4: lintasan yang cocok dengan pola | Penanggung jawab: Kamal Zaky Adinata (5025241153)
// Counting the paths forces Neo4j to list all of them. CQ4 above does not: PROFILE shows
// VarLengthExpand(Pruning,BFS), because only the shortest length per station is needed.
MATCH path = (g:Individual {name: 'Stasiun Surabaya Gubeng'})-[:SEGMEN_KE*1..]->(s:Individual)
RETURN count(path) AS lintasan, count(DISTINCT s) AS simpul_unik, max(length(path)) AS terpanjang;
