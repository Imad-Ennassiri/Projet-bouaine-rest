package com.studentpro.servlet;

import com.studentpro.model.Teacher;
import com.studentpro.dao.TeacherDAO;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/teacher")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 5 * 5)
public class TeacherServlet extends HttpServlet {

    private final TeacherDAO dao = new TeacherDAO();
    private static final String UPLOAD_DIR = "uploads";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            response.sendRedirect("manage-teachers.jsp");
            return;
        }

        if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            dao.deleteTeacher(id);
            response.sendRedirect("manage-teachers.jsp");
        } else {
            response.sendRedirect("manage-teachers.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        
        if ("add".equals(action) || "update".equals(action)) {
            String idStr = request.getParameter("id");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String specialty = request.getParameter("specialty");
            String existingPhoto = request.getParameter("existingPhoto");
            String cin = request.getParameter("cin") != null ? request.getParameter("cin") : "";
            String telephone = request.getParameter("telephone") != null ? request.getParameter("telephone") : "";
            String address = request.getParameter("address") != null ? request.getParameter("address") : "";
            String birthDate = request.getParameter("birthDate") != null ? request.getParameter("birthDate") : "";
            String birthPlace = request.getParameter("birthPlace") != null ? request.getParameter("birthPlace") : "";
            
            // Password logic
            String password = request.getParameter("password");
            if (password == null || password.trim().isEmpty()) {
                password = email.split("@")[0] + "123"; // Default password
            }

            // Handle Photo Upload
            String fileName = (existingPhoto != null && !existingPhoto.isEmpty()) ? existingPhoto : "default-teacher.png";
            Part filePart = request.getPart("photo");
            if (filePart != null && filePart.getSize() > 0) {
                String originalFileName = filePart.getSubmittedFileName();
                String extension = originalFileName.substring(originalFileName.lastIndexOf("."));
                fileName = UUID.randomUUID().toString() + extension;
                
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdir();
                
                File file = new File(uploadDir, fileName);
                try (java.io.InputStream input = filePart.getInputStream()) {
                    java.nio.file.Files.copy(input, file.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
                }
            }

            Teacher t = new Teacher(0, email, password, fullName, fileName, specialty, cin, telephone, address, birthDate, birthPlace);

            if ("update".equals(action) && idStr != null) {
                int id = Integer.parseInt(idStr);
                t.setId(id);
                dao.updateTeacher(id, t);
            } else {
                dao.addTeacher(t);
            }
            response.sendRedirect("manage-teachers.jsp");
            return;
        } else if ("updateProfile".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            Teacher t = dao.getTeacherById(id);
            if (t != null) {
                t.setEmail(request.getParameter("email"));
                t.setTelephone(request.getParameter("telephone"));
                t.setAddress(request.getParameter("address"));
                t.setBirthDate(request.getParameter("birthDate"));
                t.setBirthPlace(request.getParameter("birthPlace"));
                dao.updateTeacher(id, t);
                request.getSession().setAttribute("teacher", t); // Update session
            }
            response.sendRedirect("teacher-profile.jsp?profileUpdated=true");
            return;
        } else if ("updatePassword".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            Teacher t = dao.getTeacherById(id);
            if (t != null) {
                t.setPassword(request.getParameter("newPassword"));
                // Since updateTeacher requires all fields, let's make sure it updates everything correctly
                dao.updateTeacher(id, t);
                request.getSession().setAttribute("teacher", t);
            }
            response.sendRedirect("teacher-profile.jsp?pwdUpdated=true");
            return;
        }
        
        response.sendRedirect("manage-teachers.jsp");
    }
}
