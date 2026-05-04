package com.studentpro.servlet;

import com.studentpro.service.StudentService;
import java.io.IOException;
import java.util.Enumeration;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/grades")
public class GradeServlet extends HttpServlet {

    private final StudentService service = new StudentService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int studentId = Integer.parseInt(request.getParameter("studentId"));
        
        Enumeration<String> params = request.getParameterNames();
        while (params.hasMoreElements()) {
            String paramName = params.nextElement();
            
            if (paramName.startsWith("c1_")) {
                int moduleId = Integer.parseInt(paramName.substring(3));
                double c1 = Double.parseDouble(request.getParameter("c1_" + moduleId));
                double c2 = Double.parseDouble(request.getParameter("c2_" + moduleId));
                
                // Appel au Web Service pour enregistrer la note
                service.saveGrade(studentId, moduleId, c1, c2);
            }
        }
        
        response.sendRedirect("manage-grades.jsp?id=" + studentId);
    }
}
