
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/campus-updates")
public class CampusUpdatesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        List<Map<String, Object>> updates = new ArrayList<>();

        String sql = "SELECT * FROM campus_updates ORDER BY created_at DESC";

        try (Connection con = DB.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> update = new HashMap<>();

                update.put("id", rs.getInt("id"));
                update.put("title", rs.getString("title"));
                update.put("category", rs.getString("category"));
                update.put("event_date", rs.getDate("event_date"));
                update.put("event_time", rs.getString("event_time"));
                update.put("venue", rs.getString("venue"));
                update.put("description", rs.getString("description"));
                update.put("poster_filename", rs.getString("poster_filename"));

                updates.add(update);
            }

            req.setAttribute("updates", updates);
            req.getRequestDispatcher("campus-updates.jsp")
               .forward(req, resp);

        } catch (Exception e) {
            throw new ServletException("Unable to load campus updates", e);
        }
    }
}
