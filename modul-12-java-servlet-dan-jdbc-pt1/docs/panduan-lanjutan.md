# Panduan Praktikum Lanjutan: Fetching & Insert Data (JDBC + Servlet + JSP)

Dokumen ini merupakan lanjutan dari panduan praktikum sebelumnya (`11.4` – `12.2`). Pada bagian ini, kita akan melengkapi kelas `JDBC` agar mampu membaca data dari database (`SELECT`), menampilkannya ke halaman web dalam bentuk tabel HTML, serta menambahkan data baru melalui form HTML yang diproses oleh Servlet (`INSERT`).

**Target Hasil Akhir Praktikum:**
1. Kelas `classes.JDBC` memiliki method `getData(String query)` yang mengembalikan objek `ResultSet`.
2. Halaman `daftarbarang.jsp` berhasil mengambil dan menampilkan seluruh isi tabel `barang` ke dalam tabel HTML.
3. Halaman `tambahbarang.jsp` dan `servlets.BarangServlet` berhasil menyisipkan data barang baru ke database lalu mengarahkan (*redirect*) pengguna kembali ke `daftarbarang.jsp`.

---

## Struktur Proyek Acuan

Pastikan seluruh file yang dibuat pada sesi ini ditempatkan sesuai struktur direktori proyek `modul12` berikut:

```text
modul12
├── Web Pages
│   ├── daftarbarang.jsp     <-- Baru (12.3)
│   ├── index.html
│   ├── index.jsp
│   ├── jdbc.jsp
│   └── tambahbarang.jsp     <-- Baru (12.4)
└── Source Packages
    ├── classes
    │   └── JDBC.java        <-- Dimodifikasi (12.3)
    └── servlets
        ├── BarangServlet.java <-- Baru (12.4)
        └── PrakServlet.java
```

---

## 12.3 Fetching Data (Menampilkan Data dari Database)

Pada bagian **12.2**, kelas `JDBC` baru memiliki method `runQuery()` yang memakai `stmt.executeUpdate()` untuk operasi perubahan data (`INSERT`, `UPDATE`, `DELETE`). Untuk mengambil/membaca data (`SELECT`), JDBC menyediakan method `stmt.executeQuery()` yang mengembalikan objek bertipe `java.sql.ResultSet`.

### A. Menambahkan Method `getData` pada `JDBC.java`

Buka file `JDBC.java` di dalam package `classes`, tambahkan `import java.sql.ResultSet;` di bagian atas file, lalu tambahkan method `getData` di bawah method `runQuery` (sebelum method `disconnect`):

```java
package classes;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

public class JDBC {

    Connection con;
    Statement stmt;
    public boolean isConnected;
    public String message;

    public JDBC() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/test?useSSL=false&serverTimezone=Asia/Jakarta";
            con = DriverManager.getConnection(url, "root", "PASSWORD_ROOT_KAMU");
            stmt = con.createStatement();
            isConnected = true;
            message = "DB connected";
        } catch (Exception e) {
            isConnected = false;
            message = e.getMessage();
        }
    }

    public void runQuery(String query) {
        try {
            if (stmt == null) {
                message = "Statement belum siap (koneksi gagal)";
                return;
            }
            int result = stmt.executeUpdate(query);
            message = "info: " + result + " rows affected";
        } catch (Exception e) {
            message = e.getMessage();
        }
    }

    // Method baru untuk mengambil data (SELECT)
    public ResultSet getData(String query) {
        ResultSet rs = null;
        try {
            if (stmt == null) {
                message = "Statement belum siap (koneksi gagal)";
                return null;
            }
            rs = stmt.executeQuery(query);
        } catch (Exception e) {
            message = e.getMessage();
        }
        return rs;
    }

    public void disconnect() {
        try {
            if (stmt != null) {
                stmt.close();
            }
            if (con != null) {
                con.close();
            }
            message = "DB disconnected";
        } catch (Exception e) {
            message = e.getMessage();
        }
    }
}
```

### B. Membuat Halaman `daftarbarang.jsp`

Halaman `daftarbarang.jsp` bertugas memanggil `db.getData("select * from barang")` dan melakukan perulangan (`while (rs.next())`) untuk mencetak setiap baris data ke dalam elemen `<tr>` dan `<td>` HTML.

1. Klik kanan folder **Web Pages** $\rightarrow$ **New** $\rightarrow$ **JSP** $\rightarrow$ beri nama `daftarbarang`.
2. Ganti seluruh isi file `daftarbarang.jsp` dengan kode berikut:

```jsp
<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Daftar Barang</title>
    </head>
    <body>
        <h2>Daftar Barang</h2>
        <p><a href="tambahbarang.jsp">+ Tambah Barang Baru</a></p>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr>
                <th>ID</th>
                <th>Nama</th>
            </tr>
            <%
                JDBC db = new JDBC();
                if (db.isConnected) {
                    ResultSet rs = db.getData("select * from barang");
                    while (rs != null && rs.next()) {
                        out.print("<tr>");
                        // Sesuaikan nama kolom dengan struktur tabel 'barang' (id_barang)
                        out.print("<td>" + rs.getInt("id_barang") + "</td>");
                        out.print("<td>" + rs.getString("nama") + "</td>");
                        out.print("</tr>");
                    }
                    db.disconnect();
                } else {
                    out.print("<tr><td colspan='2'>" + db.message + "</td></tr>");
                }
            %>
        </table>
    </body>
</html>
```

> **Perhatian Penamaan Kolom (`id_barang` vs `id`):** Pada skema database bagian **12.2.B**, kolom primary key tabel `barang` didefinisikan dengan nama `id_barang`. Jika di kode kamu memanggil `rs.getInt("id")`, JDBC akan melempar error `SQLException: Column 'id' not found`. Pastikan argumen di dalam `rs.getInt(...)` persis sama dengan nama kolom di tabel MariaDB milikmu (`id_barang`).

**Checkpoint 12.3:**
1. Klik kanan `daftarbarang.jsp` $\rightarrow$ pilih **Run File** (atau buka `http://localhost:8080/modul12/daftarbarang.jsp`).
2. Browser harus menampilkan tabel berisi data barang yang sebelumnya sudah masuk ke database (misalnya baris `1 | PC` dari pengujian `jdbc.jsp` pada bagian 12.2).

---

## 12.4 Insert Data (Menambah Data Melalui Form & Servlet)

Pada bagian `12.2`, perintah `INSERT` masih ditulis secara statis (*hardcoded*) di dalam `jdbc.jsp`. Sekarang kita akan menerapkan alur aplikasi web dinamis:

$$\text{tambahbarang.jsp (Form)} \xrightarrow{\text{POST}} \text{BarangServlet (Insert DB)} \xrightarrow{\text{sendRedirect}} \text{daftarbarang.jsp (Tabel)}$$

### A. Membuat Servlet `BarangServlet.java`

1. Klik kanan package `servlets` di dalam **Source Packages** $\rightarrow$ **New** $\rightarrow$ **Servlet**.
2. Beri nama class `BarangServlet` (pastikan package tetap `servlets`) $\rightarrow$ klik **Finish**.
3. Tambahkan `import classes.JDBC;` di bagian atas file, lalu sesuaikan isi method `processRequest` menjadi seperti berikut:

```java
package servlets;

import classes.JDBC;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "BarangServlet", urlPatterns = {"/BarangServlet"})
public class BarangServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        JDBC db = new JDBC();
        if (db.isConnected) {
            String nama = request.getParameter("nama");
            db.runQuery("insert into barang (nama) values ('" + nama + "')");
            db.disconnect();
        }

        // Mengarahkan browser berpindah ke halaman daftarbarang.jsp setelah insert selesai
        response.sendRedirect("daftarbarang.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
```

> **Perbedaan `forward` vs `sendRedirect`:**
> * Pada `PrakServlet` (12.1), kita menggunakan `request.getRequestDispatcher("index.jsp").forward(request, response)` agar data atribut di objek `request` tetap terbawa ke halaman tujuan.
> * Pada `BarangServlet` (12.4), kita menggunakan `response.sendRedirect("daftarbarang.jsp")` agar browser melakukan permintaan `GET` baru ke `daftarbarang.jsp`. Ini mencegah data ter-insert dua kali (*duplicate submission*) jika pengguna menekan tombol **Refresh** di browser.

### B. Membuat Halaman Form `tambahbarang.jsp`

1. Klik kanan folder **Web Pages** $\rightarrow$ **New** $\rightarrow$ **JSP** $\rightarrow$ beri nama `tambahbarang`.
2. Ganti isi file `tambahbarang.jsp` dengan kode berikut:

```jsp
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Tambah Barang</title>
    </head>
    <body>
        <h2>Form Tambah Barang</h2>
        <form method="post" action="BarangServlet">
            Nama Barang: <input type="text" name="nama" maxlength="20" required /><br /><br />
            <input type="submit" value="Tambah" />
        </form>
        <br />
        <a href="daftarbarang.jsp">&larr; Kembali ke Daftar Barang</a>
    </body>
</html>
```

**Checkpoint 12.4:**
1. Jalankan `tambahbarang.jsp` (**Run File**) atau klik tautan **+ Tambah Barang Baru** dari halaman `daftarbarang.jsp`.
2. Masukkan nama barang baru (misalnya `Monitor` atau `Keyboard`), lalu klik tombol **Tambah**.
3. Browser akan otomatis diarahkan ke `daftarbarang.jsp` dan data barang baru langsung tampil di baris paling bawah tabel.

---

## Panduan Mengulang di Rumah & Troubleshooting

### Tabel Troubleshooting Umum (12.3 & 12.4)

| Gejala / Pesan Error | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **`java.sql.SQLException: Column 'id' not found`** | Memanggil `rs.getInt("id")`, padahal nama kolom di database adalah `id_barang`. | Ubah pemanggilan menjadi `rs.getInt("id_barang")`. |
| **HTTP Status 404 – `/modul12/BarangServlet`** | Servlet dibuat manual sebagai *Java Class* biasa tanpa anotasi `@WebServlet` atau tanpa registrasi di `web.xml`. | Pastikan Servlet dibuat lewat menu **New $\rightarrow$ Servlet** atau tambahkan `@WebServlet(urlPatterns = {"/BarangServlet"})` di atas deklarasi class. |
| **Data tidak bertambah setelah klik Tambah, tapi tidak ada error** | Koneksi database gagal (`db.isConnected == false`) karena layanan MySQL mati atau password `root` salah, sehingga blok `if (db.isConnected)` dilewati lalu langsung `sendRedirect`. | Cek status MySQL di XAMPP Control Panel dan pastikan password di `JDBC.java` sudah sesuai. |
| **`Data truncation: Data too long for column 'nama'`** | Panjang input nama barang melebihi batas tipe kolom `VARCHAR(20)`. | Batasi input maksimal 20 karakter (tambahkan atribut `maxlength="20"` pada `<input>`) atau perbesar kolom di SQL dengan `ALTER TABLE barang MODIFY nama VARCHAR(100);`. |