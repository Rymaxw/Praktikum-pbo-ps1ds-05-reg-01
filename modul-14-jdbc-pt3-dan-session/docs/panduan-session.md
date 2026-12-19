# 14.3 Session

**Session** adalah mekanisme penyimpanan data pengguna sementara di sisi **server** untuk mengatasi sifat protokol HTTP yang *stateless* (tidak mengingat status antar-permintaan). Dalam teknologi Java Web (JSP/Servlet), session dikelola melalui objek `HttpSession`.

Ketika pengguna mengakses halaman JSP untuk pertama kali, server otomatis membuatkan sesi kosong dengan identitas unik berupa **`JSESSIONID`** yang dikirimkan ke browser melalui *Cookie*. Saat pengguna berhasil login, aplikasi mengisi atribut identitas ke dalam sesi tersebut agar server mengenali pengguna di setiap perpindahan halaman.

### Method Utama `HttpSession`

| Method | Fungsi | Contoh Penggunaan | 
| ----- | ----- | ----- | 
| `setAttribute(String name, Object value)` | Menyimpan data ke dalam sesi aktif. | `session.setAttribute("username", "admin");` | 
| `getAttribute(String name)` | Mengambil data dari sesi (perlu *type casting* dari `Object`). | `String u = (String) session.getAttribute("username");` | 
| `removeAttribute(String name)` | Menghapus satu atribut tertentu tanpa mematikan sesi. | `session.removeAttribute("username");` | 
| `invalidate()` | Menghancurkan seluruh sesi beserta semua data di dalamnya (untuk *Logout*). | `session.invalidate();` | 
| `getId()` | Mengambil string ID unik sesi (`JSESSIONID`) yang aktif. | `session.getId();` | 
| `getCreationTime()` | Mengambil waktu pembuatan sesi dalam format milidetik (*epoch*). | `new Date(session.getCreationTime());` | 

## Studi Kasus Praktikum: Autentikasi & Inspeksi Metadata Session

Pada praktikum ini, Anda akan membangun siklus autentikasi lengkap (**Login** $\rightarrow$ **Dashboard Terproteksi** $\rightarrow$ **Logout**) untuk membuktikan bagaimana data pengguna dan informasi sesi dipertahankan di server lintas halaman.

### Arsitektur & Alur Kerja

1. **`login.jsp`**: Halaman gerbang masuk berisi form kredensial pengguna.

2. **`AuthServlet.java`**: *Controller* yang memverifikasi akun pada tabel `users` melalui class `JDBC`, mengisi `HttpSession` saat login berhasil, dan memanggil `session.invalidate()` saat logout.

3. **`dashboard.jsp`**: Halaman terproteksi yang memeriksa keberadaan atribut sesi sebelum menampilkan informasi akun serta metadata teknis `HttpSession`.

### Persiapan Database: Menambahkan Tabel `users`

Jalankan perintah SQL berikut pada database **`test`** (sesuai konfigurasi URL pada `JDBC.java`) melalui phpMyAdmin atau MySQL client untuk menyiapkan tabel dan data akun uji coba:

```
-- Membuat tabel users pada database aktif (test)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    nama_lengkap VARCHAR(100) NOT NULL
);

-- Mengisi akun uji coba awal agar praktikan dapat langsung menguji siklus Login & Session
INSERT INTO users (username, password, nama_lengkap) VALUES
('admin', 'admin123', 'Administrator'),
('mhs01', 'pass123', 'Budi Santoso');

```

### Langkah 1: Membuat Servlet Autentikasi (`AuthServlet.java`)

Buat file Servlet baru bernama `AuthServlet.java` di dalam package **`servlets`**, lalu tuliskan kode berikut:

```
package servlets;

import classes.JDBC;
import java.io.IOException;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {

    // doPost digunakan untuk memproses pengiriman data sensitif (form login)
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // Membuka koneksi menggunakan helper class JDBC yang sudah tersedia
        JDBC db = new JDBC();

        try {
            if (db.isConnected) {
                // Sanitasi sederhana tanda kutip tunggal (pada aplikasi produksi, gunakan PreparedStatement)
                String safeUser = username.replace("'", "''");
                String safePass = password.replace("'", "''");
                String sql = "SELECT nama_lengkap FROM users WHERE username = '" + safeUser + "' AND password = '" + safePass + "'";

                ResultSet rs = db.getData(sql);

                if (rs != null && rs.next()) {
                    // 1. Mengambil objek HttpSession aktif milik pengguna
                    HttpSession session = request.getSession();

                    // 2. Mengisi identitas pengguna ke dalam sesi server sebagai "tiket" akses lintas halaman
                    session.setAttribute("username", username);
                    session.setAttribute("namaLengkap", rs.getString("nama_lengkap"));

                    // 3. Mengarahkan pengguna ke halaman dashboard terproteksi setelah sesi diisi
                    response.sendRedirect("dashboard.jsp");
                } else {
                    // Mengirim parameter query '?error=1' untuk memberi sinyal gagal login ke login.jsp
                    response.sendRedirect("login.jsp?error=1");
                }
            } else {
                throw new ServletException("Koneksi database gagal: " + db.message);
            }
        } catch (Exception e) {
            throw new ServletException(e);
        } finally {
            // Memastikan koneksi database selalu ditutup setelah proses selesai
            db.disconnect();
        }
    }

    // doGet digunakan untuk menangani aksi berbasis tautan navigasi (Logout)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("logout".equals(request.getParameter("action"))) {
            // Parameter 'false' mencegah server membuat session baru jika sesi pengguna sebelumnya sudah hangus
            HttpSession session = request.getSession(false);

            if (session != null) {
                // Menghancurkan seluruh data sesi dan menghanguskan JSESSIONID di server
                session.invalidate();
            }

            response.sendRedirect("login.jsp");
        }
    }
}

```

### Langkah 2: Membuat Halaman Login (`login.jsp`)

Buat file JSP baru bernama `login.jsp` di dalam folder **`Web Pages`**:

```
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Guard Redirect: Jika atribut 'username' masih ada di session, pengguna langsung diarahkan ke dashboard
    if (session.getAttribute("username") != null) {
        response.sendRedirect("dashboard.jsp");
        return; // Menghentikan eksekusi kode JSP di bawahnya setelah redirect
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Login</title>
    <style>
        /* Flexbox centering: menengahkan kotak form tepat di tengah layar secara vertikal & horizontal */
        body { font-family: sans-serif; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; background: #f4f6f8; }
        .box { background: white; padding: 24px; border-radius: 8px; border: 1px solid #ddd; width: 280px; }
        input, button { width: 100%; padding: 8px; margin-top: 8px; box-sizing: border-box; }
        button { background: #0284c7; color: white; border: none; border-radius: 4px; cursor: pointer; }
    </style>
</head>
<body>
    <div class="box">
        <h3 style="margin-top: 0;">Login Sistem</h3>

        <%-- Membaca parameter URL '?error=1' yang dikirim oleh AuthServlet saat kredensial tidak cocok --%>
        <% if (request.getParameter("error") != null) { %>
            <p style="color: red; font-size: 13px;">Username / password salah!</p>
        <% } %>

        <%-- Form mengirim kredensial via metode POST menuju URL mapping @WebServlet("/AuthServlet") --%>
        <form method="post" action="AuthServlet">
            <input type="text" name="username" placeholder="Username" required />
            <input type="password" name="password" placeholder="Password" required />
            <button type="submit">Masuk</button>
        </form>
    </div>
</body>
</html>

```

### Langkah 3: Membuat Halaman Terproteksi (`dashboard.jsp`)

Buat file JSP baru bernama `dashboard.jsp` di dalam folder **`Web Pages`** untuk memverifikasi sesi sekaligus menampilkan metadata internal `HttpSession`:

```
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Date" %>
<%
    // 1. Mencegah browser menyimpan salinan halaman di cache lokal agar tombol 'Back' tidak membocorkan isi halaman setelah logout
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // 2. Mengambil data dari objek implisit 'session' (wajib di-casting dari Object ke String)
    String username = (String) session.getAttribute("username");
    String namaLengkap = (String) session.getAttribute("namaLengkap");

    // 3. Proteksi Rute (Route Guard): Jika atribut bernilai null (belum login / sudah logout), tendang ke login.jsp
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
ber
</html>

```

## Skenario Pengujian & Observasi Kelas

Lakukan 4 pengujian berikut secara berurutan untuk memverifikasi perilaku `HttpSession`:

1. **Akses Paksa Tanpa Login:** Buka URL `http://localhost:8080/modul14/dashboard.jsp` secara langsung sebelum login. Pastikan sistem otomatis mengalihkan Anda ke `login.jsp`.

2. **Validasi Gagal:** Masukkan username valid dengan password salah. Pastikan halaman menampilkan pesan peringatan berwarna merah (`?error=1`).

3. **Login Berhasil & Inspeksi `JSESSIONID`:** Masuk menggunakan salah satu akun uji coba (`admin` / `admin123` atau `mhs01` / `pass123`). Buka **Browser DevTools (`F12`)** $\rightarrow$ **Application** $\rightarrow$ **Cookies**, lalu cocokkan nilai cookie `JSESSIONID` dengan **Session ID** yang tampil di `dashboard.jsp`. Lakukan *refresh* halaman dan perhatikan bahwa **Waktu Dibuat** tetap sama, sedangkan **Akses Terakhir** terus diperbarui.

4. **Logout & Uji Tombol *Back*:** Klik tautan **Logout**, lalu tekan tombol **Back** di browser. Pastikan halaman `dashboard.jsp` tidak dapat diakses kembali karena sesi telah dihancurkan oleh `session.invalidate()`.

## Latihan Mandiri (Pengembangan)

1. Ubah batas waktu *timeout* sesi menjadi **15 detik** menggunakan `session.setMaxInactiveInterval(15)` di dalam `AuthServlet.java`, lalu diamkan halaman `dashboard.jsp` selama 20 detik sebelum me-*refresh* halaman untuk mengamati efek *session expiration* otomatis.

2. Tambahkan kolom `role` (`admin` atau `mahasiswa`) pada tabel `users`, simpan ke dalam `HttpSession` saat login, dan tampilkan informasi role tersebut di halaman `dashboard.jsp`.