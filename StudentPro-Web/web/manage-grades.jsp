<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.model.Major, com.studentpro.service.StudentService"%>
<%@page import="java.util.List, java.sql.*, com.studentpro.db.DBConnection"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int studentId = Integer.parseInt(request.getParameter("id"));
    StudentService service = new StudentService();
    Student s = service.getStudentById(studentId);
    
    // Récupérer les modules et les notes existantes
    // (On fait une requête directe ici pour simplifier l'exemple)
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion des Notes | <%= s.getFirstName() %></title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <%@include file="sidebar.jsp" %>
    <div class="main-wrapper">
        <div style="margin-bottom: 3rem;">
            <a href="dashboard.jsp" style="color: var(--text-muted); text-decoration: none;"><i class="fas fa-arrow-left"></i> Retour au Dashboard</a>
        </div>

        <div class="student-card" style="margin-bottom: 4rem; transform: none; border-color: #eee;">
            <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo" onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=fcf3f3&color=8b0000'">
            <div>
                <div class="name" style="font-size: 2rem;"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                <div class="major-tag"><%= s.getMajorName() %></div>
            </div>
        </div>

        <div class="section-title">Relevé de Notes (Contrôles Continu)</div>

        <form action="grades" method="POST">
            <input type="hidden" name="studentId" value="<%= s.getId() %>">
            
            <div style="background: white; border-radius: 35px; padding: 2rem; box-shadow: var(--shadow-premium);">
                <table style="width: 100%; border-collapse: collapse;">
                    <thead>
                        <tr style="text-align: left; color: var(--text-muted); font-size: 0.8rem; text-transform: uppercase;">
                            <th style="padding: 15px;">Module</th>
                            <th style="padding: 15px;">Contrôle 1</th>
                            <th style="padding: 15px;">Contrôle 2</th>
                            <th style="padding: 15px;">Moyenne</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection conn = null;
                            PreparedStatement pstmt = null;
                            ResultSet rs = null;
                            try {
                                conn = DBConnection.getConnection();
                                String sql = "SELECT m.id as mod_id, m.name as mod_name, g.control1, g.control2 " +
                                           "FROM modules m LEFT JOIN grades g ON m.id = g.module_id AND g.student_id = ? " +
                                           "WHERE m.major_id = ?";
                                pstmt = conn.prepareStatement(sql);
                                pstmt.setInt(1, s.getId());
                                pstmt.setInt(2, s.getMajorId());
                                rs = pstmt.executeQuery();
                                while(rs.next()) {
                                    double c1 = rs.getDouble("control1");
                                    double c2 = rs.getDouble("control2");
                                    double moy = (c1 + c2) / 2;
                        %>
                        <tr style="border-top: 1px solid #f5f5f5;">
                            <td style="padding: 20px; font-weight: 600;"><%= rs.getString("mod_name") %></td>
                            <td style="padding: 20px;">
                                <input type="number" step="0.25" name="c1_<%= rs.getInt("mod_id") %>" value="<%= c1 %>" min="0" max="20"
                                       style="width: 80px; padding: 8px; border-radius: 10px; border: 1px solid #eee; outline: none;">
                            </td>
                            <td style="padding: 20px;">
                                <input type="number" step="0.25" name="c2_<%= rs.getInt("mod_id") %>" value="<%= c2 %>" min="0" max="20"
                                       style="width: 80px; padding: 8px; border-radius: 10px; border: 1px solid #eee; outline: none;">
                            </td>
                            <td style="padding: 20px; font-weight: 800; color: <%= moy >= 10 ? "#27ae60" : "#e74c3c" %>;">
                                <%= String.format("%.2f", moy) %>
                            </td>
                        </tr>
                        <%
                                }
                            } catch(Exception e) { 
                                e.printStackTrace(); 
                            } finally {
                                if(rs != null) try { rs.close(); } catch(SQLException e) {}
                                if(pstmt != null) try { pstmt.close(); } catch(SQLException e) {}
                                if(conn != null) try { conn.close(); } catch(SQLException e) {}
                            }
                        %>
                    </tbody>
                </table>
                
                <div style="margin-top: 3rem; text-align: right;">
                    <button type="submit" class="btn-wow" style="width: auto; padding: 15px 40px;">Enregistrer les notes</button>
                </div>
            </div>
        </form>
    </div>
</body>
</html>
