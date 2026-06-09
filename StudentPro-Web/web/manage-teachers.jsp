<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Teacher, com.studentpro.dao.TeacherDAO, java.util.List"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    TeacherDAO teacherDAO = new TeacherDAO();
    List<Teacher> teachers = teacherDAO.getAllTeachers();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion des Enseignants | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="sidebar.jsp" %>
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Gestion <span>Enseignants.</span></div>
                <div class="page-subtitle">Ajoutez ou modifiez les profils des professeurs</div>
            </div>
        </header>

        <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 4rem; margin-top: 2rem;">
            <!-- Formulaire d'ajout/modification -->
            <div>
                <div class="form-section">
                    <div class="form-section-title"><i class="fas fa-user-plus"></i> Ajouter un Enseignant</div>
                    <form action="teacher" method="POST" enctype="multipart/form-data" id="teacherForm">
                        <input type="hidden" name="action" value="add" id="formAction">
                        <input type="hidden" name="id" value="" id="teacherId">
                        <input type="hidden" name="existingPhoto" value="" id="existingPhoto">

                        <div style="text-align: center; margin-bottom: 2rem;">
                            <img src="https://ui-avatars.com/api/?name=New+Teacher&background=fdfbf7&color=f39c12" 
                                 style="width: 120px; height: 120px; border-radius: 30px; object-fit: cover; border: 1px solid var(--border); margin-bottom: 1rem; box-shadow: var(--sh-sm);" 
                                 id="preview">
                            <br>
                            <label for="photo" class="action-link" style="cursor: pointer;">
                                <i class="fas fa-camera"></i> Changer la Photo
                            </label>
                            <input type="file" name="photo" id="photo" style="display: none;" onchange="previewImage(this)">
                        </div>

                        <div class="form-grid">
                            <div class="field">
                                <label>Nom Complet</label>
                                <input type="text" name="fullName" id="fullName" required>
                            </div>
                            
                            <div class="field">
                                <label>Email (Login)</label>
                                <input type="email" name="email" id="email" required>
                            </div>
                            
                            <div class="field">
                                <label>Spécialité</label>
                                <input type="text" name="specialty" id="specialty" required>
                            </div>

                            <div class="field">
                                <label>CIN</label>
                                <input type="text" name="cin" id="cin">
                            </div>

                            <div class="field">
                                <label>Téléphone</label>
                                <input type="text" name="telephone" id="telephone">
                            </div>

                            <div class="field">
                                <label>Lieu de naissance</label>
                                <input type="text" name="birthPlace" id="birthPlace">
                            </div>

                            <div class="field" style="grid-column: 1 / -1;">
                                <label>Adresse</label>
                                <input type="text" name="address" id="address">
                            </div>

                            <div class="field" style="grid-column: 1 / -1;">
                                <label>Date de Naissance</label>
                                <input type="date" name="birthDate" id="birthDate">
                            </div>
                        </div>

                        <div style="display: flex; gap: 10px; margin-top: 2rem;">
                            <button type="submit" class="btn btn-primary" id="submitBtn" style="flex-grow: 1;">Créer le profil</button>
                            <button type="button" class="btn btn-secondary" id="cancelBtn" onclick="resetForm()" style="display: none;">
                                <i class="fas fa-times"></i>
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Liste des enseignants -->
            <div>
                <div class="section-title">Corps Professoral</div>
                <div class="student-list" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 20px;">
                    <% for(Teacher t : teachers) {
                        java.util.List<String> teacherModules = new java.util.ArrayList<String>();
                        java.sql.Connection tConn = null;
                        java.sql.PreparedStatement tStmt = null;
                        java.sql.ResultSet tRs = null;
                        try {
                            tConn = com.studentpro.db.DBConnection.getConnection();
                            tStmt = tConn.prepareStatement(
                                "SELECT m.name, maj.name as major_name FROM modules m " +
                                "JOIN majors maj ON m.major_id = maj.id " +
                                "WHERE m.teacher_id = ? ORDER BY maj.name, m.name"
                            );
                            tStmt.setInt(1, t.getId());
                            tRs = tStmt.executeQuery();
                            while(tRs.next()) teacherModules.add(tRs.getString("name") + " (" + tRs.getString("major_name") + ")");
                        } catch(Exception e) {}
                        finally {
                            if(tRs != null) try { tRs.close(); } catch(Exception e) {}
                            if(tStmt != null) try { tStmt.close(); } catch(Exception e) {}
                            if(tConn != null) try { tConn.close(); } catch(Exception e) {}
                        }
                    %>
                    <div class="teacher-card" style="background: white; border-radius: 24px; padding: 25px; box-shadow: 0 10px 30px rgba(0,0,0,0.03); border: 1px solid rgba(0,0,0,0.05); display: flex; flex-direction: column; position: relative; transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-5px)'; this.style.boxShadow='0 20px 40px rgba(0,0,0,0.06)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 10px 30px rgba(0,0,0,0.03)'">
                        <% String tNameEncoded = t.getFullName().replace(" ", "+"); %>
                        <!-- Top section: Avatar + Info -->
                        <div style="display: flex; gap: 15px; align-items: center; border-bottom: 1px dashed #eee; padding-bottom: 15px; margin-bottom: 15px;">
                            <img src="uploads/<%= t.getPhotoPath() %>" style="width: 70px; height: 70px; border-radius: 20px; object-fit: cover; box-shadow: 0 5px 15px rgba(0,0,0,0.08);"
                                 onerror="this.src='https://ui-avatars.com/api/?name=<%= tNameEncoded %>&background=fdfbf7&color=f39c12&bold=true'">
                            <div style="flex-grow: 1; text-align: left;">
                                <div style="font-weight: 800; font-size: 1.1rem; color: #2c3e50; line-height: 1.2;"><%= t.getFullName() %></div>
                                <div style="font-size: 0.75rem; color: #f39c12; font-weight: 800; text-transform: uppercase; margin-top: 4px; letter-spacing: 0.5px;"><%= t.getSpecialty() %></div>
                                <div style="font-size: 0.8rem; color: #7f8c8d; margin-top: 4px;"><i class="fas fa-envelope" style="opacity: 0.5; margin-right: 4px;"></i><%= t.getEmail() %></div>
                            </div>
                        </div>
                        
                        <!-- Middle section: Modules -->
                        <div style="flex-grow: 1; text-align: left;">
                            <div style="font-size: 0.7rem; font-weight: 800; color: #bdc3c7; text-transform: uppercase; margin-bottom: 8px;">Modules Enseignés</div>
                            <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                                <% if(teacherModules.isEmpty()) { %>
                                    <span style="font-size:0.8rem;color:#bdc3c7;font-style:italic;">Aucun module assigné pour le moment.</span>
                                <% } else { for(String mod : teacherModules) { %>
                                    <span style="background: #f8f9fa; color: #34495e; padding: 6px 12px; border-radius: 10px; font-size: 0.75rem; font-weight: 600; border: 1px solid #f1f2f6;">
                                        <%= mod %>
                                    </span>
                                <% }} %>
                            </div>
                        </div>
                        
                        <!-- Bottom section: Actions -->
                        <div style="display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; border-top: 1px solid #fafafa; padding-top: 15px;">
                            <a href="javascript:void(0)" onclick="editTeacher(<%= t.getId() %>, '<%= t.getFullName().replace("'", "\\'") %>', '<%= t.getEmail() %>', '<%= t.getSpecialty() != null ? t.getSpecialty().replace("'", "\\'") : "" %>', '<%= t.getPhotoPath() %>', '<%= t.getBirthDate() != null ? t.getBirthDate() : "" %>', '<%= t.getBirthPlace() != null ? t.getBirthPlace().replace("'", "\\'") : "" %>', '<%= t.getCin() != null ? t.getCin().replace("'", "\\'") : "" %>', '<%= t.getTelephone() != null ? t.getTelephone().replace("'", "\\'") : "" %>', '<%= t.getAddress() != null ? t.getAddress().replace("'", "\\'") : "" %>')"
                               style="background: #fff8e1; color: #f39c12; padding: 8px 16px; border-radius: 12px; font-size: 0.85rem; font-weight: 700; text-decoration: none; display: flex; align-items: center; gap: 5px; transition: 0.2s;" onmouseover="this.style.background='#fcf0c8'" onmouseout="this.style.background='#fff8e1'">
                                <i class="fas fa-edit"></i> Modifier
                            </a>
                            <a href="javascript:void(0)" onclick="confirmDelete('teacher?action=delete&id=<%= t.getId() %>')"
                               style="background: #fdf2f2; color: #e74c3c; padding: 8px 16px; border-radius: 12px; font-size: 0.85rem; font-weight: 700; text-decoration: none; display: flex; align-items: center; gap: 5px; transition: 0.2s;" onmouseover="this.style.background='#fadada'" onmouseout="this.style.background='#fdf2f2'">
                                <i class="fas fa-trash"></i> Supprimer
                            </a>
                        </div>
                    </div>
                    <% } %>
                    <% if(teachers.isEmpty()) { %>
                        <div class="empty-state" style="grid-column: 1 / -1;">
                            <i class="fas fa-chalkboard-teacher"></i>
                            <p>Aucun enseignant enregistré pour le moment.</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script>
        function previewImage(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function(e) {
                    document.getElementById('preview').src = e.target.result;
                }
                reader.readAsDataURL(input.files[0]);
            }
        }

        function editTeacher(id, fullName, email, specialty, photo, birthDate, birthPlace, cin, telephone, address) {
            document.getElementById('formAction').value = 'update';
            document.getElementById('teacherId').value = id;
            document.getElementById('fullName').value = fullName;
            document.getElementById('email').value = email;
            document.getElementById('specialty').value = specialty;
            document.getElementById('existingPhoto').value = photo;
            document.getElementById('birthDate').value = birthDate || '';
            document.getElementById('birthPlace').value = birthPlace || '';
            document.getElementById('cin').value = cin || '';
            document.getElementById('telephone').value = telephone || '';
            document.getElementById('address').value = address || '';
            
            document.getElementById('preview').src = 'uploads/' + photo;
            
            document.querySelector('.section-title').innerText = 'Modifier un Enseignant';
            document.getElementById('submitBtn').innerText = 'Enregistrer les modifs';
            document.getElementById('cancelBtn').style.display = 'block';
            
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        function resetForm() {
            document.getElementById('teacherForm').reset();
            document.getElementById('formAction').value = 'add';
            document.getElementById('teacherId').value = '';
            document.getElementById('existingPhoto').value = '';
            document.getElementById('birthDate').value = '';
            document.getElementById('birthPlace').value = '';
            document.getElementById('cin').value = '';
            document.getElementById('telephone').value = '';
            document.getElementById('address').value = '';
            document.getElementById('preview').src = 'https://ui-avatars.com/api/?name=New+Teacher&background=fcf3f3&color=8b0000';
            
            document.querySelector('.section-title').innerText = 'Ajouter un Enseignant';
            document.getElementById('submitBtn').innerText = 'Créer le profil';
            document.getElementById('cancelBtn').style.display = 'none';
        }

        function confirmDelete(url) {
            Swal.fire({
                title: 'Supprimer ce professeur ?',
                text: 'Cette action est irréversible et retirera ce professeur de tous ses modules.',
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
    </script>
</body>
</html>
