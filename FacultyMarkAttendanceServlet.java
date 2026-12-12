
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/faculty-mark-attendance")
public class FacultyMarkAttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req,
                         HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId =
            ((Number) session.getAttribute("facultyId")).longValue();

        String semesterText = req.getParameter("semester");
        String subject = req.getParameter("subject");
        String date = req.getParameter("classDate");

        try {
            int semester = Integer.parseInt(semesterText);

            if (semester < 1 || semester > 8 ||
                    subject == null || subject.trim().isEmpty() ||
                    date == null || date.trim().isEmpty()) {
                throw new IllegalArgumentException();
            }

            try (Connection con = DB.getConnection()) {

                // Verify faculty assignment
                String assignmentSql =
                    "SELECT id FROM faculty_subjects " +
                    "WHERE faculty_id=? AND semester=? AND subject_name=?";

                try (PreparedStatement ps =
                         con.prepareStatement(assignmentSql)) {

                    ps.setLong(1, facultyId);
                    ps.setInt(2, semester);
                    ps.setString(3, subject.trim());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            resp.sendError(
                                HttpServletResponse.SC_FORBIDDEN,
                                "Subject not assigned to this faculty."
                            );
                            return;
                        }
                    }
                }

                // Fetch enrolled students
                String studentSql =
                    "SELECT s.id, s.roll_number, s.full_name " +
                    "FROM students s " +
                    "JOIN student_semesters ss ON ss.student_id=s.id " +
                    "WHERE ss.semester=? ORDER BY s.roll_number";

                List<Map<String, Object>> students = new ArrayList<>();

                try (PreparedStatement ps =
                         con.prepareStatement(studentSql)) {

                    ps.setInt(1, semester);

                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> student = new HashMap<>();

                            student.put("id", rs.getLong("id"));
                            student.put("rollNumber",
                                        rs.getString("roll_number"));
                            student.put("fullName",
                                        rs.getString("full_name"));

                            students.add(student);
                        }
                    }
                }

                req.setAttribute("students", students);
                req.setAttribute("semester", semester);
                req.setAttribute("subject", subject);
                req.setAttribute("classDate", date);

                req.getRequestDispatcher(
                    "/faculty-mark-attendance.jsp"
                ).forward(req, resp);
            }

        } catch (IllegalArgumentException e) {
            resp.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Please select valid attendance details."
            );
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
