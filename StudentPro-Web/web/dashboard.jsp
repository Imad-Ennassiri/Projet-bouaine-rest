<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%@page import="java.util.List"%>
<%@page import="com.studentpro.service.StudentService"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    StudentService service = new StudentService();
    String query = request.getParameter("search");
    String majorFilter = request.getParameter("majorId");
    
    List<Student> students;
    if(query != null && !query.isEmpty()) {
        students = service.searchStudents(query);
    } else if(majorFilter != null && !majorFilter.isEmpty() && !majorFilter.equals("0")) {
        // Correction du Diamond Operator pour compatibilité Java 1.5/1.6
        students = new java.util.ArrayList<Student>();
        int filterId = Integer.parseInt(majorFilter);
        for(Student s : service.getAllStudents()) {
            if(s.getMajorId() == filterId) students.add(s);
        }
    } else {
        students = service.getAllStudents();
    }
    List<com.studentpro.model.Major> allMajors = service.getAllMajors();
    double totalFees = service.getTotalFees();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="sidebar.jsp" %>

    <div class="main-wrapper">
        <header class="header">
            <div class="logo-text">The Student <span>Society.</span></div>
            <div class="search-box">
                <form action="dashboard.jsp" method="GET" style="display: flex; gap: 20px; align-items: center;">
                    <select name="majorId" onchange="this.form.submit()" 
                            style="padding: 10px; border-radius: 12px; border: 1px solid #eee; outline: none; font-family: 'Outfit';">
                        <option value="0">Toutes les filières</option>
                        <% for(com.studentpro.model.Major m : allMajors) { %>
                            <option value="<%= m.getId() %>" <%= (majorFilter != null && Integer.parseInt(majorFilter) == m.getId()) ? "selected" : "" %>><%= m.getName() %></option>
                        <% } %>
                    </select>
                    <input type="text" name="search" placeholder="Rechercher..." value="<%= query != null ? query : "" %>" 
                           style="border: none; background: transparent; border-bottom: 2px solid var(--sun-warm); padding: 5px; outline: none; font-size: 1rem;">
                </form>
            </div>
        </header>

        <div class="stats-grid">
            <div class="stat-widget">
                <i class="fas fa-user-graduate"></i>
                <span class="stat-num"><%= students.size() %></span>
                <span style="font-size: 0.8rem; color: #999; text-transform: uppercase;">Étudiants</span>
            </div>
            <div class="stat-widget">
                <i class="fas fa-university"></i>
                <span class="stat-num"><%= allMajors.size() %></span>
                <span style="font-size: 0.8rem; color: #999; text-transform: uppercase;">Filières</span>
            </div>
            <div class="stat-widget">
                <i class="fas fa-coins"></i>
                <span class="stat-num"><%= (int)totalFees %></span>
                <span style="font-size: 0.8rem; color: #999; text-transform: uppercase;">Collecté (DH)</span>
            </div>
            <div class="stat-widget">
                <i class="fas fa-check-circle"></i>
                <span class="stat-num"><%= (int)((totalFees/(30000.0 * (students.size() > 0 ? students.size() : 1)))*100) %>%</span>
                <span style="font-size: 0.8rem; color: #999; text-transform: uppercase;">Taux Paiement</span>
            </div>
        </div>

        <div class="section-title">Registre des Étudiants</div>

        <div style="display: flex; justify-content: flex-end; margin-bottom: 2rem;">
            <a href="add-student.jsp" class="btn-wow" style="width: auto; padding: 12px 30px; font-size: 0.8rem;">+ Nouvel Étudiant</a>
        </div>

        <div class="student-list">
            <% for(Student s : students) { %>
            <div class="student-card">
                <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo" onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=fcf3f3&color=8b0000'">
                
                <div style="flex-grow: 1;">
                    <div class="name"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                    <div style="display: flex; align-items: center; gap: 15px; margin-top: 5px;">
                        <span class="major-tag"><%= s.getMajorName() %></span>
                        <span class="badge-pay <%= s.isPaymentComplete() ? "pay-ok" : "pay-pending" %>">
                            <%= s.isPaymentComplete() ? "Réglé" : "Reliquat: " + (int)s.getRemainingFees() + " DH" %>
                        </span>
                        <span class="major-tag" style="background: #fff8e1; color: #ff8f00; border-color: #ffe082;">
                            <i class="fas fa-star" style="font-size: 0.7rem; margin-right: 4px;"></i>
                            <%= String.format("%.2f", s.getAverage()) %> / 20
                        </span>
                    </div>
                </div>

                <div style="display: flex; gap: 10px; align-items: center;">
                    <a href="javascript:void(0)" onclick="addPayment(<%= s.getId() %>, '<%= s.getFirstName().replace("'", "\\'") %>')" class="action-link" style="color: #27ae60;"><i class="fas fa-hand-holding-usd"></i> Payer</a>
                    <a href="manage-grades.jsp?id=<%= s.getId() %>" class="action-link" style="color: var(--sun-warm);"><i class="fas fa-graduation-cap"></i> Notes</a>
                    <a href="student?action=edit&id=<%= s.getId() %>" class="action-link"><i class="fas fa-edit"></i></a>
                    <a href="javascript:void(0)" onclick="confirmDelete('student?action=delete&id=<%= s.getId() %>')" class="action-link" style="color: #e74c3c;"><i class="fas fa-trash"></i></a>
                </div>
            </div>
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
