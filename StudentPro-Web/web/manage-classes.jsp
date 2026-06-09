<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Major, com.studentpro.model.SchoolClass, com.studentpro.model.Student, com.studentpro.dao.MajorDAO, com.studentpro.dao.ClassDAO, java.util.List"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    MajorDAO majorDAO = new MajorDAO();
    ClassDAO classDAO = new ClassDAO();
    List<Major> majors = majorDAO.getAllMajors();
    
    // Get Selected Major
    int selectedMajorId = 0; // Default to 0 (Show All)
    String majorIdStr = request.getParameter("majorId");
    if (majorIdStr != null && !majorIdStr.isEmpty()) {
        try {
            selectedMajorId = Integer.parseInt(majorIdStr);
        } catch (NumberFormatException e) {}
    }
    
    // Get Selected Year Level
    String[] yearLevels = {"Toutes les années", "1ère année", "2ème année", "3ème année", "Master 1", "Master 2"};
    String rawYear = request.getParameter("yearLevel");
    String selectedYearLevel = "Toutes les années";
    if (rawYear != null) {
        if (rawYear.contains("1") && !rawYear.contains("Master")) selectedYearLevel = "1ère année";
        else if (rawYear.contains("2") && !rawYear.contains("Master")) selectedYearLevel = "2ème année";
        else if (rawYear.contains("3")) selectedYearLevel = "3ème année";
        else if (rawYear.contains("Master 1")) selectedYearLevel = "Master 1";
        else if (rawYear.contains("Master 2")) selectedYearLevel = "Master 2";
    }
    
    // Fetch Classes (using DAO directly)
    List<SchoolClass> schoolClasses;
    List<Student> unassignedStudents = new java.util.ArrayList<Student>();
    if (selectedMajorId > 0) {
        String filterYear = selectedYearLevel.equals("Toutes les années") ? "" : selectedYearLevel;
        schoolClasses = classDAO.getClasses(selectedMajorId, filterYear);
        unassignedStudents = classDAO.getUnassignedStudents(selectedMajorId, filterYear);
    } else {
        schoolClasses = classDAO.getAllClasses();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion des Classes | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        .class-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 2rem;
            margin-top: 2rem;
        }
        .class-card {
            background: var(--white-pure);
            border-radius: 30px;
            padding: 2rem;
            box-shadow: var(--shadow-premium);
            border: 1px solid rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            min-height: 380px;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .class-card:hover {
            transform: translateY(-10px);
            border-color: rgba(231, 76, 60, 0.3);
            box-shadow: 0 30px 60px rgba(139, 0, 0, 0.15);
        }
        .class-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px dashed #f5f5f7;
            padding-bottom: 1rem;
            margin-bottom: 1.5rem;
        }
        .class-title {
            font-size: 1.3rem;
            font-weight: 800;
            color: var(--text-main);
        }
        .class-students {
            flex-grow: 1;
            overflow-y: auto;
            max-height: 200px;
            margin-bottom: 1.5rem;
            padding-right: 5px;
        }
        /* Custom scrollbar for students list */
        .class-students::-webkit-scrollbar {
            width: 4px;
        }
        .class-students::-webkit-scrollbar-thumb {
            background: #eee;
            border-radius: 10px;
        }
        .student-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px;
            background: #fdfbf7;
            border-radius: 15px;
            margin-bottom: 8px;
            border: 1px solid rgba(0,0,0,0.02);
            transition: 0.2s;
        }
        .student-item:hover {
            background: #fcf3f3;
        }
        .student-info {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .student-avatar {
            width: 32px;
            height: 32px;
            border-radius: 10px;
            object-fit: cover;
            border: 1px solid #eee;
        }
        .student-name {
            font-size: 0.85rem;
            font-weight: 700;
            color: var(--text-main);
        }
        .remove-student-btn {
            color: #e74c3c;
            background: transparent;
            border: none;
            cursor: pointer;
            padding: 5px;
            font-size: 0.9rem;
            transition: 0.2s;
        }
        .remove-student-btn:hover {
            transform: scale(1.2);
        }
        /* Modal Style */
        .modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100vw;
            height: 100vh;
            background: rgba(0,0,0,0.4);
            backdrop-filter: blur(8px);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 1000;
            animation: fadeIn 0.3s ease-out;
        }
        .modal-card {
            background: var(--white-pure);
            width: 90%;
            max-width: 550px;
            border-radius: 40px;
            padding: 2.5rem;
            box-shadow: 0 30px 80px rgba(139,0,0,0.15);
            display: flex;
            flex-direction: column;
            max-height: 80vh;
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #eee;
            padding-bottom: 1rem;
            margin-bottom: 1.5rem;
        }
        .modal-title {
            font-family: 'Playfair Display', serif;
            font-size: 1.6rem;
            font-weight: 900;
        }
        .modal-students-list {
            overflow-y: auto;
            flex-grow: 1;
            padding-right: 5px;
        }
        .modal-students-list::-webkit-scrollbar {
            width: 4px;
        }
        .modal-students-list::-webkit-scrollbar-thumb {
            background: #eee;
            border-radius: 10px;
        }
        .assign-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 15px;
            border-radius: 18px;
            background: #fdfbf7;
            margin-bottom: 10px;
            border: 1px solid #eee;
        }
        .assign-item:hover {
            border-color: var(--sun-bright);
        }
        .close-modal-btn {
            background: #f5f5f7;
            border: none;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            font-weight: bold;
            font-size: 1rem;
            transition: 0.2s;
        }
        .close-modal-btn:hover {
            background: #e74c3c;
            color: white;
        }
        .filter-select {
            border: 1px solid #eee;
            padding: 12px 20px;
            border-radius: 18px;
            outline: none;
            font-family: 'Outfit', sans-serif;
            font-weight: 700;
            background: white;
            color: var(--text-main);
            min-width: 220px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.02);
            transition: 0.3s;
        }
        .filter-select:focus {
            border-color: var(--sun-warm);
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: scale(0.95); }
            to { opacity: 1; transform: scale(1); }
        }
    </style>
</head>
<body>
    <%@include file="sidebar.jsp" %>
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Gestion des <span>Classes.</span></div>
                <div class="page-subtitle">Organisez vos classes par filière et année</div>
            </div>
        </header>

        <!-- Sélecteur de Contexte (Filière & Année) -->
        <div class="card" style="padding: 2rem; border-radius: 30px; margin-bottom: 3rem;">
            <form id="filterForm" action="manage-classes.jsp" method="GET" style="display: flex; flex-wrap: wrap; gap: 1.5rem; align-items: center;">
                <div style="display: flex; flex-direction: column; gap: 5px;">
                    <label style="font-size: 0.7rem; font-weight: 800; text-transform: uppercase; color: var(--text-muted); margin-left: 5px;">Filière</label>
                    <select name="majorId" class="filter-select" onchange="document.getElementById('filterForm').submit()">
                        <option value="0" <%= selectedMajorId == 0 ? "selected" : "" %>>Toutes les filières</option>
                        <% for (Major m : majors) { %>
                            <option value="<%= m.getId() %>" <%= m.getId() == selectedMajorId ? "selected" : "" %>><%= m.getName() %></option>
                        <% } %>
                    </select>
                </div>
                
                <div style="display: flex; flex-direction: column; gap: 5px;">
                    <label style="font-size: 0.7rem; font-weight: 800; text-transform: uppercase; color: var(--text-muted); margin-left: 5px;">Année Académique</label>
                    <select name="yearLevel" class="filter-select" onchange="document.getElementById('filterForm').submit()">
                        <% for (String y : yearLevels) { %>
                            <option value="<%= y %>" <%= y.equals(selectedYearLevel) ? "selected" : "" %>><%= y %></option>
                        <% } %>
                    </select>
                </div>
            </form>
        </div>

        <% if (selectedMajorId == 0) { %>
        <div style="background: #fff8e1; border-left: 4px solid #f39c12; padding: 15px 20px; border-radius: 12px; margin-bottom: 2rem; color: #d68910; font-weight: 600;">
            <i class="fas fa-info-circle" style="margin-right: 8px;"></i> Veuillez sélectionner une filière pour créer une classe ou affecter des étudiants.
        </div>
        <% } %>

        <div style="display: grid; grid-template-columns: <%= selectedMajorId > 0 ? "1fr 2.5fr" : "1fr" %>; gap: 4rem; align-items: start;">
            
            <% if (selectedMajorId > 0) { %>
            <!-- Créer une classe -->
            <div>
                <div class="section-title">Nouvelle Classe</div>
                <div class="card" style="padding: 2.5rem; border-radius: 35px;">
                    <form action="class" method="POST">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="majorId" value="<%= selectedMajorId %>">
                        <input type="hidden" name="yearLevel" value="<%= selectedYearLevel.equals("Toutes les années") ? "1ère année" : selectedYearLevel %>">

                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label>Nom de la classe / Groupe</label>
                            <input type="text" name="className" placeholder="ex: Groupe A, Classe 1" required>
                        </div>
                        <button type="submit" class="btn-wow">Créer la classe</button>
                    </form>
                </div>
            </div>
            <% } %>

            <!-- Liste des classes -->
            <div>
                <div class="section-title">
                    <%= selectedMajorId == 0 ? "Toutes les Classes Existantes" : "Classes existantes (" + selectedYearLevel + ")" %>
                </div>
                <% if (schoolClasses.isEmpty()) { %>
                    <div style="text-align: center; padding: 4rem; background: white; border-radius: 35px; color: var(--text-muted); border: 1px solid rgba(0,0,0,0.03);">
                        <i class="fas fa-users-slash" style="font-size: 4rem; color: #eee; margin-bottom: 1.5rem;"></i>
                        <p style="font-weight: 700; font-size: 1.1rem; color: #bbb;">Aucune classe créée pour cette filière et année.</p>
                    </div>
                <% } else { %>
                    <div class="class-grid">
                        <% 
                            for (SchoolClass c : schoolClasses) { 
                                List<Student> classStudents = classDAO.getStudentsByClass(c.getId());
                        %>
                            <div class="class-card">
                                <div>
                                    <div class="class-header" style="flex-direction: column; align-items: flex-start; gap: 10px;">
                                        <div style="display: flex; justify-content: space-between; width: 100%; align-items: center;">
                                            <div class="class-title">
                                                <i class="fas fa-graduation-cap" style="color: var(--sun-warm); margin-right: 8px;"></i>
                                                <%= c.getName() %>
                                            </div>
                                            <div style="display: flex; gap: 10px;">
                                                <a href="javascript:void(0)" onclick="renameClass(<%= c.getId() %>, '<%= c.getName().replace("'", "\\'") %>')" style="color: #f39c12; font-size: 0.95rem;">
                                                    <i class="fas fa-edit"></i>
                                                </a>
                                                <a href="javascript:void(0)" onclick="confirmDeleteClass(<%= c.getId() %>)" style="color: #e74c3c; font-size: 0.95rem;">
                                                    <i class="fas fa-trash"></i>
                                                </a>
                                            </div>
                                        </div>
                                        <div style="display: flex; gap: 8px; flex-wrap: wrap;">
                                            <span style="background: #fdfbf7; border: 1px solid #eee; padding: 4px 10px; border-radius: 8px; font-size: 0.7rem; font-weight: 700; color: var(--text-muted);">
                                                <%= c.getMajorName() %>
                                            </span>
                                            <span style="background: #fff8e1; color: #f39c12; padding: 4px 10px; border-radius: 8px; font-size: 0.7rem; font-weight: 700;">
                                                <%= c.getYearLevel() %>
                                            </span>
                                        </div>
                                    </div>

                                    <div class="class-students">
                                        <% if (classStudents.isEmpty()) { %>
                                            <div style="text-align: center; padding: 2rem 1rem; color: #ccc; font-style: italic; font-size: 0.8rem;">
                                                Aucun étudiant affecté
                                            </div>
                                        <% } else { %>
                                            <% for (Student s : classStudents) { %>
                                                <div class="student-item">
                                                    <div class="student-info">
                                                        <img class="student-avatar" src="uploads/<%= s.getPhotoPath() %>" 
                                                             onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=fcf3f3&color=8b0000'">
                                                        <span class="student-name"><%= s.getFirstName() %> <%= s.getLastName() %></span>
                                                    </div>
                                                    <form action="class" method="POST" style="display: inline;">
                                                        <input type="hidden" name="action" value="removeStudent">
                                                        <input type="hidden" name="studentId" value="<%= s.getId() %>">
                                                        <input type="hidden" name="majorId" value="<%= selectedMajorId %>">
                                                        <input type="hidden" name="yearLevel" value="<%= selectedYearLevel %>">
                                                        <button type="submit" class="remove-student-btn" title="Désaffecter de la classe">
                                                            <i class="fas fa-user-minus"></i>
                                                        </button>
                                                    </form>
                                                </div>
                                            <% } %>
                                        <% } %>
                                    </div>
                                </div>

                                <% if (selectedMajorId > 0) { %>
                                <button class="btn-wow" onclick="openAssignModal(<%= c.getId() %>, '<%= c.getName().replace("'", "\\'") %>')" 
                                        style="padding: 12px 20px; font-size: 0.85rem; border-radius: 18px; box-shadow: none; width: 100%;">
                                    <i class="fas fa-user-plus" style="margin-right: 5px;"></i> Affecter des étudiants
                                </button>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

        </div>
    </div>

    <!-- Modal pour Affecter les Étudiants -->
    <div id="assignModal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <div class="modal-title">Affecter à <span id="modalClassName" style="color: var(--sun-warm);">Classe</span></div>
                <button class="close-modal-btn" onclick="closeAssignModal()">&times;</button>
            </div>
            
            <div class="modal-students-list">
                <% if (unassignedStudents == null || unassignedStudents.isEmpty()) { %>
                    <div style="text-align: center; padding: 3rem 1rem; color: #ccc; font-style: italic;">
                        Aucun étudiant non-affecté dans cette filière/année.
                    </div>
                <% } else { %>
                    <% for (Student s : unassignedStudents) { %>
                        <div class="assign-item">
                            <div class="student-info">
                                <img class="student-avatar" src="uploads/<%= s.getPhotoPath() %>" 
                                     onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=fcf3f3&color=8b0000'">
                                <div>
                                    <div style="font-size: 0.9rem; font-weight: 700; color: var(--text-main);"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                                    <div style="font-size: 0.75rem; color: var(--text-muted);"><%= s.getEmail() %></div>
                                </div>
                            </div>
                            
                            <form action="class" method="POST">
                                <input type="hidden" name="action" value="assignStudent">
                                <input type="hidden" name="studentId" value="<%= s.getId() %>">
                                <input type="hidden" name="classId" class="modal-class-input">
                                <input type="hidden" name="majorId" value="<%= selectedMajorId %>">
                                <input type="hidden" name="yearLevel" value="<%= selectedYearLevel %>">
                                <button type="submit" class="btn-wow" style="padding: 8px 18px; font-size: 0.75rem; border-radius: 12px; box-shadow: none; width: auto;">
                                    Ajouter
                                </button>
                            </form>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </div>
    </div>

    <script>
        function openAssignModal(classId, className) {
            document.getElementById('modalClassName').innerText = className;
            // Set the classId in all the modal assign forms
            var inputs = document.getElementsByClassName('modal-class-input');
            for (var i = 0; i < inputs.length; i++) {
                inputs[i].value = classId;
            }
            document.getElementById('assignModal').style.display = 'flex';
        }

        function closeAssignModal() {
            document.getElementById('assignModal').style.display = 'none';
        }

        // Close modal when clicking outside of modal-card
        window.onclick = function(event) {
            var modal = document.getElementById('assignModal');
            if (event.target == modal) {
                closeAssignModal();
            }
        }

        function renameClass(id, currentName) {
            Swal.fire({
                title: 'Renommer la classe',
                input: 'text',
                inputValue: currentName,
                inputPlaceholder: 'Entrez le nouveau nom...',
                showCancelButton: true,
                confirmButtonText: 'Renommer',
                cancelButtonText: 'Annuler',
                inputValidator: (value) => {
                    if (!value || !value.trim()) {
                        return 'Le nom ne peut pas être vide !';
                    }
                }
            }).then((result) => {
                if (result.isConfirmed) {
                    var form = document.createElement('form');
                    form.method = 'POST';
                    form.action = 'class';
                    
                    var act = document.createElement('input');
                    act.type = 'hidden';
                    act.name = 'action';
                    act.value = 'update';
                    form.appendChild(act);
                    
                    var classId = document.createElement('input');
                    classId.type = 'hidden';
                    classId.name = 'id';
                    classId.value = id;
                    form.appendChild(classId);
                    
                    var name = document.createElement('input');
                    name.type = 'hidden';
                    name.name = 'className';
                    name.value = result.value.trim();
                    form.appendChild(name);
                    
                    var maj = document.createElement('input');
                    maj.type = 'hidden';
                    maj.name = 'majorId';
                    maj.value = '<%= selectedMajorId %>';
                    form.appendChild(maj);
                    
                    var yr = document.createElement('input');
                    yr.type = 'hidden';
                    yr.name = 'yearLevel';
                    yr.value = '<%= selectedYearLevel %>';
                    form.appendChild(yr);
                    
                    document.body.appendChild(form);
                    form.submit();
                }
            });
        }

        function confirmDeleteClass(id) {
            Swal.fire({
                title: 'Supprimer cette classe ?',
                text: 'Tous les étudiants de cette classe seront désaffectés. Les comptes étudiants ne seront pas supprimés.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Oui, supprimer !',
                cancelButtonText: 'Annuler',
                confirmButtonColor: '#e74c3c'
            }).then((result) => {
                if (result.isConfirmed) {
                    var form = document.createElement('form');
                    form.method = 'POST';
                    form.action = 'class';
                    
                    var act = document.createElement('input');
                    act.type = 'hidden';
                    act.name = 'action';
                    act.value = 'delete';
                    form.appendChild(act);
                    
                    var classId = document.createElement('input');
                    classId.type = 'hidden';
                    classId.name = 'id';
                    classId.value = id;
                    form.appendChild(classId);
                    
                    var maj = document.createElement('input');
                    maj.type = 'hidden';
                    maj.name = 'majorId';
                    maj.value = '<%= selectedMajorId %>';
                    form.appendChild(maj);
                    
                    var yr = document.createElement('input');
                    yr.type = 'hidden';
                    yr.name = 'yearLevel';
                    yr.value = '<%= selectedYearLevel %>';
                    form.appendChild(yr);
                    
                    document.body.appendChild(form);
                    form.submit();
                }
            });
        }
    </script>
</body>
</html>
