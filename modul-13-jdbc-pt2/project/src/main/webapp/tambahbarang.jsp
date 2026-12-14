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