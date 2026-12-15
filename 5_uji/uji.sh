#!/usr/bin/env bash
# =====================================================================
# PENGUJIAN KEDUA MODEL | Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
# Usage: bash 5_uji/uji.sh
# Writes query/<file>.txt for both models, then compares them with diff.
# Needs Docker; Neo4j runs in a local container named neo4j-transit.
# =====================================================================
cd "$(dirname "$0")/.." || exit 1
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
GAGAL=0

# cek LABEL COMMAND...: prints LOLOS or GAGAL from the exit status.
cek() { local l=$1; shift; if "$@" >"$TMP/log" 2>&1; then echo "LOLOS  $l"; else echo "GAGAL  $l"; cat "$TMP/log"; GAGAL=1; fi; }
# cypher: runs the Cypher read from stdin, rows as plain text.
cypher() { docker exec -i neo4j-transit cypher-shell -u neo4j -p transit2026 --format plain; }
# blok FILE TITLE: prints the query that follows the marker line '// TITLE'.
blok() { awk -v t="// $2" '/^\/\/ (CQ|BEDA)/ {on = ($0 == t)} on' "$1"; }
# semua_blok FILE: runs every query of a file, each under its '== title' line.
semua_blok() {
  grep -E '^// (CQ|BEDA)' "$1" | sed 's|^// ||' | while read -r t; do
    echo "== $t"; blok "$1" "$t" | cypher
  done
}
# tanpa_beda: drops the BEDA blocks, which differ between the models on purpose.
# muat: loads the five graph scripts in name order (00_schema ... 04_aksesibilitas).
muat() { cat 4_neo4j/0*.cypher | cypher; }
tanpa_beda() { awk '/^== /{on = !/^== BEDA/} on' "$1"; }

echo "--- 1. Siapkan Neo4j"
docker start neo4j-transit >/dev/null 2>&1 || docker run -d --name neo4j-transit \
  -p 127.0.0.1:7474:7474 -p 127.0.0.1:7687:7687 -e NEO4J_AUTH=neo4j/transit2026 \
  neo4j:5.26-community >/dev/null || exit 1
for _ in $(seq 60); do echo 'RETURN 1;' | cypher >/dev/null 2>&1 && break; sleep 2; done

echo "--- 2. Skrip MERGE aman dijalankan ulang"
HITUNG='MATCH (n) WITH count(n) AS node MATCH ()-[r]->() RETURN node, count(r) AS relasi, count(DISTINCT type(r)) AS tipe;'
cek "skrip 00-04 jalan pertama" muat
echo "$HITUNG" | cypher > "$TMP/n1"
cek "skrip 00-04 jalan kedua" muat
echo "$HITUNG" | cypher > "$TMP/n2"
cek "jumlah node dan relasi tetap" diff "$TMP/n1" "$TMP/n2"; cat "$TMP/n2"

echo "--- 3. CQ1-CQ9 di kedua model"
declare -A CQ=([cq1_cq4]="cq(1),cq(4),beda(4)" [cq2_cq5]="cq(2),cq(5),beda(5),beda(50)"
               [cq3_cq7]="cq(3),cq(7)" [cq6_cq8]="cq(6),cq(8),beda(8)" [cq9]="cq(9)")
for a in cq1_cq4 cq2_cq5 cq3_cq7 cq6_cq8 cq9; do
  bash 5_uji/jalankan_prolog.sh "${CQ[$a]}" > "3_prolog/query/$a.txt" 2> "$TMP/err"
  cek "Prolog $a: tanpa warning" test ! -s "$TMP/err"
  semua_blok "4_neo4j/query/$a.cypher" > "4_neo4j/query/$a.txt" 2>&1
  tanpa_beda "3_prolog/query/$a.txt" > "$TMP/p"; tanpa_beda "4_neo4j/query/$a.txt" > "$TMP/c"
  cek "hasil $a sama di kedua model ($(grep -c '^== CQ' "$TMP/p") CQ, $(wc -l < "$TMP/p") baris)" diff "$TMP/p" "$TMP/c"
done

echo "--- 4. Data dasar sama di kedua model"
bash 5_uji/jalankan_prolog.sh "
  forall(instance(X,K), (asal(X,A,S) -> format('~w|~w|~w|~w~n',[X,K,A,S]) ; format('~w TANPA ASAL~n',[X]))),
  forall(subkelas(A1,B1), format('~w IS_A ~w~n',[A1,B1])),
  forall(berhenti(P,H,U,T,B), format('~w|~w|~w|~w|~w~n',[P,H,U,T,B]))" | LC_ALL=C sort -u > "$TMP/dp"
cypher <<'Q' | grep -v '^baris$' | tr -d '"' | LC_ALL=C sort -u > "$TMP/dc"
MATCH (x:Individual)-[:INSTANCE_OF]->(k)
RETURN x.name + '|' + k.name + '|' + x.asal + '|' + x.sumber AS baris;
MATCH (a:Class)-[:IS_A]->(b) RETURN a.name + ' IS_A ' + b.name AS baris;
MATCH (p)-[b:BERHENTI_DI]->(h)
RETURN p.name + '|' + h.name + '|' + b.urutan + '|' + b.tiba + '|' + b.berangkat AS baris;
Q
cek "individual, label asal, hierarki, jadwal identik ($(wc -l < "$TMP/dp") baris)" diff "$TMP/dp" "$TMP/dc"

echo "--- 5. Batas minimum brief"
MODUL="3_prolog/layanan_tarif.pl 3_prolog/topologi.pl 3_prolog/jadwal.pl 3_prolog/aksesibilitas.pl"
fakta=$(cat $MODUL | grep -E '^[a-z_]+\(.*\)\.' | grep -vc ':-')   # facts: clauses without a body
aturan=$(cat $MODUL | grep -cE '^[a-z_]+.*:-')                  # rules: clauses with a body
naf=$(cat $MODUL | grep -cF '\+ ')
individu=$(echo 'MATCH (i:Individual) RETURN count(i);' | cypher | tail -1)
tipe=$(tail -1 "$TMP/n2" | awk -F', ' '{print $3}')
cek "Prolog: $fakta fakta (>= 20)" test "$fakta" -ge 20
cek "Prolog: $aturan aturan (>= 8)" test "$aturan" -ge 8
cek "Prolog: $naf aturan memakai \\+ (>= 1)" test "$naf" -ge 1
cek "Neo4j: $individu individual (>= 30)" test "$individu" -ge 30
cek "Neo4j: $tipe tipe relasi (>= 6)" test "$tipe" -ge 6
cek "CQ2 tidak memuat KA 475" bash -c '! grep -q "KA 475" 3_prolog/query/cq2_cq5.txt'

echo "--- 6. Latihan modifikasi langsung (data asli tidak berubah)"
# modif LABEL CQ FILE_ANGGOTA EXPECTED SED_FILE SED_SCRIPT CYPHER_CHANGE
# Prolog edits a temporary copy; Neo4j uses a transaction that is rolled back.
modif() {
  rm -rf "$TMP/fp"; mkdir "$TMP/fp"; cp -r 3_prolog 5_uji "$TMP/fp"; chmod -R a+rX "$TMP"
  sed -i "$6" "$TMP/fp/3_prolog/$5"
  bash "$TMP/fp/5_uji/jalankan_prolog.sh" "cq($2)" 2>&1 | tail -n +2 > "$TMP/p"
  local t; t=$(grep -oE "^// CQ$2 .*" "4_neo4j/query/$3.cypher" | sed 's|^// ||')
  { echo ':begin'; echo "$7"; blok "4_neo4j/query/$3.cypher" "$t"; echo ':rollback'; } | cypher > "$TMP/c" 2>&1
  cek "$1: kedua model sama" diff "$TMP/p" "$TMP/c"
  cek "$1: muncul $4" grep -qF "$4" "$TMP/p"
}
modif "fakta baru (Jalur Wonokromo ditutup, CQ6)" 6 cq6_cq8 '20261216, "FD11 > FD03", "07.26", "tidak", "Jalur Wonokromo Ditutup"' \
  aksesibilitas.pl "/^gangguan('Lift/a gangguan('Jalur Wonokromo Ditutup', 'Jalur Wonokromo', 20261216, 20261216)." \
  "MATCH (c:Class {name: 'GangguanAkses'}), (j:Individual {name: 'Jalur Wonokromo'})
   MERGE (g:Individual {name: 'Jalur Wonokromo Ditutup'}) SET g.mulai = 20261216, g.selesai = 20261216
   MERGE (g)-[:INSTANCE_OF]->(c) MERGE (j)-[:TERDAMPAK_GANGGUAN]->(g);"
modif "individu baru (KA 999 Supas, CQ5)" 5 cq2_cq5 '"FD07 > Supas", "FD07-0700 > KA 999", "07.35"' \
  jadwal.pl "/^kereta('KA 481'/a kereta('KA 999', 'Supas').
/^jadwal('KA 481', 'Stasiun Wonokromo'/a jadwal('KA 999', 'Stasiun Surabaya Gubeng', 1, 7:26, 7:28).\\njadwal('KA 999', 'Stasiun Wonokromo', 2, 7:35, 7:36)." \
  "MATCH (c:Class {name: 'Perjalanan'}), (r:Individual {name: 'Supas'}),
         (g:Individual {name: 'Stasiun Surabaya Gubeng'}), (w:Individual {name: 'Stasiun Wonokromo'})
   MERGE (p:Individual {name: 'KA 999'}) MERGE (p)-[:INSTANCE_OF]->(c) MERGE (p)-[:MENGIKUTI_RUTE]->(r)
   MERGE (p)-[:BERHENTI_DI {urutan: 1, tiba: 446, berangkat: 448}]->(g)
   MERGE (p)-[:BERHENTI_DI {urutan: 2, tiba: 455, berangkat: 456}]->(w);"
modif "aturan baru (kereta lokal ikut integrasi, CQ7)" 7 cq3_cq7 '"Commuter Line", 90, "KeretaLokal", "ya"' \
  layanan_tarif.pl "/^atribut_kelas('BusKota'/a atribut_kelas('KeretaLokal', integrasi, ya)." \
  "MATCH (c:Class {name: 'KeretaLokal'}) SET c.integrasi = 'ya';"
echo "$HITUNG" | cypher > "$TMP/n3"
cek "rollback: graf kembali seperti semula" diff "$TMP/n2" "$TMP/n3"

[ $GAGAL = 0 ] && echo "SEMUA PEMERIKSAAN LOLOS" || { echo "ADA YANG GAGAL"; exit 1; }
