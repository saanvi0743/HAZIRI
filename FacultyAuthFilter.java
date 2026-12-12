
package com.haziri;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebFilter("/faculty-dashboard.jsp")
public class FacultyAuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        if (session == null ||
            session.getAttribute("facultyId") == null) {

            resp.sendRedirect("faculty-login.jsp");
            return;
        }

        chain.doFilter(request, response);
    }
}
