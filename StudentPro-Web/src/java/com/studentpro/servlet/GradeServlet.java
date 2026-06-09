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

        Enumeration<String> params = request.getParameterNames();
        while (params.hasMoreElements()) {
            String paramName = params.nextElement();

            if (paramName.startsWith("c1_")) {
                int moduleId = Integer.parseInt(paramName.substring(3));
                double c1 = Double.parseDouble(request.getParameter("c1_" + moduleId));
                double c2 = Double.parseDouble(request.getParameter("c2_" + moduleId));

                // UPSERT grade directly via JDBC
                String sql = "INSERT INTO grades (student_id, module_id, control1, control2) " +
                             "VALUES (?, ?, ?, ?) " +
                             "ON DUPLICATE KEY UPDATE control1 = VALUES(control1), control2 = VALUES(control2)";
                try (Connection conn = DBConnection.getConnection();
                     PreparedStatement stmt = conn.prepareStatement(sql)) {
                    stmt.setInt(1, studentId);
                    stmt.setInt(2, moduleId);
                    stmt.setDouble(3, c1);
                    stmt.setDouble(4, c2);
                    stmt.executeUpdate();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }

        HttpSession session = request.getSession();
        if (session.getAttribute("teacher") != null) {
            response.sendRedirect("teacher-manage-grades.jsp?id=" + studentId);
        } else {
            response.sendRedirect("manage-grades.jsp?id=" + studentId);
        }
    }
}
