package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String name = req.getParameter("name");
        String roll = req.getParameter("roll");
        String password = req.getParameter("password");
        String semester = req.getParameter("semester");

        // Handle null values
        name = (name == null) ? "" : name.trim();
        roll = (roll == null) ? "" : roll.trim();
        password = (password == null) ? "" : password;

        int sem;

        // Validate semester
        try {
            sem = Integer.parseInt(semester);
        } catch (Exception e) {
            resp.sendRedirect("register.jsp?error=Invalid+semester");
            return;
        }

        // Validate all fields
        if (name.isEmpty() || roll.isEmpty()
                || password.trim().isEmpty()
                || password.length() < 6
                || sem < 1 || sem > 8) {

            resp.sendRedirect("register.jsp?error=Please+enter+valid+details");
            return;
        }

        try (Connection con = DB.getConnection()) {

            con.setAutoCommit(false);

            // Register student
            long studentId;

            try (PreparedStatement p = con.prepareStatement(
                    "INSERT INTO students(roll_number, full_name, password_hash) VALUES(?,?,?)",
                    Statement.RETURN_GENERATED_KEYS)) {

                p.setString(1, roll);
                p.setString(2, name);
                p.setString(3, BCrypt.hashpw(password, BCrypt.gensalt()));

                p.executeUpdate();

                try (ResultSet keys = p.getGeneratedKeys()) {
                    keys.next();
                    studentId = keys.getLong(1);
                }
            }

            // Create semester
            long semesterId;

            try (PreparedStatement q = con.prepareStatement(
                    "INSERT INTO student_semesters(student_id, semester) VALUES(?,?)",
                    Statement.RETURN_GENERATED_KEYS)) {

                q.setLong(1, studentId);
                q.setInt(2, sem);
                q.executeUpdate();

                try (ResultSet keys = q.getGeneratedKeys()) {
                    keys.next();
                    semesterId = keys.getLong(1);
                }
            }

            // Add Semester 3 subjects automatically
            if (sem == 3) {

                String[] subjects = {
                    "DBMS",
                    "FEE",
                    "Programming in Java",
                    "CN"
                };

                try (PreparedStatement sub = con.prepareStatement(
                        "INSERT INTO subject_attendance(student_semester_id, subject_name) VALUES(?,?)")) {

                    for (String subject : subjects) {
                        sub.setLong(1, semesterId);
                        sub.setString(2, subject);
                        sub.addBatch();
                    }

                    sub.executeBatch();
                }
            }

            con.commit();

            resp.sendRedirect("login.jsp?created=1");

        } catch (SQLIntegrityConstraintViolationException e) {

            resp.sendRedirect("register.jsp?error=Roll+number+already+registered");

        } catch (SQLException e) {

            throw new IOException(e);
        }
    }
}
