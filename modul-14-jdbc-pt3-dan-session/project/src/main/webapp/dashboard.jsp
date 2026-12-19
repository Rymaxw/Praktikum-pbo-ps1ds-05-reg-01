<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Date" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    String username = (String) session.getAttribute("username");
    String namaLengkap = (String) session.getAttribute("namaLengkap");

    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard</title>
    <style>
        body { font-family: sans-serif; background: #f4f6f8; }
        .container { max-width: 650px; margin: 40px auto; background: white; padding: 24px; border-radius: 8px; border: 1px solid #ddd; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #eee; padding-bottom: 12px; margin-bottom: 20px; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        td { padding: 10px; border-bottom: 1px solid #eee; font-size: 14px; }
        td:first-child { font-weight: bold; width: 40%; color: #334155; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <span>Halo, <b><%= namaLengkap %></b> (@<%= username %>)</span>
            <a href="AuthServlet?action=logout" style="color: #dc2626;">Logout</a>
        </div>

        <h4 style="margin: 0 0 8px 0;">Metadata HttpSession Aktif</h4>
        <table>
            <tr>
                <td>JSESSIONID</td>
                <td><code><%= session.getId() %></code></td>
            </tr>
            <tr>
                <td>Waktu Dibuat</td>
                <td><%= new Date(session.getCreationTime()) %></td>
            </tr>
            <tr>
                <td>Akses Terakhir</td>
                <td><%= new Date(session.getLastAccessedTime()) %></td>
            </tr>
            <tr>
                <td>Max Inactive Interval</td>
                <td><%= session.getMaxInactiveInterval() %> detik</td>
            </tr>
        </table>
    </div>
</body>
</html>
