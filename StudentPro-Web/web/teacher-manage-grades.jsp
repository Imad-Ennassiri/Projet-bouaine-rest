<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.model.Major, com.studentpro.model.Teacher, com.studentpro.dao.StudentDAO"%>
<%@page import="java.util.List, java.sql.*, com.studentpro.db.DBConnection"%>
<%
    if(session.getAttribute("teacher") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String idParam = request.getParameter("id");
    if(idParam == null || idParam.isEmpty()) {
        response.sendRedirect("teacher-portal.jsp");
        return;
    }
    int studentId = Integer.parseInt(idParam);
    StudentDAO studentDAO = new StudentDAO();
    Student s = studentDAO.getStudentById(studentId);
    if(s == null) {
        response.sendRedirect("teacher-portal.jsp");
        return;
    }

%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Saisie des Notes | <%= s.getFirstName() %></title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <jsp:include page="teacher-sidebar.jsp" />
    <div class="main-wrapper">
        <div style="margin-bottom: 3rem;">
            <a href="teacher-portal.jsp" style="color: var(--text-muted); text-decoration: none;"><i class="fas fa-arrow-left"></i> Retour à la liste</a>
        </div>

        <div class="student-card" style="margin-bottom: 4rem;">
            <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo" onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=e63946&color=fff&bold=true'">
            <div>
                <div class="name" style="font-size: 2rem;"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                <div class="badge badge-info" style="margin-top: 5px;"><%= s.getMajorName() %></div>
            </div>
        </div>

        <div class="section-title">Relevé de Notes (Contrôles Continu)</div>

        <form action="grades" method="POST">
            <input type="hidden" name="studentId" value="<%= s.getId() %>">
            
            <div class="card" style="padding: 2rem;">
                <table class="premium-table">
                    <thead>
                        <tr>
                            <th>Module</th>
                            <th>Contrôle 1</th>
                            <th>Contrôle 2</th>
                            <th>Moyenne</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection conn = null;
                            PreparedStatement pstmt = null;
                            ResultSet rs = null;
                            try {
                                Teacher currentTeacher = (Teacher) session.getAttribute("teacher");
                                conn = DBConnection.getConnection();
                                String sql = "SELECT m.id as mod_id, m.name as mod_name, MAX(g.control1) as control1, MAX(g.control2) as control2 " +
                                           "FROM modules m LEFT JOIN grades g ON m.id = g.module_id AND g.student_id = ? " +
                                           "WHERE m.major_id = ? AND m.teacher_id = ? GROUP BY m.id, m.name";
                                pstmt = conn.prepareStatement(sql);
                                pstmt.setInt(1, s.getId());
                                pstmt.setInt(2, s.getMajorId());
                                pstmt.setInt(3, currentTeacher.getId());
                                rs = pstmt.executeQuery();
                                while(rs.next()) {
                                    double c1 = rs.getDouble("control1");
                                    double c2 = rs.getDouble("control2");
                                    double moy = (c1 + c2) / 2;
                        %>
                        <tr>
                            <td style="font-weight: 600;"><%= rs.getString("mod_name") %></td>
                            <td>
                                <input type="number" step="0.25" name="c1_<%= rs.getInt("mod_id") %>" value="<%= c1 %>" min="0" max="20"
                                       class="form-control" style="width: 100px;">
                            </td>
                            <td>
                                <input type="number" step="0.25" name="c2_<%= rs.getInt("mod_id") %>" value="<%= c2 %>" min="0" max="20"
                                       class="form-control" style="width: 100px;">
                            </td>
                            <td style="font-weight: 800; color: <%= moy >= 10 ? "var(--green)" : "var(--red)" %>;">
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
                    <button type="submit" class="btn btn-primary" style="width: auto; padding: 15px 40px;">Enregistrer les notes</button>
                </div>
            </div>
        </form>
    </div>
</body>
</html>
