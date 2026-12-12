
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.sql.*;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.ss.util.CellRangeAddressList;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

@WebServlet("/download-attendance-template")
public class DownloadAttendanceTemplateServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId = ((Number) session.getAttribute("facultyId")).longValue();

        String semesterText = req.getParameter("semester");
        String subject = req.getParameter("subject");

        int semester;

        try {
            semester = Integer.parseInt(semesterText);
        } catch (Exception e) {
            resp.sendError(400, "Invalid semester");
            return;
        }

        if (semester < 1 || semester > 8 ||
                subject == null || subject.trim().isEmpty()) {
            resp.sendError(400, "Invalid subject or semester");
            return;
        }

        String checkSql =
            "SELECT id FROM faculty_subjects " +
            "WHERE faculty_id = ? AND semester = ? AND subject_name = ?";

        String studentSql =
            "SELECT s.roll_number, s.full_name " +
            "FROM students s " +
            "JOIN student_semesters ss ON ss.student_id = s.id " +
            "WHERE ss.semester = ? " +
            "ORDER BY s.roll_number";

        try (Connection con = DB.getConnection()) {

            // Verify faculty subject assignment
            try (PreparedStatement check = con.prepareStatement(checkSql)) {

                check.setLong(1, facultyId);
                check.setInt(2, semester);
                check.setString(3, subject.trim());

                try (ResultSet rs = check.executeQuery()) {
                    if (!rs.next()) {
                        resp.sendError(403,
                            "You are not assigned to this subject");
                        return;
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(studentSql)) {

                ps.setInt(1, semester);

                try (ResultSet rs = ps.executeQuery();
                     Workbook workbook = new XSSFWorkbook()) {

                    Sheet sheet = workbook.createSheet("Attendance");

                    Row heading = sheet.createRow(0);

                    heading.createCell(0).setCellValue("Roll Number");
                    heading.createCell(1).setCellValue("Student Name");
                    heading.createCell(2).setCellValue("Status (P/A)");

                    int rowNum = 1;

                    while (rs.next()) {

                        Row row = sheet.createRow(rowNum++);

                        row.createCell(0).setCellValue(
                            rs.getString("roll_number"));

                        row.createCell(1).setCellValue(
                            rs.getString("full_name"));

                        row.createCell(2).setCellValue("");
                    }

                    // P/A dropdown
                    if (rowNum > 1) {

                        DataValidationHelper helper =
                            sheet.getDataValidationHelper();

                        DataValidationConstraint constraint =
                            helper.createExplicitListConstraint(
                                new String[]{"P", "A"});

                        CellRangeAddressList range =
                            new CellRangeAddressList(
                                1, rowNum - 1, 2, 2);

                        DataValidation validation =
                            helper.createValidation(constraint, range);

                        sheet.addValidationData(validation);
                    }

                    sheet.autoSizeColumn(0);
                    sheet.autoSizeColumn(1);
                    sheet.autoSizeColumn(2);

                    resp.setContentType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

                    resp.setHeader(
                        "Content-Disposition",
                        "attachment; filename=\"Attendance_Template.xlsx\"");

                    workbook.write(resp.getOutputStream());
                }
            }

        } catch (SQLException e) {
            throw new ServletException(
                "Unable to generate attendance template", e);
        }
    }
}
