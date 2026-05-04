package com.studentpro.servlet;

import com.studentpro.db.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.Enumeration;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/grades")
public class GradeServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int studentId = Integer.parseInt(request.getParameter("studentId"));
        
        try (Connection conn = DBConnection.getConnection()) {
            Enumeration<String> params = request.getParameterNames();
            while (params.hasMoreElements()) {
                String paramName = params.nextElement();
                
                if (paramName.startsWith("c1_")) {
                    int moduleId = Integer.parseInt(paramName.substring(3));
                    double c1 = Double.parseDouble(request.getParameter("c1_" + moduleId));
                    double c2 = Double.parseDouble(request.getParameter("c2_" + moduleId));
                    
                    // On vérifie si la ligne existe
                    String checkSql = "SELECT id FROM grades WHERE student_id = ? AND module_id = ?";
                    PreparedStatement checkStmt = conn.prepareStatement(checkSql);
                    checkStmt.setInt(1, studentId);
                    checkStmt.setInt(2, moduleId);
                    ResultSet rs = checkStmt.executeQuery();
                    
                    if (rs.next()) {
                        // UPDATE
                        String updateSql = "UPDATE grades SET control1 = ?, control2 = ? WHERE student_id = ? AND module_id = ?";
                        PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                        updateStmt.setDouble(1, c1);
                        updateStmt.setDouble(2, c2);
                        updateStmt.setInt(3, studentId);
                        updateStmt.setInt(4, moduleId);
                        updateStmt.executeUpdate();
                    } else {
                        // INSERT
                        String insertSql = "INSERT INTO grades (student_id, module_id, control1, control2) VALUES (?, ?, ?, ?)";
                        PreparedStatement insertStmt = conn.prepareStatement(insertSql);
                        insertStmt.setInt(1, studentId);
                        insertStmt.setInt(2, moduleId);
                        insertStmt.setDouble(3, c1);
                        insertStmt.setDouble(4, c2);
                        insertStmt.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        response.sendRedirect("manage-grades.jsp?id=" + studentId);
    }
}
