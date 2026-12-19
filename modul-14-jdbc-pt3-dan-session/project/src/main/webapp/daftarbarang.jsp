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
                <th>Aksi</th>
            </tr>
            <%
                JDBC db = new JDBC();
                if (db.isConnected) {
                    ResultSet rs = db.getData("select * from barang");
                    while (rs != null && rs.next()) {
                        out.print("<tr>");
                        out.print("<td>" + rs.getInt("id_barang") + "</td>");
                        out.print("<td>" + rs.getString("nama") + "</td>");
                        out.print("<td><a href='BarangServlet?m=del&id=" + rs.getInt("id_barang") + "'>Delete</a>"
                                + " &nbsp; <a href='editbarang.jsp?id=" + rs.getInt("id_barang") + "'>Update</a></td>");
                        out.print("</tr>");
                    }
                    db.disconnect();
                } else {
                    out.print("<tr><td colspan='3'>" + db.message + "</td></tr>");
                }
            %>
        </table>
    </body>
</html>
