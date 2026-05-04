package com.studentpro.servlet;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Admin;
import com.studentpro.model.Student;
import com.studentpro.service.StudentService;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String user = request.getParameter("username");
        String pass = request.getParameter("password");
        String role = request.getParameter("role");
        
        if ("student".equals(role)) {
            StudentService service = new StudentService();
            Student student = service.studentLogin(user, pass);
            if (student != null) {
                HttpSession session = request.getSession();
                session.setAttribute("student", student);
                response.sendRedirect("student-portal.jsp");
            } else {
                request.setAttribute("error", "Email ou mot de passe étudiant incorrect");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } else {
            // Logique Admin
            try (Connection conn = DBConnection.getConnection()) {
                String query = "SELECT * FROM admins WHERE username = ? AND password = ?";
                PreparedStatement stmt = conn.prepareStatement(query);
                stmt.setString(1, user);
                stmt.setString(2, pass);
                
                ResultSet rs = stmt.executeQuery();
                
                if (rs.next()) {
                    Admin admin = new Admin(
                        rs.getInt("id"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("full_name"),
                        rs.getString("email"),
                        rs.getString("photo_path")
                    );
                    
                    HttpSession session = request.getSession();
                    session.setAttribute("admin", admin);
                    response.sendRedirect("dashboard.jsp");
                } else {
                    request.setAttribute("error", "Identifiants admin incorrects");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }
            } catch (SQLException e) {
                e.printStackTrace();
                response.sendRedirect("login.jsp?error=db");
            }
        }
    }
}
