<%@page import="classes.JDBC"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Uji Query JDBC</title>
    </head>
    <body>
        <%
            JDBC db = new JDBC();
            out.print(db.message + "<br />");

            if (db.isConnected) {
                db.runQuery("insert into barang (nama) values ('PC')");
                out.print(db.message + "<br />");

                db.disconnect();
                out.print(db.message + "<br />");
            }
        %>
    </body>
</html>
