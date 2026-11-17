#!/usr/bin/env bash
set -euo pipefail

MODULE_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$MODULE_DIR/project/src/main/java/unguided"
OUT="$(mktemp -d "${TMPDIR:-$HOME/.hermes/cache/scratch}/pbo-m10-verify.XXXXXX")"
trap 'rm -rf "$OUT"' EXIT

files=()
while IFS= read -r file; do files+=("$file"); done < <(find "$SRC" -name '*.java' 2>/dev/null)
if [ "${#files[@]}" -eq 0 ]; then echo "FAIL: belum ada file Java di $SRC"; exit 1; fi
for entry in ug1/PilihBarang ug2/ValidasiJumlah ug3/PatunganBayar; do
  if [ ! -f "$SRC/$entry.java" ]; then echo "FAIL: file wajib hilang: $entry.java"; exit 1; fi
done
javac --release 17 -Xlint:all -d "$OUT/classes" "${files[@]}"

check_case() {
  local label="$1" class="$2" input="$3" expected="$4"
  printf '%s\n' "$input" | java -cp "$OUT/classes" "$class" > "$OUT/actual.txt"
  if ! diff -u "$expected" "$OUT/actual.txt"; then echo "FAIL: $label"; exit 1; fi
  echo "PASS: $label"
}

cat > "$OUT/ug1-valid.txt" <<'EOF'
Daftar Barang: [0] Buku, [1] Pulpen, [2] Penghapus
Masukkan nomor barang (0-2): Barang terpilih: Pulpen
Proses pemilihan barang selesai.
EOF
cat > "$OUT/ug1-range.txt" <<'EOF'
Daftar Barang: [0] Buku, [1] Pulpen, [2] Penghapus
Masukkan nomor barang (0-2): Error: Nomor barang tidak tersedia (pilih 0-2).
Proses pemilihan barang selesai.
EOF
cat > "$OUT/ug1-type.txt" <<'EOF'
Daftar Barang: [0] Buku, [1] Pulpen, [2] Penghapus
Masukkan nomor barang (0-2): Error: Input harus berupa angka bulat.
Proses pemilihan barang selesai.
EOF
cat > "$OUT/ug2-valid.txt" <<'EOF'
Masukkan jumlah barang yang dibeli: Jumlah barang valid: 3 pcs.
EOF
cat > "$OUT/ug2-zero.txt" <<'EOF'
Masukkan jumlah barang yang dibeli: Validasi gagal: Jumlah barang minimal harus 1.
EOF
cat > "$OUT/ug3-valid.txt" <<'EOF'
Masukkan total bayar: Masukkan jumlah orang: Biaya per orang: Rp 20000
Transaksi kasir selesai.
EOF
cat > "$OUT/ug3-zero.txt" <<'EOF'
Masukkan total bayar: Masukkan jumlah orang: Error: Jumlah orang tidak boleh nol.
Transaksi kasir selesai.
EOF

check_case 'UG1 valid' unguided.ug1.PilihBarang 1 "$OUT/ug1-valid.txt"
check_case 'UG1 luar batas' unguided.ug1.PilihBarang 5 "$OUT/ug1-range.txt"
check_case 'UG1 bukan angka' unguided.ug1.PilihBarang buku "$OUT/ug1-type.txt"
check_case 'UG2 valid' unguided.ug2.ValidasiJumlah 3 "$OUT/ug2-valid.txt"
check_case 'UG2 nol' unguided.ug2.ValidasiJumlah 0 "$OUT/ug2-zero.txt"
check_case 'UG3 valid' unguided.ug3.PatunganBayar $'60000\n3' "$OUT/ug3-valid.txt"
check_case 'UG3 pembagi nol' unguided.ug3.PatunganBayar $'60000\n0' "$OUT/ug3-zero.txt"
echo 'PASS: 7 skenario soal identik (stdout tanpa echo input)'
