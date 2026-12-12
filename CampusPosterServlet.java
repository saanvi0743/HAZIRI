
package com.haziri;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;

import java.io.IOException;
import java.nio.file.*;

@WebServlet("/campus-poster")
public class CampusPosterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
                HttpSession session = req.getSession(false);

if (session == null ||
    (session.getAttribute("studentId") == null &&
     session.getAttribute("facultyId") == null)) {

    resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
    return;
}

        String filename = req.getParameter("file");

        if (filename == null ||
            !filename.matches("[a-fA-F0-9-]+\\.(jpg|png|webp)")) {

            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Path uploadDir = Paths.get(
            System.getProperty("user.home"), "haziri-uploads"
        );

        Path posterPath = uploadDir.resolve(filename).normalize();

        if (!posterPath.startsWith(uploadDir.normalize())
                || !Files.isRegularFile(posterPath)) {

            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String extension = filename.substring(
            filename.lastIndexOf('.') + 1
        ).toLowerCase();

        String contentType;

        switch (extension) {
            case "jpg":
                contentType = "image/jpeg";
                break;
            case "png":
                contentType = "image/png";
                break;
            case "webp":
                contentType = "image/webp";
                break;
            default:
                resp.sendError(HttpServletResponse.SC_UNSUPPORTED_MEDIA_TYPE);
                return;
        }

        resp.setContentType(contentType);
        resp.setContentLengthLong(Files.size(posterPath));
        resp.setHeader("X-Content-Type-Options", "nosniff");

        Files.copy(posterPath, resp.getOutputStream());
    }
}
