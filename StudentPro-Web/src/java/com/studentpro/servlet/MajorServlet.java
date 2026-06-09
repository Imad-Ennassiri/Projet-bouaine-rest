package com.studentpro.servlet;

import com.studentpro.dao.MajorDAO;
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
        MajorDAO dao = new MajorDAO();

        try {
            if ("addModule".equals(action)) {
                String moduleName  = request.getParameter("moduleName");
                String yearLevel   = request.getParameter("yearLevel");
                String teacherStr  = request.getParameter("teacherId");
                int majorId   = Integer.parseInt(request.getParameter("majorId"));
                int teacherId = (teacherStr != null && !teacherStr.isEmpty()) ? Integer.parseInt(teacherStr) : 0;
                if (moduleName != null && !moduleName.trim().isEmpty() && yearLevel != null) {
                    dao.addModule(moduleName.trim(), majorId, yearLevel, teacherId);
                }

            } else if ("updateModule".equals(action)) {
                int id        = Integer.parseInt(request.getParameter("id"));
                String name   = request.getParameter("moduleName");
                String tStr   = request.getParameter("teacherId");
                int teacherId = (tStr != null && !tStr.isEmpty()) ? Integer.parseInt(tStr) : 0;
                if (name != null && !name.trim().isEmpty()) {
                    dao.updateModule(id, name.trim(), teacherId);
                }

            } else if ("deleteModule".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.deleteModule(id);

            } else if ("updateMajor".equals(action)) {
                int id    = Integer.parseInt(request.getParameter("id"));
                String nm = request.getParameter("majorName");
                if (nm != null && !nm.trim().isEmpty()) dao.updateMajor(id, nm.trim());

            } else if ("deleteMajor".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.deleteMajor(id);

            } else {
                // default: add new major
                String nm = request.getParameter("majorName");
                if (nm != null && !nm.trim().isEmpty()) dao.addMajor(nm.trim());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("manage-majors.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}
