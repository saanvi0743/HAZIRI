package com.haziri;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebFilter("/*")
public class AuthFilter implements Filter {

    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("semesterId") == null) {

            Cookie[] cookies = req.getCookies();

            if (cookies != null) {
                for (Cookie c : cookies) {

                    if ("HAZIRI_REMEMBER".equals(c.getName())) {

                        try (Connection con = DB.getConnection();
                             PreparedStatement ps = con.prepareStatement(
                                "SELECT s.id, s.roll_number, s.full_name, " +
                                "ss.id AS semester_id, ss.semester " +
                                "FROM remember_tokens rt " +
                                "JOIN students s ON s.id = rt.student_id " +
                                "JOIN student_semesters ss ON ss.id = rt.student_semester_id " +
                                "WHERE rt.token_hash = ? AND rt.expires_at > NOW()")) {

                            ps.setString(1, TokenUtil.hash(c.getValue()));

                            try (ResultSet rs = ps.executeQuery()) {
                                if (rs.next()) {
                                    HttpSession restored = req.getSession(true);

                                    restored.setAttribute("studentId", rs.getLong("id"));
                                    restored.setAttribute("rollNumber", rs.getString("roll_number"));
                                    restored.setAttribute("fullName", rs.getString("full_name"));
                                    restored.setAttribute("semesterId", rs.getLong("semester_id"));
                                    restored.setAttribute("semester", rs.getInt("semester"));
                                }
                            }

                        } catch (SQLException ignored) {
                        }

                        break;
                    }
                }
            }
        }

        chain.doFilter(request, response);
    }
}