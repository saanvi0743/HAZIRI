
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.sql.*;

@WebServlet("/edit-student")
public class EditStudentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId = (Long) session.getAttribute("facultyId");

        String studentId = req.getParameter("studentId");
        String fullName = req.getParameter("fullName");
        String rollNumber = req.getParameter("rollNumber");

        if (studentId == null || fullName == null || rollNumber == null ||
                fullName.trim().isEmpty() ||
                rollNumber.trim().isEmpty() ||
                fullName.trim().length() > 100 ||
                rollNumber.trim().length() > 50) {

            resp.sendRedirect("faculty-dashboard?error=invalid");
            return;
        }

        try {
            long id = Long.parseLong(studentId);

            try (Connection con = DB.getConnection()) {

                String sql =
                    "UPDATE students SET full_name = ?, roll_number = ? " +
                    "WHERE id = ? AND EXISTS (" +
                    "SELECT 1 FROM student_semesters ss " +
                    "JOIN faculty_subjects fs ON ss.semester = fs.semester " +
                    "WHERE ss.student_id = students.id " +
                    "AND fs.faculty_id = ?)";

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setString(1, fullName.trim());
                    ps.setString(2, rollNumber.trim());
                    ps.setLong(3, id);
                    ps.setLong(4, facultyId);

                    int updated = ps.executeUpdate();

                    if (updated > 0) {
                        resp.sendRedirect("faculty-dashboard?success=studentUpdated");
                    } else {
                        resp.sendRedirect("faculty-dashboard?error=notFound");
                    }
                }
            }

        } catch (NumberFormatException e) {
            resp.sendRedirect("faculty-dashboard?error=invalid");

        } catch (SQLIntegrityConstraintViolationException e) {
            resp.sendRedirect("faculty-dashboard?error=duplicateRoll");

        } catch (SQLException e) {
            throw new ServletException("Unable to update student details", e);
        }
    }
}
