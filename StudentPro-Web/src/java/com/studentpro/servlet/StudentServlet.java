package com.studentpro.servlet;

import com.studentpro.model.Student;
import com.studentpro.dao.StudentDAO;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/student")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 5 * 5)
public class StudentServlet extends HttpServlet {
    
    private final StudentDAO dao = new StudentDAO();
    private static final String UPLOAD_DIR = "uploads";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null) action = "list";

        if ("checkDuplicate".equals(action)) {
            String checkCin = request.getParameter("cin");
            String checkEmail = request.getParameter("email");
            String excludeIdStr = request.getParameter("excludeId");
            int excludeId = (excludeIdStr != null && !excludeIdStr.isEmpty()) ? Integer.parseInt(excludeIdStr) : -1;
            
            String result = dao.isDuplicate(checkCin, checkEmail, excludeId);
            response.setContentType("text/plain");
            response.getWriter().write(result);
            return;
        }

        switch (action) {
            case "delete":
                int id = Integer.parseInt(request.getParameter("id"));
                dao.deleteStudent(id);
                response.sendRedirect("dashboard.jsp");
                break;
            case "edit":
                int editId = Integer.parseInt(request.getParameter("id"));
                Student s = dao.getStudentById(editId);
                request.setAttribute("student", s);
                request.getRequestDispatcher("add-student.jsp").forward(request, response);
                break;
            case "addPayment":
                int pId = Integer.parseInt(request.getParameter("id"));
                double amount = Double.parseDouble(request.getParameter("amount"));
                dao.addPayment(pId, amount);
                response.sendRedirect("dashboard.jsp");
                break;
            default:
                response.sendRedirect("dashboard.jsp");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String idStr = request.getParameter("id");
        String cin = request.getParameter("cin");
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String email = request.getParameter("email");
        String ageStr = request.getParameter("age");
        String address = request.getParameter("address");
        String birthPlace = request.getParameter("birthPlace");
        String yearLevel = request.getParameter("yearLevel");
        String majorIdStr = request.getParameter("majorId");
        String feesStr = request.getParameter("feesPaid");
        String totalFeesStr = request.getParameter("totalFees");
        String existingPhoto = request.getParameter("existingPhoto");
        String classIdStr = request.getParameter("classId");

        int age = (ageStr != null && !ageStr.isEmpty()) ? Integer.parseInt(ageStr) : 0;
        int majorId = (majorIdStr != null && !majorIdStr.isEmpty()) ? Integer.parseInt(majorIdStr) : 0;
        int classId = (classIdStr != null && !classIdStr.isEmpty()) ? Integer.parseInt(classIdStr) : 0;
        double feesPaid = (feesStr != null && !feesStr.isEmpty()) ? Double.parseDouble(feesStr) : 0.0;
        double totalFees = (totalFeesStr != null && !totalFeesStr.isEmpty()) ? Double.parseDouble(totalFeesStr) : 30000.0;

        // Handle Photo Upload
        String fileName = existingPhoto != null ? existingPhoto : "default-student.png";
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

        if ("updatePassword".equals(action)) {
            String newPassword = request.getParameter("newPassword");
            if (idStr != null && newPassword != null && !newPassword.trim().isEmpty()) {
                Student currentStudent = dao.getStudentById(Integer.parseInt(idStr));
                if (currentStudent != null) {
                    currentStudent.setPassword(newPassword.trim());
                    dao.updateStudent(currentStudent);
                    // Update session
                    request.getSession().setAttribute("student", currentStudent);
                }
            }
            response.sendRedirect("student-profile.jsp?pwdUpdated=true");
            return;
        }
        
        if ("updateProfile".equals(action)) {
            if (idStr != null) {
                String profileEmail = request.getParameter("email");
                String profileTelephone = request.getParameter("telephone");
                String profileAddress = request.getParameter("address");
                dao.updateStudentProfile(Integer.parseInt(idStr), profileEmail, profileTelephone, profileAddress);
                
                // Update session object
                Student currentStudent = dao.getStudentById(Integer.parseInt(idStr));
                request.getSession().setAttribute("student", currentStudent);
            }
            response.sendRedirect("student-profile.jsp?profileUpdated=true");
            return;
        }

        String password = cin; // Le mot de passe par défaut est le CIN
        String telephone = request.getParameter("telephone"); // For admin dashboard

        Student s = new Student(0, cin, firstName, lastName, email, password, age, address, telephone, birthPlace, yearLevel, majorId, fileName, feesPaid, totalFees);
        s.setClassId(classId);
        
        if (idStr != null && !idStr.isEmpty()) {
            s.setId(Integer.parseInt(idStr));
            dao.updateStudent(s);
        } else {
            dao.addStudent(s);
        }
        
        response.sendRedirect("dashboard.jsp");
    }
}
