
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.sql.*;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/add-student")
public class AddStudentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId = (Long) session.getAttribute("facultyId");

        String name = req.getParameter("name");
        String roll = req.getParameter("roll");
        String password = req.getParameter("password");
        String semester = req.getParameter("semester");

        name = name == null ? "" : name.trim();
        roll = roll == null ? "" : roll.trim();
        password = password == null ? "" : password;

        int sem;

        try {
            sem = Integer.parseInt(semester);
        } catch (Exception e) {
            resp.sendRedirect("faculty-dashboard?error=invalid");
            return;
        }

        if (name.isEmpty() || roll.isEmpty() ||
                password.trim().isEmpty() ||
                password.length() < 6 ||
                name.length() > 100 ||
                roll.length() > 50 ||
                sem < 1 || sem > 8) {

            resp.sendRedirect("faculty-dashboard?error=invalid");
            return;
        }

        try (Connection con = DB.getConnection()) {

            con.setAutoCommit(false);

            try {
                // Check faculty's assigned semester
                try (PreparedStatement check = con.prepareStatement(
                        "SELECT 1 FROM faculty_subjects " +
                        "WHERE faculty_id = ? AND semester = ? LIMIT 1")) {

                    check.setLong(1, facultyId);
                    check.setInt(2, sem);

                    try (ResultSet rs = check.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            resp.sendRedirect("faculty-dashboard?error=notAssigned");
                            return;
                        }
                    }
                }

                // Add student
                long studentId;

                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO students " +
                        "(roll_number, full_name, password_hash) VALUES (?, ?, ?)",
                        Statement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, roll);
                    ps.setString(2, name);
                    ps.setString(3, BCrypt.hashpw(password, BCrypt.gensalt()));

                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Student ID was not generated");
                        }
                        studentId = keys.getLong(1);
                    }
                }

                // Add semester
                long semesterId;

                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO student_semesters (student_id, semester) VALUES (?, ?)",
                        Statement.RETURN_GENERATED_KEYS)) {

                    ps.setLong(1, studentId);
                    ps.setInt(2, sem);
                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Semester ID was not generated");
                        }
                        semesterId = keys.getLong(1);
                    }
                }

                // Automatically add Semester 3 subjects
                if (sem == 3) {

                    String[] subjects = {
                        "DBMS",
                        "FEE",
                        "Programming in Java",
                        "CN"
                    };

                    try (PreparedStatement ps = con.prepareStatement(
                            "INSERT INTO subject_attendance " +
                            "(student_semester_id, subject_name) VALUES (?, ?)")) {

                        for (String subject : subjects) {
                            ps.setLong(1, semesterId);
                            ps.setString(2, subject);
                            ps.addBatch();
                        }

                        ps.executeBatch();
                    }
                }

                con.commit();

                resp.sendRedirect("faculty-dashboard?success=studentAdded");

            } catch (SQLIntegrityConstraintViolationException e) {
                con.rollback();
                resp.sendRedirect("faculty-dashboard?error=duplicateRoll");

            } catch (SQLException e) {
                con.rollback();
                throw e;
            }

        } catch (SQLException e) {
            throw new ServletException("Unable to add student", e);
        }
    }
}
