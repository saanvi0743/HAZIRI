package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.security.SecureRandom;
import java.util.Base64;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String roll = req.getParameter("roll");
        String password = req.getParameter("password");
        String semester = req.getParameter("semester");

        // Handle null values
        roll = (roll == null) ? "" : roll.trim();
        password = (password == null) ? "" : password;

        int sem;

        // Validate semester
        try {
            sem = Integer.parseInt(semester);
        } catch (Exception e) {
            resp.sendRedirect("login.jsp?error=Select+semester");
            return;
        }

        // Reject blank inputs (but preserve password exactly as entered)
        if (roll.isEmpty() || password.trim().isEmpty()
                || sem < 1 || sem > 8) {

            resp.sendRedirect("login.jsp?error=Enter+valid+details");
            return;
        }

        try (Connection con = DB.getConnection();
             PreparedStatement p = con.prepareStatement(
                "SELECT s.*, ss.id AS sid FROM students s " +
                "JOIN student_semesters ss ON ss.student_id = s.id " +
                "WHERE s.roll_number = ? AND ss.semester = ?")) {

            p.setString(1, roll);
            p.setInt(2, sem);

            try (ResultSet rs = p.executeQuery()) {

                // Check roll number and password
                if (!rs.next() ||
                        !BCrypt.checkpw(password, rs.getString("password_hash"))) {

                    resp.sendRedirect(
                        "login.jsp?error=Invalid+login+details+or+semester");
                    return;
                }

                // Create session
                HttpSession session = req.getSession(true);

                session.setAttribute("studentId", rs.getLong("id"));
                session.setAttribute("semesterId", rs.getLong("sid"));
                session.setAttribute("rollNumber", rs.getString("roll_number"));
                session.setAttribute("fullName", rs.getString("full_name"));
                session.setAttribute("semester", sem);

                session.setMaxInactiveInterval(1800);

                // Remember login for 30 days
                if ("on".equals(req.getParameter("remember"))) {

                    byte[] b = new byte[32];
                    new SecureRandom().nextBytes(b);

                    String token = Base64.getUrlEncoder()
                            .withoutPadding()
                            .encodeToString(b);

                    try (PreparedStatement save = con.prepareStatement(
                        "INSERT INTO remember_tokens " +
                        "(student_id, student_semester_id, token_hash, expires_at) " +
                        "VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL 30 DAY))")) {

                        save.setLong(1, rs.getLong("id"));
                        save.setLong(2, rs.getLong("sid"));
                        save.setString(3, TokenUtil.hash(token));

                        save.executeUpdate();
                    }

                    Cookie c = new Cookie("HAZIRI_REMEMBER", token);
                    c.setHttpOnly(true);
                    c.setPath("/haziri");
                    c.setMaxAge(2592000);
                    c.setSecure(req.isSecure());

                    resp.addCookie(c);
                }

                resp.sendRedirect("dashboard");
            }

        } catch (SQLException e) {
            throw new IOException(e);
        }
    }
}
