<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%
    Student currentStudent = (Student) session.getAttribute("student");
    if(currentStudent == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String currentUri = request.getRequestURI();
%>
<aside class="sidebar">
    <div class="user-profile-card" style="background: #fcf3f3; border-radius: 20px; padding: 15px; display: flex; align-items: center; margin-bottom: 3rem;">
        <img src="uploads/<%= currentStudent.getPhotoPath() %>" class="student-photo" style="width: 50px; height: 50px; margin-right: 15px; margin-bottom: 0;" onerror="this.src='https://ui-avatars.com/api/?name=<%= currentStudent.getFirstName() %>+<%= currentStudent.getLastName() %>&background=8b0000&color=fff'">
        <div class="info">
            <span style="font-size: 0.65rem; text-transform: uppercase; letter-spacing: 1px; color: var(--sun-warm); font-weight: 800; display: block;"><%= currentStudent.getYearLevel() %></span>
            <span class="name" style="font-size: 0.9rem;"><%= currentStudent.getFirstName() %> <%= currentStudent.getLastName() %></span>
        </div>
    </div>
    
    <div style="display: flex; flex-direction: column; gap: 10px;">
        <a href="student-portal.jsp" class="role-btn <%= currentUri.contains("student-portal.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-home"></i> Accueil
        </a>
        <a href="student-profile.jsp" class="role-btn <%= currentUri.contains("student-profile.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-user"></i> Mon Profil
        </a>
    </div>

    <div style="margin-top: auto; padding-top: 2rem; border-top: 1px solid #f5f5f5;">
        <a href="logout.jsp" style="text-decoration: none; color: #e74c3c; font-weight: 700; font-size: 0.85rem; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-sign-out-alt"></i> Déconnexion
        </a>
    </div>
</aside>
