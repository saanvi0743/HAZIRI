
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/faculty-dashboard")
public class FacultyDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId = (Long) session.getAttribute("facultyId");

        List<String[]> subjects = new ArrayList<>();
        List<String[]> students = new ArrayList<>();

        try (Connection con = DB.getConnection()) {

            // Load faculty subjects
            String subjectSql =
                "SELECT semester, subject_name " +
                "FROM faculty_subjects WHERE faculty_id = ? " +
                "ORDER BY semester, subject_name";

            try (PreparedStatement ps = con.prepareStatement(subjectSql)) {

                ps.setLong(1, facultyId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        subjects.add(new String[]{
                            String.valueOf(rs.getInt("semester")),
                            rs.getString("subject_name")
                        });
                    }
                }
            }

            // Load students from faculty's assigned semesters
            String studentSql =
                "SELECT DISTINCT s.id, s.roll_number, s.full_name " +
                "FROM students s " +
                "JOIN student_semesters ss ON s.id = ss.student_id " +
                "JOIN faculty_subjects fs ON ss.semester = fs.semester " +
                "WHERE fs.faculty_id = ? " +
                "ORDER BY s.roll_number";

            try (PreparedStatement ps = con.prepareStatement(studentSql)) {

                ps.setLong(1, facultyId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        students.add(new String[]{
                            String.valueOf(rs.getLong("id")),
                            rs.getString("roll_number"),
                            rs.getString("full_name")
                        });
                    }
                }
            }

        } catch (SQLException e) {
            throw new ServletException("Unable to load faculty dashboard data", e);
        }

        req.setAttribute("subjects", subjects);
        req.setAttribute("students", students);

        req.getRequestDispatcher("faculty-dashboard.jsp").forward(req, resp);
    }
}
