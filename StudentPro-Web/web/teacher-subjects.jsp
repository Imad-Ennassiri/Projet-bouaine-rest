<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Teacher, com.studentpro.db.DBConnection, java.sql.*, java.util.*"%>
<%
    Teacher currentTeacher = (Teacher) session.getAttribute("teacher");
    if(currentTeacher == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mes Matières | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <jsp:include page="teacher-sidebar.jsp" />
    
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Mes <span>Matières.</span></div>
                <div class="page-subtitle">Consultez les modules qui vous ont été assignés</div>
            </div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Prof. <%= currentTeacher.getFullName() %></div>
                    <div style="color: var(--txt-muted); font-size: 0.8rem;"><%= currentTeacher.getSpecialty() %></div>
                </div>
            </div>
        </header>

        <div class="section-title">Matières Assignées</div>
        
        <div class="student-list" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 20px;">
            <%
                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;
                int moduleCount = 0;
                try {
                    conn = DBConnection.getConnection();
                    String sql = "SELECT m.name as module_name, m.year_level, maj.name as major_name " +
                                 "FROM modules m JOIN majors maj ON m.major_id = maj.id " +
                                 "WHERE m.teacher_id = ? ORDER BY maj.name, m.year_level";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setInt(1, currentTeacher.getId());
                    rs = pstmt.executeQuery();
                    
                    while(rs.next()) {
                        moduleCount++;
                        String moduleName = rs.getString("module_name");
                        String yearLevel = rs.getString("year_level");
                        String majorName = rs.getString("major_name");
            %>
            <div class="card" style="padding: 2rem; border-radius: 25px; display: flex; flex-direction: column; gap: 15px; border-top: 5px solid var(--sun-warm);">
                <div style="display: flex; align-items: center; gap: 15px;">
                    <div style="width: 50px; height: 50px; background: #fff8e1; border-radius: 15px; display: flex; align-items: center; justify-content: center; color: var(--sun-warm); font-size: 1.5rem;">
                        <i class="fas fa-book-open"></i>
                    </div>
                    <div>
                        <div style="font-weight: 800; font-size: 1.2rem; color: var(--text-main);"><%= moduleName %></div>
                        <div style="color: #999; font-size: 0.85rem;"><i class="fas fa-layer-group"></i> <%= yearLevel %></div>
                    </div>
                </div>
                
                <div style="background: #fdfbf7; padding: 12px; border-radius: 12px; border: 1px solid #eee; margin-top: 5px;">
                    <span style="font-size: 0.75rem; color: #999; text-transform: uppercase; font-weight: 700; letter-spacing: 1px;">Filière</span>
                    <div style="font-weight: 700; color: #333; margin-top: 3px;"><i class="fas fa-university" style="color: #f39c12; margin-right: 5px;"></i> <%= majorName %></div>
                </div>
            </div>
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
            
            <% if (moduleCount == 0) { %>
                <div style="grid-column: 1 / -1; text-align: center; padding: 4rem; color: #999; background: white; border-radius: 25px; border: 1px dashed #ddd;">
                    <i class="fas fa-folder-open" style="font-size: 4rem; margin-bottom: 20px; color: #eee;"></i>
                    <p style="font-size: 1.2rem; color: #666;">Aucune matière ne vous a été assignée pour le moment.</p>
                    <p style="font-size: 0.9rem;">Veuillez contacter l'administration pour l'attribution de vos modules.</p>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>
