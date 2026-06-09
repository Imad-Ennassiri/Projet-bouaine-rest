package com.studentpro.servlet;

import com.studentpro.dao.ClassDAO;
import com.studentpro.model.SchoolClass;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/class")
public class ClassServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        ClassDAO dao = new ClassDAO();

        // AJAX: return JSON list of classes for a given major+year
        if ("listJson".equals(action)) {
            response.setContentType("application/json; charset=UTF-8");
            response.setCharacterEncoding("UTF-8");
            String majorIdStr = request.getParameter("majorId");
            String yearLevel  = request.getParameter("yearLevel");
            int majorId = 0;
            try { majorId = Integer.parseInt(majorIdStr); } catch (Exception e) {}
            response.getWriter().write(dao.getClassesAsJson(majorId, yearLevel));
            return;
        }

        response.sendRedirect("manage-classes.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action     = request.getParameter("action");
        String majorIdStr = request.getParameter("majorId");
        String yearLevel  = request.getParameter("yearLevel");
        ClassDAO dao = new ClassDAO();

        switch (action != null ? action : "") {

            case "add": {
                String className = request.getParameter("className");
                if (majorIdStr != null && !majorIdStr.isEmpty()
                        && className != null && !className.trim().isEmpty()
                        && yearLevel != null) {
                    SchoolClass c = new SchoolClass();
                    c.setName(className.trim());
                    c.setMajorId(Integer.parseInt(majorIdStr));
                    c.setYearLevel(yearLevel);
                    dao.addClass(c);
                }
                break;
            }

            case "update": {
                String idStr    = request.getParameter("id");
                String newName  = request.getParameter("className");
                if (idStr != null && newName != null && !newName.trim().isEmpty()) {
                    dao.updateClass(Integer.parseInt(idStr), newName.trim());
                }
                break;
            }

            case "delete": {
                String idStr = request.getParameter("id");
                if (idStr != null && !idStr.isEmpty()) {
                    dao.deleteClass(Integer.parseInt(idStr));
                }
                break;
            }

            case "assignStudent": {
                String studentIdStr = request.getParameter("studentId");
                String classIdStr   = request.getParameter("classId");
                if (studentIdStr != null && classIdStr != null) {
                    dao.assignClass(Integer.parseInt(studentIdStr), Integer.parseInt(classIdStr));
                }
                break;
            }

            case "removeStudent": {
                String studentIdStr = request.getParameter("studentId");
                if (studentIdStr != null) {
                    dao.assignClass(Integer.parseInt(studentIdStr), 0); // 0 → NULL
                }
                break;
            }
        }

        // Redirect back preserving the view context
        String redirectUrl = "manage-classes.jsp";
        if (majorIdStr != null && !majorIdStr.isEmpty() && yearLevel != null && !yearLevel.isEmpty()) {
            redirectUrl += "?majorId=" + majorIdStr + "&yearLevel=" + java.net.URLEncoder.encode(yearLevel, "UTF-8");
        }
        response.sendRedirect(redirectUrl);
    }
}
