
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

@WebServlet("/upload-attendance")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class UploadAttendanceServlet extends HttpServlet {

    private static class AttendanceEntry {
        long studentId;
        String status;

        AttendanceEntry(long studentId, String status) {
            this.studentId = studentId;
            this.status = status;
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId =
            ((Number) session.getAttribute("facultyId")).longValue();

        String semesterText = req.getParameter("semester");
        String subject = req.getParameter("subject");
        String dateText = req.getParameter("classDate");

        int semester;
        LocalDate classDate;

        try {
            semester = Integer.parseInt(semesterText);
            classDate = LocalDate.parse(dateText);
        } catch (Exception e) {
            resp.sendRedirect("faculty-dashboard?error=Invalid+details");
            return;
        }

        if (semester < 1 || semester > 8 ||
                subject == null || subject.trim().isEmpty()) {
            resp.sendRedirect("faculty-dashboard?error=Invalid+subject");
            return;
        }

        Part file = req.getPart("attendanceFile");

        if (file == null || file.getSize() == 0 ||
                file.getSize() > 5 * 1024 * 1024 ||
                file.getSubmittedFileName() == null ||
                !file.getSubmittedFileName().toLowerCase().endsWith(".xlsx")) {

            resp.sendRedirect("faculty-dashboard?error=Upload+valid+xlsx");
            return;
        }

        String assignmentSql =
            "SELECT id FROM faculty_subjects " +
            "WHERE faculty_id=? AND semester=? AND subject_name=?";

        String studentSql =
            "SELECT s.id, s.roll_number " +
            "FROM students s " +
            "JOIN student_semesters ss ON ss.student_id=s.id " +
            "WHERE ss.semester=?";

        String sessionSql =
            "INSERT INTO attendance_sessions " +
            "(faculty_id, semester, subject_name, class_date) " +
            "VALUES (?, ?, ?, ?)";

        String recordSql =
            "INSERT INTO attendance_records " +
            "(session_id, student_id, status) VALUES (?, ?, ?)";

        try (Connection con = DB.getConnection()) {

            con.setAutoCommit(false);

            try {
                // Check faculty assignment
                try (PreparedStatement ps = con.prepareStatement(assignmentSql)) {
                    ps.setLong(1, facultyId);
                    ps.setInt(2, semester);
                    ps.setString(3, subject.trim());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                "You are not assigned to this subject");
                        }
                    }
                }

                // Load enrolled students
                Map<String, Long> enrolled = new HashMap<>();

                try (PreparedStatement ps = con.prepareStatement(studentSql)) {
                    ps.setInt(1, semester);

                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            enrolled.put(
                                rs.getString("roll_number").trim(),
                                rs.getLong("id")
                            );
                        }
                    }
                }

                if (enrolled.isEmpty()) {
                    throw new IllegalArgumentException(
                        "No students found in this semester");
                }

                // Read and validate Excel
                List<AttendanceEntry> entries = new ArrayList<>();
                Set<String> seen = new HashSet<>();

                try (Workbook workbook =
                         new XSSFWorkbook(file.getInputStream())) {

                    Sheet sheet = workbook.getSheetAt(0);

                    if (sheet.getLastRowNum() < 1) {
                        throw new IllegalArgumentException(
                            "Excel sheet has no student records");
                    }

                    for (int i = 1; i <= sheet.getLastRowNum(); i++) {

                        Row row = sheet.getRow(i);

                        if (row == null) {
                            throw new IllegalArgumentException(
                                "Empty row found at " + (i + 1));
                        }

                        DataFormatter formatter = new DataFormatter();

                        Cell rollCell = row.getCell(0);
                        Cell statusCell = row.getCell(2);

                        String roll = formatter.formatCellValue(rollCell).trim();
                        String status = formatter.formatCellValue(statusCell)
                                                   .trim().toUpperCase();

                        if (roll.isEmpty() || status.isEmpty()) {
                            throw new IllegalArgumentException(
                                "Missing roll number or status at row " + (i + 1));
                        }

                        if (!status.equals("P") && !status.equals("A")) {
                            throw new IllegalArgumentException(
                                "Status must be P or A at row " + (i + 1));
                        }

                        if (!seen.add(roll)) {
                            throw new IllegalArgumentException(
                                "Duplicate roll number: " + roll);
                        }

                        Long studentId = enrolled.get(roll);

                        if (studentId == null) {
                            throw new IllegalArgumentException(
                                "Invalid roll number: " + roll);
                        }

                        entries.add(new AttendanceEntry(studentId, status));
                    }
                }

                if (entries.size() != enrolled.size()) {
                    throw new IllegalArgumentException(
                        "Excel must contain every enrolled student exactly once");
                }

                // Create attendance session
                long sessionId;

                try (PreparedStatement ps = con.prepareStatement(
                        sessionSql, Statement.RETURN_GENERATED_KEYS)) {

                    ps.setLong(1, facultyId);
                    ps.setInt(2, semester);
                    ps.setString(3, subject.trim());
                   ps.setDate(4, java.sql.Date.valueOf(classDate));

                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException(
                                "Could not create attendance session");
                        }

                        sessionId = keys.getLong(1);
                    }
                }

                // Save all attendance records
                try (PreparedStatement ps = con.prepareStatement(recordSql)) {

                    for (AttendanceEntry entry : entries) {
                        ps.setLong(1, sessionId);
                        ps.setLong(2, entry.studentId);
                        ps.setString(3, entry.status);
                        ps.addBatch();
                    }

                    ps.executeBatch();
                }

                con.commit();

                resp.sendRedirect(
                    "faculty-dashboard?success=Attendance+saved");

            } catch (Exception e) {

                con.rollback();

                if (e instanceof IllegalArgumentException) {
                    resp.sendRedirect(
                        "faculty-dashboard?error=" +
                        java.net.URLEncoder.encode(
                            e.getMessage(),
                            java.nio.charset.StandardCharsets.UTF_8
                        )
                    );
                    return;
                }

                throw e;

            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            throw new ServletException(
                "Attendance upload failed", e);
        }
    }
}
