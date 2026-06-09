<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%
    Student currentStudent = (Student) session.getAttribute("student");
    if(currentStudent == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String uri  = request.getRequestURI();
    String sName = currentStudent.getFirstName() + " " + currentStudent.getLastName();
%>
<aside class="sidebar">
    <!-- Brand -->
    <div class="sb-brand">
        <div class="sb-brand-title">Student<span>Pro.</span></div>
        <div class="sb-brand-sub">Espace Étudiant</div>
    </div>

    <!-- User card -->
    <div class="sb-user">
        <img src="uploads/<%= currentStudent.getPhotoPath() %>"
             onerror="this.src='https://ui-avatars.com/api/?name=<%= currentStudent.getFirstName().replace(" ","+") %>+<%= currentStudent.getLastName().replace(" ","+") %>&background=e63946&color=fff&bold=true'"
             alt="<%= sName %>">
        <div class="sb-user-info">
            <span class="sb-user-role"><i class="fas fa-user-graduate" style="margin-right:4px;font-size:0.55rem;"></i><%= currentStudent.getYearLevel() %></span>
            <span class="sb-user-name"><%= sName %></span>
        </div>
    </div>

    <!-- Navigation -->
    <nav class="sb-nav">
        <div class="sb-nav-label">Mon Espace</div>

        <a href="student-portal.jsp" class="sb-link <%= uri.contains("student-portal.jsp") ? "active" : "" %>">
            <i class="fas fa-home"></i> Accueil
        </a>
        <a href="student-profile.jsp" class="sb-link <%= uri.contains("student-profile.jsp") ? "active" : "" %>">
            <i class="fas fa-user"></i> Mon Profil
        </a>
    </nav>

    <!-- Info card -->
    <div style="margin:0 1rem 1rem; padding:1rem; background:rgba(244,162,97,0.08); border:1px solid rgba(244,162,97,0.15); border-radius:14px;">
        <div style="font-size:0.68rem; font-weight:800; text-transform:uppercase; letter-spacing:1.5px; color:rgba(244,162,97,0.7); margin-bottom:6px;">Filière</div>
        <div style="font-size:0.88rem; font-weight:700; color:rgba(255,255,255,0.8);"><%= currentStudent.getMajorName() != null ? currentStudent.getMajorName() : "—" %></div>
        <% if(currentStudent.getClassName() != null && !currentStudent.getClassName().isEmpty()) { %>
        <div style="font-size:0.8rem; color:rgba(255,255,255,0.45); margin-top:3px;"><%= currentStudent.getClassName() %></div>
        <% } %>
    </div>

    <!-- Footer -->
    <div class="sb-footer">
        <a href="logout.jsp" class="sb-logout">
            <i class="fas fa-sign-out-alt"></i> Déconnexion
        </a>
    </div>
</aside>
