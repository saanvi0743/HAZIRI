
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.io.InputStream;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.*;
import java.util.UUID;

import jakarta.servlet.http.Part;

@WebServlet("/add-campus-update")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class AddCampusUpdateServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        HttpSession session = req.getSession(false);

        if (session == null || session.getAttribute("facultyId") == null) {
            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        long facultyId = (Long) session.getAttribute("facultyId");

        String title = req.getParameter("title");
        String category = req.getParameter("category");
        String eventDate = req.getParameter("eventDate");
        String eventTime = req.getParameter("eventTime");
        String venue = req.getParameter("venue");
        String description = req.getParameter("description");

        if (title == null || title.trim().isEmpty()
                || category == null || category.trim().isEmpty()
                || description == null || description.trim().isEmpty()) {

            resp.sendRedirect("faculty-dashboard?error=emptyFields");
            return;
        }

        Part poster = req.getPart("poster");

        if (poster == null || poster.getSize() == 0) {
            resp.sendRedirect("faculty-dashboard?error=posterRequired");
            return;
        }

        String contentType = poster.getContentType();
        String extension;

        if ("image/jpeg".equalsIgnoreCase(contentType)) {
            extension = ".jpg";
        } else if ("image/png".equalsIgnoreCase(contentType)) {
            extension = ".png";
        } else if ("image/webp".equalsIgnoreCase(contentType)) {
            extension = ".webp";
        } else {
            resp.sendRedirect("faculty-dashboard?error=invalidImage");
            return;
        }

        String filename = UUID.randomUUID().toString() + extension;

        Path uploadDir = Paths.get(
            System.getProperty("user.home"),
            "haziri-uploads"
        );

        Files.createDirectories(uploadDir);

        Path posterPath = uploadDir.resolve(filename);

        try (InputStream input = poster.getInputStream()) {
            Files.copy(input, posterPath);
        }

        String sql =
            "INSERT INTO campus_updates " +
            "(title, category, event_date, event_time, venue, " +
            "description, poster_filename, created_by) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DB.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, title.trim());
            ps.setString(2, category.trim());

            if (eventDate == null || eventDate.trim().isEmpty()) {
                ps.setNull(3, Types.DATE);
            } else {
                ps.setDate(3, Date.valueOf(eventDate));
            }

            ps.setString(4, eventTime);
            ps.setString(5, venue);
            ps.setString(6, description.trim());
            ps.setString(7, filename);
            ps.setLong(8, facultyId);

            ps.executeUpdate();

            resp.sendRedirect("faculty-dashboard?update=success");

        } catch (Exception e) {

            Files.deleteIfExists(posterPath);
            throw new ServletException("Unable to save campus update", e);
        }
    }
}
