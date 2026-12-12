
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;

import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

@WebServlet("/save-faculty-attendance")
public class SaveFacultyAttendanceServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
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

        Connection con = null;

        try {
            // Validate basic details
            int semester = Integer.parseInt(semesterText);

            if (semester < 1 || semester > 8 ||
                    subject == null || subject.trim().isEmpty() ||
                    classDate == null || classDate.trim().isEmpty()) {
                throw new IllegalArgumentException();
            }

            subject = subject.trim();

            LocalDate date = LocalDate.parse(classDate);

            // Preserve the order of student IDs from the form
            List<Long> uniqueIds = new ArrayList<>();
            Set<Long> seenIds = new HashSet<>();
            List<String> statuses = new ArrayList<>();

            String[] studentIds = req.getParameterValues("studentIds");

            if (studentIds == null || studentIds.length == 0) {
                resp.sendRedirect("faculty-dashboard?error=noStudents");
                return;
            }

            // Read and validate attendance submitted by faculty
            for (String idText : studentIds) {

                long studentId = Long.parseLong(idText);

                if (!seenIds.add(studentId)) {
                    throw new IllegalArgumentException();
                }

                uniqueIds.add(studentId);

                String status = req.getParameter("status_" + studentId);

                if (!"P".equals(status) && !"A".equals(status)) {
                    throw new IllegalArgumentException();
                }

                statuses.add(status);
            }

            con = DB.getConnection();
            con.setAutoCommit(false);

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
                        con.rollback();
                        resp.sendError(
                                HttpServletResponse.SC_FORBIDDEN,
                                "This subject is not assigned to you."
                        );
                        return;
                    }
                }
            }

            // Get all students enrolled in this semester
            Set<Long> enrolledIds = new HashSet<>();

            String studentSql =
                    "SELECT s.id FROM students s " +
                    "JOIN student_semesters ss ON ss.student_id=s.id " +
                    "WHERE ss.semester=?";

            try (PreparedStatement ps = con.prepareStatement(studentSql)) {

                ps.setInt(1, semester);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        enrolledIds.add(rs.getLong("id"));
                    }
                }
            }

            // Ensure submitted students exactly match enrolled students
            if (uniqueIds.size() != enrolledIds.size()
                    || !enrolledIds.equals(new HashSet<>(uniqueIds))) {

                con.rollback();
                resp.sendRedirect("faculty-dashboard?error=studentMismatch");
                return;
            }

            // Create attendance session
            long sessionId;

            String sessionSql =
                    "INSERT INTO attendance_sessions " +
                    "(faculty_id, semester, subject_name, class_date) " +
                    "VALUES (?, ?, ?, ?)";

            try (PreparedStatement ps = con.prepareStatement(
                    sessionSql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setLong(1, facultyId);
                ps.setInt(2, semester);
                ps.setString(3, subject);
                ps.setDate(4, java.sql.Date.valueOf(date));

                ps.executeUpdate();

                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException(
                                "Could not create attendance session."
                        );
                    }

                    sessionId = rs.getLong(1);
                }
            }

            // Save attendance records in the same order as student IDs
            String recordSql =
                    "INSERT INTO attendance_records " +
                    "(session_id, student_id, status) VALUES (?, ?, ?)";

            try (PreparedStatement ps = con.prepareStatement(recordSql)) {

                for (int i = 0; i < uniqueIds.size(); i++) {

                    ps.setLong(1, sessionId);
                    ps.setLong(2, uniqueIds.get(i));
                    ps.setString(3, statuses.get(i));

                    ps.addBatch();
                }

                ps.executeBatch();
            }

            // Commit everything
            con.commit();

            resp.sendRedirect("faculty-dashboard?success=attendanceSaved");

        } catch (IllegalArgumentException e) {

            rollbackQuietly(con);
            resp.sendRedirect("faculty-dashboard?error=invalidData");

        } catch (SQLException e) {

            rollbackQuietly(con);

            // Duplicate subject/date attendance or another database error
            if (e.getErrorCode() == 1062) {
                resp.sendRedirect("faculty-dashboard?error=alreadyMarked");
            } else {
                throw new ServletException(e);
            }

        } finally {

            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    private void rollbackQuietly(Connection con) {
        if (con != null) {
            try {
                con.rollback();
            } catch (SQLException ignored) {
            }
        }
    }
}
