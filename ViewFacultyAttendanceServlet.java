
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/view-faculty-attendance")
public class ViewFacultyAttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // Check faculty login
        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId =
                ((Number) session.getAttribute("facultyId")).longValue();

        String semesterText = req.getParameter("semester");
        String subject = req.getParameter("subject");
        String classDate = req.getParameter("classDate");

        try {
            int semester = Integer.parseInt(semesterText);

            if (semester < 1 || semester > 8 ||
                    subject == null || subject.trim().isEmpty() ||
                    classDate == null || classDate.trim().isEmpty()) {
                throw new IllegalArgumentException();
            }

            subject = subject.trim();
            java.time.LocalDate date = java.time.LocalDate.parse(classDate);

            try (Connection con = DB.getConnection()) {

                // Verify faculty subject assignment
                String assignmentSql =
                        "SELECT id FROM faculty_subjects " +
                        "WHERE faculty_id=? AND semester=? AND subject_name=?";

                try (PreparedStatement ps = con.prepareStatement(assignmentSql)) {
                    ps.setLong(1, facultyId);
                    ps.setInt(2, semester);
                    ps.setString(3, subject);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            resp.sendError(
                                    HttpServletResponse.SC_FORBIDDEN,
                                    "This subject is not assigned to you."
                            );
                            return;
                        }
                    }
                }

                // Fetch attendance records for the selected date
                String sql =
                        "SELECT s.roll_number, s.full_name, ar.status " +
                        "FROM attendance_sessions ats " +
                        "JOIN attendance_records ar ON ats.id = ar.session_id " +
                        "JOIN students s ON ar.student_id = s.id " +
                        "JOIN student_semesters ss ON ss.student_id = s.id " +
                        "WHERE ats.faculty_id=? " +
                        "AND ats.semester=? " +
                        "AND ats.subject_name=? " +
                        "AND ats.class_date=? " +
                        "AND ss.semester=? " +
                        "ORDER BY s.roll_number";

                List<Map<String, Object>> records = new ArrayList<>();

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setLong(1, facultyId);
                    ps.setInt(2, semester);
                    ps.setString(3, subject);
                    ps.setDate(4, java.sql.Date.valueOf(date));
                    ps.setInt(5, semester);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {

                            Map<String, Object> record = new HashMap<>();

                            record.put("rollNumber",
                                    rs.getString("roll_number"));

                            record.put("fullName",
                                    rs.getString("full_name"));

                            record.put("status",
                                    rs.getString("status"));

                            records.add(record);
                        }
                    }
                }

                req.setAttribute("records", records);
                req.setAttribute("semester", semester);
                req.setAttribute("subject", subject);
                req.setAttribute("classDate", classDate);

                req.getRequestDispatcher(
                        "/view-faculty-attendance.jsp"
                ).forward(req, resp);
            }

        } catch (IllegalArgumentException e) {

            resp.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Please select valid semester, subject and date."
            );

        } catch (SQLException e) {

            throw new ServletException(e);
        }
    }
}
