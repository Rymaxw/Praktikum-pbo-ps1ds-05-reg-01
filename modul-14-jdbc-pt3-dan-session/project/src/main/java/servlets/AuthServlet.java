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

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        JDBC db = new JDBC();

        try {
            if (db.isConnected) {
                String safeUser = username.replace("'", "''");
                String safePass = password.replace("'", "''");
                String sql = "SELECT nama_lengkap FROM users WHERE username = '" + safeUser + "' AND password = '" + safePass + "'";

                ResultSet rs = db.getData(sql);

                if (rs != null && rs.next()) {
                    HttpSession session = request.getSession();
                    session.setAttribute("username", username);
                    session.setAttribute("namaLengkap", rs.getString("nama_lengkap"));
                    response.sendRedirect("dashboard.jsp");
                } else {
                    response.sendRedirect("login.jsp?error=1");
                }
            } else {
                throw new ServletException("Koneksi database gagal: " + db.message);
            }
        } catch (Exception e) {
            throw new ServletException(e);
        } finally {
            db.disconnect();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("logout".equals(request.getParameter("action"))) {
            HttpSession session = request.getSession(false);

            if (session != null) {
                session.invalidate();
            }

            response.sendRedirect("login.jsp");
        }
    }
}
