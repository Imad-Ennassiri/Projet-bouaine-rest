<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Teacher"%>
<%
    Teacher currentTeacher = (Teacher) session.getAttribute("teacher");
    if(currentTeacher == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String photo     = (currentTeacher.getPhotoPath() != null) ? currentTeacher.getPhotoPath() : "default-teacher.png";
    String name      = (currentTeacher.getFullName() != null) ? currentTeacher.getFullName() : "Enseignant";
    String specialty = (currentTeacher.getSpecialty() != null) ? currentTeacher.getSpecialty() : "Enseignant";
    String uri       = request.getRequestURI();
%>
<aside class="sidebar">
    <!-- Brand -->
    <div class="sb-brand">
        <div class="sb-brand-title">Student<span>Pro.</span></div>
        <div class="sb-brand-sub">Espace Enseignant</div>
    </div>

    <!-- User card -->
    <div class="sb-user">
        <img src="uploads/<%= photo %>"
             onerror="this.src='https://ui-avatars.com/api/?name=<%= name.replace(" ","+") %>&background=e63946&color=fff&bold=true'"
             alt="<%= name %>">
        <div class="sb-user-info">
            <span class="sb-user-role"><i class="fas fa-chalkboard-teacher" style="margin-right:4px;font-size:0.55rem;"></i><%= specialty %></span>
            <span class="sb-user-name"><%= name %></span>
        </div>
    </div>

    <!-- Navigation -->
    <nav class="sb-nav">
        <div class="sb-nav-label">Menu Principal</div>

        <a href="teacher-portal.jsp" class="sb-link <%= uri.contains("teacher-portal.jsp") ? "active" : "" %>">
            <i class="fas fa-th-large"></i> Tableau de Bord
        </a>
        <a href="teacher-subjects.jsp" class="sb-link <%= uri.contains("teacher-subjects.jsp") ? "active" : "" %>">
            <i class="fas fa-book-open"></i> Mes Matières
        </a>
        <a href="teacher-manage-grades.jsp" class="sb-link <%= uri.contains("teacher-manage-grades.jsp") ? "active" : "" %>">
            <i class="fas fa-graduation-cap"></i> Saisie des Notes
        </a>
        <a href="teacher-manage-absences.jsp" class="sb-link <%= uri.contains("teacher-manage-absences.jsp") ? "active" : "" %>">
            <i class="fas fa-calendar-times"></i> Gestion Absences
        </a>

        <div class="sb-nav-label">Compte</div>
        <a href="teacher-profile.jsp" class="sb-link <%= uri.contains("teacher-profile.jsp") ? "active" : "" %>">
            <i class="fas fa-user-circle"></i> Mon Profil
        </a>
    </nav>

    <!-- Footer -->
    <div class="sb-footer">
        <a href="logout.jsp" class="sb-logout">
            <i class="fas fa-sign-out-alt"></i> Déconnexion
        </a>
    </div>
</aside>
