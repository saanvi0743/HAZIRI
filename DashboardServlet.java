
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("semesterId") == null
                || session.getAttribute("studentId") == null) {
            resp.sendRedirect("login.jsp");
            return;
        }
        // Handle sidebar section navigation
String section = req.getParameter("section");

if (section == null ||
        !Set.of("overview", "attendance", "alerts",
                "history", "customize").contains(section)) {

    section = "overview";
}

req.setAttribute("activeSection", section);

        long studentId =
                ((Number) session.getAttribute("studentId")).longValue();

        long semesterId =
                ((Number) session.getAttribute("semesterId")).longValue();

        List<Map<String, Object>> rows = new ArrayList<>();

        try (Connection con = DB.getConnection()) {

            // Get faculty-marked attendance
           String attendanceSql =
        "SELECT " +
        "CASE " +
        "WHEN LOWER(TRIM(ats.subject_name)) IN ('programming in java', 'java programming') " +
        "THEN 'Programming in Java' " +
        "ELSE ats.subject_name END AS subject_name, " +
        "COUNT(DISTINCT ats.id) AS total_classes, " +
        "SUM(CASE WHEN ar.status='P' THEN 1 ELSE 0 END) AS attended_classes, " +
        "SUM(CASE WHEN ar.status='A' THEN 1 ELSE 0 END) AS missed_classes " +
        "FROM attendance_sessions ats " +
        "JOIN attendance_records ar ON ats.id = ar.session_id " +
        "WHERE ats.semester = ? AND ar.student_id = ? " +
        "GROUP BY CASE " +
        "WHEN LOWER(TRIM(ats.subject_name)) IN ('programming in java', 'java programming') " +
        "THEN 'Programming in Java' " +
        "ELSE ats.subject_name END " +
        "ORDER BY subject_name";

            Map<String, Map<String, Object>> subjects = new LinkedHashMap<>();

            try (PreparedStatement ps = con.prepareStatement(attendanceSql)) {

                ps.setInt(1, ((Number) session.getAttribute("semester")).intValue());
                ps.setLong(2, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> m = new HashMap<>();

                        m.put("subject_name", rs.getString("subject_name"));
                        m.put("total_classes", rs.getInt("total_classes"));
                        m.put("attended_classes", rs.getInt("attended_classes"));
                        m.put("missed_classes", rs.getInt("missed_classes"));

                        m.put("duty_leaves", 0);
                        m.put("medical_leaves", 0);

                        subjects.put(rs.getString("subject_name"), m);
                    }
                }
            }

            // Preserve existing duty and medical leave counts
          String leaveSql =
        "SELECT " +
        "CASE " +
        "WHEN LOWER(TRIM(subject_name)) IN ('programming in java', 'java programming') " +
        "THEN 'Programming in Java' " +
        "ELSE subject_name END AS subject_name, " +
        "SUM(duty_leaves) AS duty_leaves, " +
        "SUM(medical_leaves) AS medical_leaves " +
        "FROM subject_attendance " +
        "WHERE student_semester_id = ? " +
        "GROUP BY CASE " +
        "WHEN LOWER(TRIM(subject_name)) IN ('programming in java', 'java programming') " +
        "THEN 'Programming in Java' " +
        "ELSE subject_name END";

            try (PreparedStatement ps = con.prepareStatement(leaveSql)) {

                ps.setLong(1, semesterId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        String subject = rs.getString("subject_name");

                        Map<String, Object> m = subjects.get(subject);

                        // Keep a subject visible even if faculty has not
                        // marked any attendance for it yet.
                        if (m == null) {

                            m = new HashMap<>();

                            m.put("subject_name", subject);
                            m.put("total_classes", 0);
                            m.put("attended_classes", 0);
                            m.put("missed_classes", 0);

                            subjects.put(subject, m);
                        }

                        m.put("duty_leaves", rs.getInt("duty_leaves"));
                        m.put("medical_leaves", rs.getInt("medical_leaves"));
                    }
                }
            }

// Fetch date-wise attendance history
List<Map<String, Object>> attendanceHistory = new ArrayList<>();

String historySql =
        "SELECT ats.subject_name, ats.class_date, ar.status " +
        "FROM attendance_sessions ats " +
        "JOIN attendance_records ar ON ats.id = ar.session_id " +
        "WHERE ats.semester = ? AND ar.student_id = ? " +
        "ORDER BY ats.class_date DESC, ats.id DESC";

try (PreparedStatement ps = con.prepareStatement(historySql)) {

    ps.setInt(1, ((Number) session.getAttribute("semester")).intValue());
    ps.setLong(2, studentId);

    try (ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {

            Map<String, Object> record = new HashMap<>();

            record.put("subject_name", rs.getString("subject_name"));
            record.put("class_date", rs.getDate("class_date"));
            record.put("status", rs.getString("status"));

            attendanceHistory.add(record);
        }
    }
}

req.setAttribute("attendanceHistory", attendanceHistory);


// Fetch latest campus updates for students
List<Map<String, Object>> campusUpdates = new ArrayList<>();

String updatesSql =
        "SELECT id, title, category, event_date, event_time, " +
        "venue, description, poster_filename, created_at " +
        "FROM campus_updates " +
        "ORDER BY created_at DESC";

try (PreparedStatement ps = con.prepareStatement(updatesSql);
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

        campusUpdates.add(update);
    }
}

req.setAttribute("campusUpdates", campusUpdates);
System.out.println("CAMPUS UPDATES FETCHED: " + campusUpdates.size());


            rows.addAll(subjects.values());

            req.setAttribute("subjects", rows);

            req.getRequestDispatcher("dashboard.jsp").forward(req, resp);

        } catch (SQLException e) {

            throw new ServletException(e);
        }
    }
}
