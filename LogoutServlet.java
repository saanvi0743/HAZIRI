package com.haziri;
import jakarta.servlet.annotation.WebServlet;import jakarta.servlet.http.*;import java.io.IOException;import java.sql.*;
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet{
 protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws IOException{
  Cookie[] cookies=req.getCookies();if(cookies!=null)for(Cookie c:cookies)if("HAZIRI_REMEMBER".equals(c.getName())){
   try(Connection con=DB.getConnection();PreparedStatement p=con.prepareStatement("DELETE FROM remember_tokens WHERE token_hash=?")){p.setString(1,TokenUtil.hash(c.getValue()));p.executeUpdate();}catch(SQLException e){throw new IOException(e);}
  }
  Cookie expired=new Cookie("HAZIRI_REMEMBER","");expired.setPath("/haziri");expired.setMaxAge(0);resp.addCookie(expired);
  HttpSession s=req.getSession(false);if(s!=null)s.invalidate();resp.sendRedirect("login.jsp");
 }
}