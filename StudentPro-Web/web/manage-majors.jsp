<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Major, com.studentpro.model.Teacher, com.studentpro.dao.MajorDAO, com.studentpro.dao.TeacherDAO, java.util.List, java.sql.*"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    MajorDAO majorDAO = new MajorDAO();
    TeacherDAO teacherDAO = new TeacherDAO();
    List<Major> majors = majorDAO.getAllMajors();
    List<Teacher> allTeachers = teacherDAO.getAllTeachers();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion des Filières | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=8">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="sidebar.jsp" %>
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Configuration <span>Filières.</span></div>
                <div class="page-subtitle">Gérez vos filières et leurs modules</div>
            </div>
        </header>

        <div style="display: grid; grid-template-columns: 1fr 1.5fr; gap: 4rem; margin-top: 2rem;">
            <!-- Formulaire d'ajout -->
            <div>
                <div class="form-section">
                    <div class="form-section-title"><i class="fas fa-plus-circle"></i> Nouvelle Filière</div>
                    <form action="major" method="POST">
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label>Nom de la filière</label>
                            <input type="text" name="majorName" placeholder="ex: Intelligence Artificielle" required>
                        </div>
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Créer la filière</button>
                    </form>
                </div>
            </div>

            <!-- Liste des filières -->
            <div>
                <div class="section-title">Filières & Modules</div>
                <div class="student-list" style="display: block;">
                    <% for(Major m : majors) { %>
                    <div class="card" style="margin-bottom: 2rem; padding: 2rem;">
                        <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 2px dashed var(--border); padding-bottom: 1rem; margin-bottom: 1.5rem;">
                            <div style="display: flex; align-items: center; gap: 15px;">
                                <div class="stat-icon-wrapper icon-red" style="width: 50px; height: 50px; font-size: 1.2rem;">
                                    <i class="fas fa-university"></i>
                                </div>
                                <div style="font-family: 'Playfair Display', serif; font-weight: 900; font-size: 1.4rem; color: var(--txt);"><%= m.getName() %></div>
                            </div>
                            <div style="display: flex; gap: 10px; align-items: center;">
                                <a href="javascript:void(0)" onclick="editMajor(<%= m.getId() %>, '<%= m.getName().replace("'", "\\'") %>')" class="action-link" style="color: #d97706; border-color: #fef08a; background: #fffbeb;" title="Modifier"><i class="fas fa-edit"></i></a>
                                <a href="javascript:void(0)" onclick="confirmDelete('major?action=deleteMajor&id=<%= m.getId() %>', 'Supprimer cette filière et TOUS ses modules ?')" class="action-link" style="color: var(--red); border-color: #fecaca; background: #fff0f0;" title="Supprimer"><i class="fas fa-trash"></i></a>
                            </div>
                        </div>
                        
                        <!-- Section 5 Années Académiques -->
                        <%
                            String[] years = {"1ère année", "2ème année", "3ème année", "Master 1", "Master 2"};
                            java.util.Map<String, java.util.List<java.util.Map<String, Object>>> modulesByYear = new java.util.HashMap<String, java.util.List<java.util.Map<String, Object>>>();
                            for(String y : years) {
                                modulesByYear.put(y, new java.util.ArrayList<java.util.Map<String, Object>>());
                            }
                            
                            Connection connMod = null;
                            PreparedStatement pstmtMod = null;
                            ResultSet rsMod = null;
                            try {
                                connMod = com.studentpro.db.DBConnection.getConnection();
                                pstmtMod = connMod.prepareStatement(
                                    "SELECT m.id, m.name, m.year_level, m.teacher_id, t.full_name as teacher_name " +
                                    "FROM modules m LEFT JOIN teachers t ON m.teacher_id = t.id " +
                                    "WHERE m.major_id = ?"
                                );
                                pstmtMod.setInt(1, m.getId());
                                rsMod = pstmtMod.executeQuery();
                                while(rsMod.next()) {
                                    String y = rsMod.getString("year_level");
                                    if(y == null || !modulesByYear.containsKey(y)) y = "1ère année"; // fallback
                                    java.util.Map<String, Object> modMap = new java.util.HashMap<String, Object>();
                                    modMap.put("id", rsMod.getInt("id"));
                                    modMap.put("name", rsMod.getString("name"));
                                    modMap.put("teacher_id", rsMod.getInt("teacher_id"));
                                    modMap.put("teacher_name", rsMod.getString("teacher_name"));
                                    modulesByYear.get(y).add(modMap);
                                }
                            } catch(Exception e) {}
                            finally {
                                if(rsMod != null) try { rsMod.close(); } catch(Exception e) {}
                                if(pstmtMod != null) try { pstmtMod.close(); } catch(Exception e) {}
                                if(connMod != null) try { connMod.close(); } catch(Exception e) {}
                            }
                        %>

                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; width: 100%;">
                            <% for(String y : years) { %>
                                <div class="year-column-premium">
                                    <div class="year-title-premium">
                                        <i class="fas fa-layer-group"></i> <%= y %>
                                    </div>
                                    
                                    <div style="display: flex; flex-direction: column; flex-grow: 1;">
                                        <% for(java.util.Map<String, Object> modMap : modulesByYear.get(y)) { 
                                            Object tidObj = modMap.get("teacher_id");
                                            int currentTeacherId = (tidObj != null) ? Integer.parseInt(tidObj.toString()) : 0;
                                        %>
                                            <div class="module-item-premium">
                                                <!-- Module name + delete -->
                                                <div class="module-name-premium">
                                                    <span><i class="fas fa-book-open" style="color: var(--sun-warm); margin-right: 5px; opacity: 0.8;"></i> <%= modMap.get("name") %></span>
                                                    <a href="javascript:void(0)" 
                                                       onclick="confirmDelete('major?action=deleteModule&id=<%= modMap.get("id") %>', 'Supprimer ce module ?')" 
                                                       style="color: #e74c3c; opacity: 0.5; transition: 0.2s;" onmouseover="this.style.opacity='1'" onmouseout="this.style.opacity='0.5'" title="Supprimer">
                                                        <i class="fas fa-trash"></i>
                                                    </a>
                                                </div>
                                                <!-- Inline teacher assignment dropdown -->
                                                <form action="major" method="POST" style="margin: 0;">
                                                    <input type="hidden" name="action" value="updateModule">
                                                    <input type="hidden" name="id" value="<%= modMap.get("id") %>">
                                                    <input type="hidden" name="moduleName" value="<%= modMap.get("name") %>">
                                                    <select name="teacherId" class="teacher-select-premium" onchange="this.form.submit()">
                                                        <option value="0">-- Sans enseignant --</option>
                                                        <% for(Teacher t : allTeachers) { %>
                                                            <option value="<%= t.getId() %>" 
                                                                <%= (t.getId() == currentTeacherId) ? "selected" : "" %>>
                                                                <%= t.getFullName() %> (<%= t.getSpecialty() %>)
                                                            </option>
                                                        <% } %>
                                                    </select>
                                                </form>
                                            </div>
                                        <% } %>
                                        <% if (modulesByYear.get(y).isEmpty()) { %>
                                            <div style="font-size: 0.75rem; color: #bdc3c7; font-style: italic; text-align: center; margin: 15px 0;">Aucun module assigné</div>
                                        <% } %>
                                    </div>


                                    <!-- Formulaire ajout module pour cette année -->
                                    <form action="major" method="POST" style="display: flex; flex-direction: column; gap: 5px;">
                                        <input type="hidden" name="action" value="addModule">
                                        <input type="hidden" name="majorId" value="<%= m.getId() %>">
                                        <input type="hidden" name="yearLevel" value="<%= y %>">
                                        <div style="display: flex; gap: 5px;">
                                            <input type="text" name="moduleName" placeholder="Nouveau module..." required 
                                                   style="flex-grow: 1; border: 1px solid #eee; padding: 8px 10px; border-radius: 8px; outline: none; font-size: 0.75rem; background: white;">
                                            <button type="submit" class="btn-wow" style="width: auto; padding: 8px 12px; font-size: 0.75rem; border-radius: 8px;">+</button>
                                        </div>
                                        <select name="teacherId" style="border: 1px solid #eee; padding: 8px 10px; border-radius: 8px; outline: none; font-size: 0.75rem; background: white; width: 100%;">
                                            <option value="">-- Sans enseignant --</option>
                                            <% for(Teacher t : allTeachers) { %>
                                                <option value="<%= t.getId() %>"><%= t.getFullName() %> (<%= t.getSpecialty() %>)</option>
                                            <% } %>
                                        </select>
                                    </form>
                                </div>
                            <% } %>
                        </div>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script>
        function confirmDelete(url, message) {
            Swal.fire({
                title: 'Êtes-vous sûr ?',
                text: message,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Oui, supprimer !',
                cancelButtonText: 'Annuler',
                confirmButtonColor: '#e74c3c'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = url;
                }
            });
        }

        function editMajor(id, currentName) {
            Swal.fire({
                title: 'Modifier la filière',
                input: 'text',
                inputValue: currentName,
                showCancelButton: true,
                confirmButtonText: 'Enregistrer',
                cancelButtonText: 'Annuler'
            }).then((result) => {
                if (result.isConfirmed && result.value && result.value.trim() !== '') {
                    let form = document.createElement('form');
                    form.method = 'POST';
                    form.action = 'major';
                    form.innerHTML = '<input type="hidden" name="action" value="updateMajor">' +
                                     '<input type="hidden" name="id" value="' + id + '">' +
                                     '<input type="hidden" name="majorName" value="' + result.value + '">';
                    document.body.appendChild(form);
                    form.submit();
                }
            });
        }

        function editModule(id, currentName, currentTeacherId) {
            let options = '<option value="">-- Sans enseignant --</option>';
            <% for(Teacher t : allTeachers) { %>
                options += '<option value="<%= t.getId() %>"' + (currentTeacherId == <%= t.getId() %> ? ' selected' : '') + '><%= t.getFullName().replace("'", "\\'") %></option>';
            <% } %>

            Swal.fire({
                title: 'Modifier le module',
                html: `
                    <input id="swal-input-name" class="swal2-input" value="${currentName}" placeholder="Nom du module">
                    <select id="swal-input-teacher" class="swal2-select" style="width: 80%; max-width: 100%;">
                        ${options}
                    </select>
                `,
                showCancelButton: true,
                confirmButtonText: 'Enregistrer',
                cancelButtonText: 'Annuler',
                preConfirm: () => {
                    return [
                        document.getElementById('swal-input-name').value,
                        document.getElementById('swal-input-teacher').value
                    ]
                }
            }).then((result) => {
                if (result.isConfirmed && result.value[0] && result.value[0].trim() !== '') {
                    let form = document.createElement('form');
                    form.method = 'POST';
                    form.action = 'major';
                    form.innerHTML = '<input type="hidden" name="action" value="updateModule">' +
                                     '<input type="hidden" name="id" value="' + id + '">' +
                                     '<input type="hidden" name="moduleName" value="' + result.value[0] + '">' +
                                     '<input type="hidden" name="teacherId" value="' + result.value[1] + '">';
                    document.body.appendChild(form);
                    form.submit();
                }
            });
        }
    </script>
</body>
</html>
