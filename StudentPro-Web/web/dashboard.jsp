<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%@page import="java.util.List"%>
<%@page import="com.studentpro.dao.StudentDAO"%>
<%@page import="com.studentpro.dao.MajorDAO"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    StudentDAO studentDAO = new StudentDAO();
    MajorDAO majorDAO = new MajorDAO();
    String query = request.getParameter("search");
    String majorFilter = request.getParameter("majorId");
    
    List<Student> students;
    if(query != null && !query.isEmpty()) {
        students = studentDAO.searchStudents(query);
    } else if(majorFilter != null && !majorFilter.isEmpty() && !majorFilter.equals("0")) {
        students = new java.util.ArrayList<Student>();
        int filterId = Integer.parseInt(majorFilter);
        for(Student s : studentDAO.getAllStudents()) {
            if(s.getMajorId() == filterId) students.add(s);
        }
    } else {
        students = studentDAO.getAllStudents();
    }
    List<com.studentpro.model.Major> allMajors = majorDAO.getAllMajors();
    double totalFees = studentDAO.getTotalFees();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="sidebar.jsp" %>

    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Tableau de <span>Bord.</span></div>
                <div class="page-subtitle">Vue d'ensemble de l'établissement</div>
            </div>
            <div class="search-box">
                <form action="dashboard.jsp" method="GET" style="display: flex; gap: 12px; align-items: center;">
                    <select name="majorId" class="filter-select" onchange="this.form.submit()">
                        <option value="0">Toutes les filières</option>
                        <% for(com.studentpro.model.Major m : allMajors) { %>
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
                <div class="stat-icon-wrapper icon-blue"><i class="fas fa-user-graduate"></i></div>
                <div class="stat-info">
                    <span class="value"><%= students.size() %></span>
                    <span class="label">Étudiants Inscrits</span>
                </div>
            </div>
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-red"><i class="fas fa-university"></i></div>
                <div class="stat-info">
                    <span class="value"><%= allMajors.size() %></span>
                    <span class="label">Filières Actives</span>
                </div>
            </div>
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-yellow"><i class="fas fa-coins"></i></div>
                <div class="stat-info">
                    <span class="value"><%= String.format("%,d", (int)totalFees) %></span>
                    <span class="label">DH Collectés</span>
                </div>
            </div>
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-green"><i class="fas fa-chart-pie"></i></div>
                <div class="stat-info">
                    <span class="value"><%= (int)((totalFees/(30000.0 * (students.size() > 0 ? students.size() : 1)))*100) %>%</span>
                    <span class="label">Taux de Paiement</span>
                </div>
            </div>
        </div>

        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem;">
            <div class="section-title" style="margin: 0;">Registre des Étudiants</div>
            <a href="add-student.jsp" class="btn btn-primary">
                <i class="fas fa-plus"></i> Nouvel Étudiant
            </a>
        </div>

        <div>
            <% if(students.isEmpty()) { %>
                <div class="empty-state">
                    <i class="fas fa-users-slash"></i>
                    <p>Aucun étudiant trouvé.</p>
                </div>
            <% } else { %>
                <% for(Student s : students) { %>
                <div class="student-card">
                    <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo" onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName().replace("'", "") %>+<%= s.getLastName().replace("'", "") %>&background=e63946&color=fff&bold=true'">
                    
                    <div style="flex-grow: 1;">
                        <div class="name"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                        <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-top: 6px;">
                            <span class="badge badge-info"><%= s.getMajorName() %></span>
                            <span class="badge <%= s.isPaymentComplete() ? "badge-success" : "badge-danger" %>">
                                <%= s.isPaymentComplete() ? "Paiement Réglé" : "Reliquat: " + (int)s.getRemainingFees() + " DH" %>
                            </span>
                            <span class="badge badge-warning">
                                <i class="fas fa-star" style="margin-right: 4px;"></i> <%= String.format("%.2f", s.getAverage()) %> / 20
                            </span>
                        </div>
                    </div>

                    <div style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap; justify-content: flex-end;">
                        <a href="javascript:void(0)" onclick="addPayment(<%= s.getId() %>, '<%= s.getFirstName().replace("'", "\\'") %>')" class="action-link" style="color: #16a34a; border-color: #bbf7d0; background: #f0fdf4;"><i class="fas fa-hand-holding-usd"></i> Payer</a>
                        <a href="manage-absences.jsp?id=<%= s.getId() %>" class="action-link" style="color: #d97706; border-color: #fef08a; background: #fffbeb;"><i class="fas fa-user-clock"></i> Absences</a>
                        <a href="manage-grades.jsp?id=<%= s.getId() %>" class="action-link" style="color: var(--red); border-color: #fecaca; background: #fff0f0;"><i class="fas fa-graduation-cap"></i> Notes</a>
                        <a href="student?action=edit&id=<%= s.getId() %>" class="action-link" title="Modifier"><i class="fas fa-edit"></i></a>
                        <a href="javascript:void(0)" onclick="confirmDelete('student?action=delete&id=<%= s.getId() %>')" class="action-link" title="Supprimer" style="color: #9b1b2a;"><i class="fas fa-trash"></i></a>
                    </div>
                </div>
                <% } %>
            <% } %>
        </div>
    </div>

    <script>
        function confirmDelete(url) {
            Swal.fire({
                title: 'Êtes-vous sûr ?',
                text: "Cette action est irréversible !",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Oui, supprimer !',
                cancelButtonText: 'Annuler',
                confirmButtonColor: '#e74c3c'
            }).then((result) => {
                if (result.isConfirmed) {
                    Swal.fire({
                        title: 'Opération en cours...',
                        icon: 'success',
                        toast: true,
                        position: 'top-end',
                        showConfirmButton: false,
                        timer: 800,
                        timerProgressBar: true
                    }).then(() => {
                        window.location.href = url;
                    });
                }
            });
        }

        function addPayment(id, name) {
            Swal.fire({
                title: 'Enregistrer un paiement',
                text: 'Montant versé par ' + name + ' (DH) :',
                input: 'number',
                inputAttributes: {
                    min: 1,
                    step: 1
                },
                showCancelButton: true,
                confirmButtonText: 'Valider le paiement',
                cancelButtonText: 'Annuler',
                inputValidator: (value) => {
                    if (!value || value <= 0) {
                        return 'Veuillez entrer un montant valide !';
                    }
                }
            }).then((result) => {
                if (result.isConfirmed && result.value) {
                    Swal.fire({
                        title: 'Paiement enregistré',
                        icon: 'success',
                        toast: true,
                        position: 'top-end',
                        showConfirmButton: false,
                        timer: 800,
                        timerProgressBar: true
                    }).then(() => {
                        window.location.href = "student?action=addPayment&id=" + id + "&amount=" + result.value;
                    });
                }
            });
        }
    </script>
</body>
</html>
