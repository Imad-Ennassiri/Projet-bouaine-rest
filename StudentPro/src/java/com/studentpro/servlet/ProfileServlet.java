package com.studentpro.servlet;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Admin;
import java.io.File;
import java.io.IOException;
import java.sql.*;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/profile")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 5 * 5)
public class ProfileServlet extends HttpServlet {
    
    private static final String UPLOAD_DIR = "uploads";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Admin admin = (Admin) session.getAttribute("admin");
        if (admin == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        // Handle Photo Upload
        String fileName = admin.getPhotoPath();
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

        try (Connection conn = DBConnection.getConnection()) {
            String query = "UPDATE admins SET full_name=?, email=?, password=?, photo_path=? WHERE id=?";
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setString(1, fullName);
            stmt.setString(2, email);
            stmt.setString(3, (password != null && !password.isEmpty()) ? password : admin.getPassword());
            stmt.setString(4, fileName);
            stmt.setInt(5, admin.getId());
            
            if (stmt.executeUpdate() > 0) {
                // Update session object
                admin.setFullName(fullName);
                admin.setEmail(email);
                admin.setPhotoPath(fileName);
                if (password != null && !password.isEmpty()) admin.setPassword(password);
                session.setAttribute("admin", admin);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        response.sendRedirect("profile.jsp");
    }
}
