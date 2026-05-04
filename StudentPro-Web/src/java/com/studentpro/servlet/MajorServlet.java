package com.studentpro.servlet;

import com.studentpro.service.StudentService;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/major")
public class MajorServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        StudentService service = new StudentService();
        
        if ("addModule".equals(action)) {
            String moduleName = request.getParameter("moduleName");
            String yearLevel = request.getParameter("yearLevel");
            int majorId = Integer.parseInt(request.getParameter("majorId"));
            if (moduleName != null && !moduleName.trim().isEmpty() && yearLevel != null) {
                service.addModule(moduleName.trim(), majorId, yearLevel);
            }
        } else if ("deleteMajor".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            service.deleteMajor(id);
        } else if ("deleteModule".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            service.deleteModule(id);
        } else if ("updateMajor".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String name = request.getParameter("majorName");
            service.updateMajor(id, name);
        } else if ("updateModule".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String name = request.getParameter("moduleName");
            service.updateModule(id, name);
        } else {
            // Action par défaut : ajouter une filière
            String name = request.getParameter("majorName");
            if (name != null && !name.trim().isEmpty()) {
                service.addMajor(name.trim());
            }
        }
        
        response.sendRedirect("manage-majors.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}
