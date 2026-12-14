<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Daftar Eksperimen</title>
    </head>
    <body>
        <h2>Daftar Eksperimen Model</h2>

        <%
            JDBC dbStat = new JDBC();
            if (dbStat.isConnected) {
                ResultSet rsStat = dbStat.getData(
                        "select count(*) as total, round(avg(akurasi), 2) as rata_rata, max(akurasi) as tertinggi from eksperimen");
                if (rsStat != null && rsStat.next()) {
                    int total = rsStat.getInt("total");
                    double rataRata = rsStat.getDouble("rata_rata");
                    double tertinggi = rsStat.getDouble("tertinggi");
                    out.print("<p><strong>Ringkasan Statistik:</strong><br />");
                    out.print("Jumlah Total Eksperimen: " + total + "<br />");
                    out.print("Rata-rata Akurasi: " + rataRata + "%<br />");
                    out.print("Akurasi Tertinggi: " + tertinggi + "%</p>");
                }
                dbStat.disconnect();
            } else {
                out.print("<p>" + dbStat.message + "</p>");
            }
        %>

        <p><a href="tambaheksperimen.jsp">Tambah Eksperimen</a></p>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr>
                <th>ID</th>
                <th>Nama Model</th>
                <th>Algoritma</th>
                <th>Akurasi (%)</th>
                <th>Status</th>
                <th>Aksi</th>
            </tr>
            <%
                JDBC db = new JDBC();
                if (db.isConnected) {
                    ResultSet rs = db.getData("select * from eksperimen");
                    while (rs != null && rs.next()) {
                        double akurasi = rs.getDouble("akurasi");
                        String status = (akurasi >= 80) ? "Baik" : "Perlu Ditingkatkan";
                        out.print("<tr>");
                        out.print("<td>" + rs.getInt("id") + "</td>");
                        out.print("<td>" + rs.getString("nama_model") + "</td>");
                        out.print("<td>" + rs.getString("algoritma") + "</td>");
                        out.print("<td>" + akurasi + "</td>");
                        out.print("<td>" + status + "</td>");
                        out.print("<td><a href='editeksperimen.jsp?id=" + rs.getInt("id") + "'>Update</a></td>");
                        out.print("</tr>");
                    }
                    db.disconnect();
                } else {
                    out.print("<tr><td colspan='6'>" + db.message + "</td></tr>");
                }
            %>
        </table>
    </body>
</html>
