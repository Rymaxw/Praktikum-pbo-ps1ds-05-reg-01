# Soal Unguided Modul 13

Sebagai calon data scientist, kamu sering menjalankan banyak eksperimen model dengan algoritma dan hasil akurasi yang berbeda-beda. Agar hasilnya tidak tercecer, buatlah web sederhana berbasis JSP, Servlet, dan JDBC untuk mencatat eksperimen tersebut.

### 1. Database

Gunakan database `test`. Buat tabel `eksperimen` dengan struktur berikut:

| Kolom        | Tipe Data    | Keterangan                    |
|--------------|--------------|-------------------------------|
| `id`         | INT(5)       | Primary key, auto-increment   |
| `nama_model` | VARCHAR(50)  | Nama eksperimen/model         |
| `algoritma`  | VARCHAR(30)  | Contoh: Random Forest, SVM    |
| `akurasi`    | DOUBLE       | Nilai akurasi dalam persen    |

### 2. Kelas dan File yang Harus Dibuat

Buat file-file berikut di dalam project:

| No | File                      | Lokasi / Package | Fungsi                                              |
|----|---------------------------|------------------|-----------------------------------------------------|
| 1  | `JDBC.java`               | `classes`        | Koneksi, `runQuery()`, `getData()`, `disconnect()`  |
| 2  | `EksperimenServlet.java`  | `servlets`       | Memproses **tambah** dan **ubah** data              |
| 3  | `daftareksperimen.jsp`    | Web Pages        | Menampilkan seluruh data dan ringkasan statistik    |
| 4  | `tambaheksperimen.jsp`    | Web Pages        | Form tambah eksperimen                              |
| 5  | `editeksperimen.jsp`      | Web Pages        | Form ubah eksperimen (berisi data sesuai ID)   |

### 3. Spesifikasi Fitur

**a. Create (Tambah Data)**
- Halaman `tambaheksperimen.jsp` berisi form dengan 3 input: *Nama Model*, *Algoritma*, dan *Akurasi (%)*.
- Data dikirim dengan method **POST** ke `EksperimenServlet`.
- Setelah data tersimpan, pengguna diarahkan kembali ke `daftareksperimen.jsp`.

**b. Read (Tampil Data)**
- `daftareksperimen.jsp` menampilkan data dalam tabel dengan kolom: **ID, Nama Model, Algoritma, Akurasi (%), Status, Aksi**.
- Kolom **Status** dihitung di JSP: akurasi ≥ 80 → **"Baik"**, selain itu → **"Perlu Ditingkatkan"**.
- Di **atas tabel**, tampilkan ringkasan statistik yang diambil dengan query SQL (bukan dihitung manual di Java):
  - Jumlah total eksperimen
  - Rata-rata akurasi
  - Akurasi tertinggi
- Sediakan tautan **"Tambah Eksperimen"** menuju `tambaheksperimen.jsp`.

**c. Update (Ubah Data)**
- Kolom **Aksi** hanya berisi tautan **Update** (**jangan membuat tautan atau fitur Delete**).
- Tautan Update menuju `editeksperimen.jsp?id=<id>`.
- `editeksperimen.jsp` mengambil data sesuai ID dari database dan mengisinya ke dalam form.
- Saat disimpan, form dikirim ke `EksperimenServlet?m=upd&id=<id>`, lalu pengguna diarahkan kembali ke `daftareksperimen.jsp`.

**d. Validasi Sederhana**
- Nilai akurasi harus berupa angka antara **0 sampai 100**. Jika tidak valid, data **tidak boleh disimpan** dan pengguna dikembalikan ke halaman form.

### 4. Data Uji

Setelah aplikasi jadi, masukkan minimal data berikut melalui form, lalu ubah satu data:

| Nama Model      | Algoritma     | Akurasi |
|-----------------|---------------|---------|
| Prediksi Churn  | Random Forest | 87.5    |
| Klasifikasi Spam| Naive Bayes   | 91.2    |
| Deteksi Fraud   | SVM           | 74.8    |

Lalu ubah akurasi **Deteksi Fraud** menjadi `82.3` dan pastikan statusnya berubah menjadi "Baik" serta ringkasan statistik ikut berubah.