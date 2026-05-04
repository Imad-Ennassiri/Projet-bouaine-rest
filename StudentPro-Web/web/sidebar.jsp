<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Admin"%>
<%
    Admin currentAdmin = (Admin) session.getAttribute("admin");
    String photo = (currentAdmin != null && currentAdmin.getPhotoPath() != null) ? currentAdmin.getPhotoPath() : "default-admin.png";
    String name = (currentAdmin != null && currentAdmin.getFullName() != null) ? currentAdmin.getFullName() : "Admin";
%>
<aside class="sidebar">
    <div class="user-profile-card" style="background: #fcf3f3; border-radius: 20px; padding: 15px; display: flex; align-items: center; margin-bottom: 3rem;">
        <img src="uploads/<%= photo %>" class="student-photo" style="width: 50px; height: 50px; margin-right: 15px; margin-bottom: 0;" onerror="this.src='https://ui-avatars.com/api/?name=<%= name %>&background=8b0000&color=fff'">
        <div class="info">
            <span style="font-size: 0.65rem; text-transform: uppercase; letter-spacing: 1px; color: var(--sun-warm); font-weight: 800; display: block;">Administrateur</span>
            <span class="name" style="font-size: 0.9rem;"><%= name %></span>
        </div>
    </div>
    
    <div style="display: flex; flex-direction: column; gap: 10px;">
        <a href="dashboard.jsp" class="role-btn <%= request.getRequestURI().contains("dashboard.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-th-large"></i> Dashboard
        </a>
        <a href="add-student.jsp" class="role-btn <%= request.getRequestURI().contains("add-student.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-user-plus"></i> Inscriptions
        </a>
        <a href="manage-majors.jsp" class="role-btn <%= request.getRequestURI().contains("manage-majors.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-university"></i> Filières
        </a>
        <a href="profile.jsp" class="role-btn <%= request.getRequestURI().contains("profile.jsp") ? "active" : "" %>" style="text-decoration: none; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-user-shield"></i> Profil
        </a>
    </div>

    <div style="margin-top: auto; padding-top: 2rem; border-top: 1px solid #f5f5f5;">
        <a href="logout.jsp" style="text-decoration: none; color: #e74c3c; font-weight: 700; font-size: 0.85rem; display: flex; align-items: center; gap: 15px; padding: 15px 20px;">
            <i class="fas fa-sign-out-alt"></i> Déconnexion
        </a>
    </div>
</aside>
