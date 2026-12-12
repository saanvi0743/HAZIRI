package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/save-subject")
public class SaveSubjectServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession s = req.getSession(false);

        if (s == null || s.getAttribute("semesterId") == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        String name = req.getParameter("subject").trim();

        try {
            int total = Integer.parseInt(req.getParameter("total"));
            int att = Integer.parseInt(req.getParameter("attended"));
            int miss = Integer.parseInt(req.getParameter("missed"));
            int duty = Integer.parseInt(req.getParameter("duty"));
            int medical = Integer.parseInt(req.getParameter("medical"));

            if (name.isEmpty() || total < 0 || att < 0 || miss < 0
                    || duty < 0 || medical < 0 || att + miss != total
                    || duty + medical > miss) {
                resp.sendRedirect("dashboard?error=Check+the+numbers");
                return;
            }

            try (Connection con = DB.getConnection();
                 PreparedStatement p = con.prepareStatement(
                    "INSERT INTO subject_attendance(student_semester_id,subject_name,total_classes,attended_classes,missed_classes,duty_leaves,medical_leaves) VALUES(?,?,?,?,?,?,?) ON DUPLICATE KEY UPDATE total_classes=VALUES(total_classes),attended_classes=VALUES(attended_classes),missed_classes=VALUES(missed_classes),duty_leaves=VALUES(duty_leaves),medical_leaves=VALUES(medical_leaves)")) {

                p.setLong(1, (Long) s.getAttribute("semesterId"));
                p.setString(2, name);
                p.setInt(3, total);
                p.setInt(4, att);
                p.setInt(5, miss);
                p.setInt(6, duty);
                p.setInt(7, medical);
                p.executeUpdate();
            }

            resp.sendRedirect("dashboard?saved=1");

        } catch (NumberFormatException e) {
            resp.sendRedirect("dashboard?error=Enter+whole+numbers");
        } catch (SQLException e) {
            throw new IOException(e);
        }
    }
}