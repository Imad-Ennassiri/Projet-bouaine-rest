<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Admin"%>
<%
    Admin currentAdmin = (Admin) session.getAttribute("admin");
    String photo = (currentAdmin != null && currentAdmin.getPhotoPath() != null) ? currentAdmin.getPhotoPath() : "default-admin.png";
    String name  = (currentAdmin != null && currentAdmin.getFullName() != null) ? currentAdmin.getFullName() : "Admin";
    String uri   = request.getRequestURI();
%>
<aside class="sidebar">
    <!-- Brand -->
    <div class="sb-brand">
        <div class="sb-brand-title">Student<span>Pro.</span></div>
        <div class="sb-brand-sub">Espace Administration</div>
    </div>

    <!-- User card -->
    <div class="sb-user">
        <img src="uploads/<%= photo %>"
             onerror="this.src='https://ui-avatars.com/api/?name=<%= name.replace(" ","+") %>&background=e63946&color=fff&bold=true'"
             alt="<%= name %>">
        <div class="sb-user-info">
            <span class="sb-user-role"><i class="fas fa-shield-alt" style="margin-right:4px;font-size:0.55rem;"></i>Administrateur</span>
            <span class="sb-user-name"><%= name %></span>
        </div>
    </div>

    <!-- Navigation -->
    <nav class="sb-nav">
        <div class="sb-nav-label">Menu Principal</div>

        <a href="dashboard.jsp" class="sb-link <%= uri.contains("dashboard.jsp") ? "active" : "" %>">
            <i class="fas fa-th-large"></i> Dashboard
        </a>
        <a href="add-student.jsp" class="sb-link <%= uri.contains("add-student.jsp") ? "active" : "" %>">
            <i class="fas fa-user-plus"></i> Inscriptions
        </a>
        <a href="manage-majors.jsp" class="sb-link <%= uri.contains("manage-majors.jsp") ? "active" : "" %>">
            <i class="fas fa-university"></i> Filières
        </a>
        <a href="manage-teachers.jsp" class="sb-link <%= uri.contains("manage-teachers.jsp") ? "active" : "" %>">
            <i class="fas fa-chalkboard-teacher"></i> Enseignants
        </a>
        <a href="manage-classes.jsp" class="sb-link <%= uri.contains("manage-classes.jsp") ? "active" : "" %>">
            <i class="fas fa-graduation-cap"></i> Classes
        </a>

        <div class="sb-nav-label">Compte</div>
        <a href="profile.jsp" class="sb-link <%= uri.contains("profile.jsp") ? "active" : "" %>">
            <i class="fas fa-user-shield"></i> Mon Profil
        </a>
    </nav>

    <!-- Footer -->
    <div class="sb-footer">
        <a href="logout.jsp" class="sb-logout">
            <i class="fas fa-sign-out-alt"></i> Déconnexion
        </a>
    </div>
</aside>
