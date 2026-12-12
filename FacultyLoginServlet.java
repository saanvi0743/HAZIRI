package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/faculty-login")
public class FacultyLoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String email = req.getParameter("email");
        String password = req.getParameter("password");

        email = (email == null) ? "" : email.trim();
        password = (password == null) ? "" : password;

        if (email.isEmpty() || password.trim().isEmpty()) {
            resp.sendRedirect("faculty-login.jsp?error=Enter+valid+details");
            return;
        }

        try (Connection con = DB.getConnection();
             PreparedStatement p = con.prepareStatement(
                 "SELECT id, full_name, email, password_hash " +
                 "FROM faculty WHERE email = ?")) {

            p.setString(1, email);

            try (ResultSet rs = p.executeQuery()) {

                if (!rs.next() ||
                    !BCrypt.checkpw(password, rs.getString("password_hash"))) {

                    resp.sendRedirect(
                        "faculty-login.jsp?error=Invalid+email+or+password");
                    return;
                }

                HttpSession session = req.getSession(true);

                session.setAttribute("facultyId", rs.getLong("id"));
                session.setAttribute("facultyName", rs.getString("full_name"));
                session.setAttribute("facultyEmail", rs.getString("email"));

                session.setMaxInactiveInterval(1800);

                resp.sendRedirect("faculty-dashboard");
            }

        } catch (SQLException e) {
            throw new IOException(e);
        }
    }
}
