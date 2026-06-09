package com.studentpro.servlet;

import com.studentpro.model.Admin;
import com.studentpro.model.Student;
import com.studentpro.dao.StudentDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    private final StudentDAO dao = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String user = request.getParameter("username");
        String pass = request.getParameter("password");
        String role = request.getParameter("role");
        
        if ("student".equals(role)) {
            Student student = dao.studentLogin(user, pass);
            if (student != null) {
                HttpSession session = request.getSession();
                session.setAttribute("student", student);
                response.sendRedirect("student-portal.jsp");
            } else {
                request.setAttribute("error", "Email ou mot de passe étudiant incorrect");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } else if ("teacher".equals(role)) {
            com.studentpro.model.Teacher teacher = dao.teacherLogin(user, pass);
            if (teacher != null) {
                HttpSession session = request.getSession();
                session.setAttribute("teacher", teacher);
                response.sendRedirect("teacher-portal.jsp");
            } else {
                request.setAttribute("error", "Email ou mot de passe enseignant incorrect");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } else {
            // Logique Admin directe
            Admin admin = dao.adminLogin(user, pass);
            
            if (admin != null) {
                HttpSession session = request.getSession();
                session.setAttribute("admin", admin);
                response.sendRedirect("dashboard.jsp");
            } else {
                request.setAttribute("error", "Identifiants admin incorrects");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        }
    }
}
