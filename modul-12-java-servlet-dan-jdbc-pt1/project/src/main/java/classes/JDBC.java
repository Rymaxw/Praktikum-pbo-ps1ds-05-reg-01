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
            con = DriverManager.getConnection(url, "root", "white44");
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
