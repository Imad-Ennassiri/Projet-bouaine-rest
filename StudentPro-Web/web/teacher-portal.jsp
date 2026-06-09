<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.model.Major, com.studentpro.model.Teacher"%>
<%@page import="java.util.List"%>
<%@page import="com.studentpro.dao.StudentDAO"%>
<%@page import="com.studentpro.dao.MajorDAO"%>
<%
    Teacher currentTeacher = (Teacher) session.getAttribute("teacher");
    if(currentTeacher == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    StudentDAO studentDAO = new StudentDAO();
    MajorDAO majorDAO = new MajorDAO();
    String query = request.getParameter("search");
    String majorFilter = request.getParameter("majorId");
    
    List<Student> students;
    if(query != null && !query.isEmpty()) {
        students = studentDAO.searchStudents(query); // We could filter this by teacher too, but let's keep simple search
    } else if(majorFilter != null && !majorFilter.isEmpty() && !majorFilter.equals("0")) {
        students = new java.util.ArrayList<Student>();
        int filterId = Integer.parseInt(majorFilter);
        for(Student s : studentDAO.getStudentsByTeacher(currentTeacher.getId())) {
            if(s.getMajorId() == filterId) students.add(s);
        }
    } else {
        students = studentDAO.getStudentsByTeacher(currentTeacher.getId());
    }
    List<Major> allMajors = majorDAO.getAllMajors();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Espace Enseignant | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <jsp:include page="teacher-sidebar.jsp" />

    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Espace <span>Enseignant.</span></div>
                <div class="page-subtitle">Gérez les notes et les absences de vos étudiants</div>
            </div>
            <div class="search-box">
                <form action="teacher-portal.jsp" method="GET" style="display: flex; gap: 12px; align-items: center;">
                    <select name="majorId" class="filter-select" onchange="this.form.submit()">
                        <option value="0">Toutes les filières</option>
                        <% for(Major m : allMajors) { %>
                            <option value="<%= m.getId() %>" <%= (majorFilter != null && Integer.parseInt(majorFilter) == m.getId()) ? "selected" : "" %>><%= m.getName() %></option>
                        <% } %>
                    </select>
                    <div class="search-input-wrap">
                        <i class="fas fa-search"></i>
                        <input type="text" name="search" class="search-input" placeholder="Rechercher un étudiant..." value="<%= query != null ? query : "" %>">
                    </div>
                </form>
            </div>
        </header>

        <div class="stats-grid">
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-blue">
                    <i class="fas fa-user-graduate"></i>
                </div>
                <div class="stat-info">
                    <span class="value"><%= students.size() %></span>
                    <span class="label">Étudiants</span>
                </div>
            </div>
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-red">
                    <i class="fas fa-university"></i>
                </div>
                <div class="stat-info">
                    <span class="value"><%= allMajors.size() %></span>
                    <span class="label">Filières</span>
                </div>
            </div>
        </div>

        <div class="section-title">Liste des Étudiants pour la Saisie des Notes</div>

        <div class="student-list">
            <% for(Student s : students) { %>
            <div class="student-card">
                <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo" onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=fcf3f3&color=8b0000'">
                
                <div style="flex-grow: 1;">
                    <div class="name"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                    <div style="display: flex; align-items: center; gap: 10px; margin-top: 6px;">
                        <span class="badge badge-info"><%= s.getMajorName() %></span>
                        <span class="badge badge-warning">
                            <i class="fas fa-star" style="margin-right: 4px;"></i>
                            <%= String.format("%.2f", s.getAverage()) %> / 20
                        </span>
                    </div>
                </div>

                <div style="display: flex; gap: 10px; align-items: center; justify-content: flex-end;">
                    <button type="button" onclick="showStudentInfo('<%= s.getFirstName().replace("'", "\\'") %> <%= s.getLastName().replace("'", "\\'") %>', '<%= s.getClassName() != null ? s.getClassName().replace("'", "\\'") : "Non assigné" %>', '<%= s.getMajorName() != null ? s.getMajorName().replace("'", "\\'") : "Non assigné" %>', '<%= s.getYearLevel() != null ? s.getYearLevel().replace("'", "\\'") : "Non assignée" %>', '<%= s.getEmail() != null ? s.getEmail().replace("'", "\\'") : "Non spécifié" %>')" class="btn btn-sm" style="background: #3498db; color: white; border: none;">
                        <i class="fas fa-info-circle"></i> Infos
                    </button>
                    <a href="teacher-manage-grades.jsp?id=<%= s.getId() %>" class="btn btn-primary btn-sm">
                        <i class="fas fa-graduation-cap"></i> Saisir Notes
                    </a>
                    <a href="teacher-manage-absences.jsp?id=<%= s.getId() %>" class="btn btn-warning btn-sm">
                        <i class="fas fa-calendar-times"></i> Absences
                    </a>
                </div>
            </div>
            <% } %>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        function showStudentInfo(name, className, majorName, yearLevel, email) {
            Swal.fire({
                title: 'Informations Étudiant',
                html: '<div style="text-align: left; padding: 15px; background: #f8f9fa; border-radius: 12px; margin-top: 15px;">' +
                      '<div style="margin-bottom: 10px;"><strong><i class="fas fa-user text-muted"></i> Nom :</strong> ' + name + '</div>' +
                      '<div style="margin-bottom: 10px;"><strong><i class="fas fa-envelope text-muted"></i> Email :</strong> ' + email + '</div>' +
                      '<div style="margin-bottom: 10px;"><strong><i class="fas fa-chalkboard-teacher text-muted"></i> Classe :</strong> ' + className + '</div>' +
                      '<div style="margin-bottom: 10px;"><strong><i class="fas fa-university text-muted"></i> Filière :</strong> ' + majorName + '</div>' +
                      '<div style="margin-bottom: 5px;"><strong><i class="fas fa-layer-group text-muted"></i> Année :</strong> ' + yearLevel + '</div>' +
                      '</div>',
                icon: 'info',
                confirmButtonColor: '#3498db',
                confirmButtonText: 'Fermer'
            });
        }
    </script>
</body>
</html>
