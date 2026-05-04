<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Major, com.studentpro.service.StudentService, java.util.List, java.sql.*"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    StudentService service = new StudentService();
    List<Major> majors = service.getAllMajors();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion des Filières | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="sidebar.jsp" %>
    <div class="main-wrapper">
        <header class="header">
            <div class="logo-text">Configuration <span>Filières.</span></div>
        </header>

        <div style="display: grid; grid-template-columns: 1fr 1.5fr; gap: 4rem; margin-top: 2rem;">
            <!-- Formulaire d'ajout -->
            <div>
                <div class="section-title">Nouvelle Filière</div>
                <div class="card" style="padding: 2.5rem; border-radius: 35px;">
                    <form action="major" method="POST">
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Nom de la filière</label>
                            <input type="text" name="majorName" placeholder="ex: Intelligence Artificielle" required 
                                   style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem;">
                        </div>
                        <button type="submit" class="btn-wow">Créer la filière</button>
                    </form>
                </div>
            </div>

            <!-- Liste des filières -->
            <div>
                <div class="section-title">Filières & Modules</div>
                <div class="student-list">
                    <% for(Major m : majors) { %>
                    <div class="student-card" style="flex-direction: column; align-items: flex-start; gap: 1rem; padding: 2rem;">
                        <div style="display: flex; justify-content: space-between; width: 100%; align-items: center;">
                            <div style="display: flex; align-items: center; gap: 15px;">
                                <div style="width: 40px; height: 40px; background: #fcf3f3; border-radius: 12px; display: flex; align-items: center; justify-content: center; color: var(--sun-warm);">
                                    <i class="fas fa-university"></i>
                                </div>
                                <span style="font-weight: 700; font-size: 1.1rem;"><%= m.getName() %></span>
                            </div>
                            <div style="display: flex; gap: 10px; align-items: center;">
                                <a href="javascript:void(0)" onclick="editMajor(<%= m.getId() %>, '<%= m.getName().replace("'", "\\'") %>')" style="color: #f39c12; font-size: 1.1rem;"><i class="fas fa-edit"></i></a>
                                <a href="javascript:void(0)" onclick="confirmDelete('major?action=deleteMajor&id=<%= m.getId() %>', 'Supprimer cette filière et TOUS ses modules ?')" style="color: #e74c3c; font-size: 1.1rem;"><i class="fas fa-trash"></i></a>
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
                                pstmtMod = connMod.prepareStatement("SELECT id, name, year_level FROM modules WHERE major_id = ?");
                                pstmtMod.setInt(1, m.getId());
                                rsMod = pstmtMod.executeQuery();
                                while(rsMod.next()) {
                                    String y = rsMod.getString("year_level");
                                    if(y == null || !modulesByYear.containsKey(y)) y = "1ère année"; // fallback
                                    java.util.Map<String, Object> modMap = new java.util.HashMap<String, Object>();
                                    modMap.put("id", rsMod.getInt("id"));
                                    modMap.put("name", rsMod.getString("name"));
                                    modulesByYear.get(y).add(modMap);
                                }
                            } catch(Exception e) {}
                            finally {
                                if(rsMod != null) try { rsMod.close(); } catch(Exception e) {}
                                if(pstmtMod != null) try { pstmtMod.close(); } catch(Exception e) {}
                                if(connMod != null) try { connMod.close(); } catch(Exception e) {}
                            }
                        %>

                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; width: 100%; margin-top: 15px; border-top: 1px solid #eee; padding-top: 15px;">
                            <% for(String y : years) { %>
                                <div style="background: #fdfbf7; border: 1px solid #eee; border-radius: 15px; padding: 15px;">
                                    <div style="font-size: 0.8rem; font-weight: 800; text-transform: uppercase; color: var(--sun-warm); margin-bottom: 15px; display: flex; align-items: center; gap: 8px;">
                                        <i class="fas fa-layer-group"></i> <%= y %>
                                    </div>
                                    
                                    <div style="display: flex; flex-direction: column; gap: 8px; margin-bottom: 15px;">
                                        <% for(java.util.Map<String, Object> modMap : modulesByYear.get(y)) { %>
                                            <div style="background: white; border: 1px solid #eee; padding: 8px 12px; border-radius: 8px; font-size: 0.85rem; color: var(--text-main); display: flex; justify-content: space-between; align-items: center;">
                                                <span style="font-weight: 600;"><%= modMap.get("name") %></span>
                                                <div style="display: flex; gap: 8px;">
                                                    <a href="javascript:void(0)" onclick="editModule(<%= modMap.get("id") %>, '<%= modMap.get("name").toString().replace("'", "\\'") %>')" style="color: #f39c12;"><i class="fas fa-edit"></i></a>
                                                    <a href="javascript:void(0)" onclick="confirmDelete('major?action=deleteModule&id=<%= modMap.get("id") %>', 'Supprimer ce module ?')" style="color: #e74c3c;"><i class="fas fa-trash"></i></a>
                                                </div>
                                            </div>
                                        <% } %>
                                        <% if (modulesByYear.get(y).isEmpty()) { %>
                                            <div style="font-size: 0.75rem; color: #aaa; font-style: italic; text-align: center; margin: 10px 0;">Aucun module</div>
                                        <% } %>
                                    </div>

                                    <!-- Formulaire ajout module pour cette année -->
                                    <form action="major" method="POST" style="display: flex; gap: 5px;">
                                        <input type="hidden" name="action" value="addModule">
                                        <input type="hidden" name="majorId" value="<%= m.getId() %>">
                                        <input type="hidden" name="yearLevel" value="<%= y %>">
                                        <input type="text" name="moduleName" placeholder="Nouveau module..." required 
                                               style="flex-grow: 1; border: 1px solid #eee; padding: 8px 10px; border-radius: 8px; outline: none; font-size: 0.75rem; background: white;">
                                        <button type="submit" class="btn-wow" style="width: auto; padding: 8px 12px; font-size: 0.75rem; border-radius: 8px;">+</button>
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

        function editModule(id, currentName) {
            Swal.fire({
                title: 'Modifier le module',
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
                    form.innerHTML = '<input type="hidden" name="action" value="updateModule">' +
                                     '<input type="hidden" name="id" value="' + id + '">' +
                                     '<input type="hidden" name="moduleName" value="' + result.value + '">';
                    document.body.appendChild(form);
                    form.submit();
                }
            });
        }
    </script>
</body>
</html>
