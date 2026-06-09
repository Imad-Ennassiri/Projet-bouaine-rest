<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Teacher, com.studentpro.db.DBConnection, java.sql.*"%>
<%
    Teacher currentTeacher = (Teacher) session.getAttribute("teacher");
    if(currentTeacher == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String profileUpdated = request.getParameter("profileUpdated");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mon Profil | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <jsp:include page="teacher-sidebar.jsp" />
    
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Mon <span>Profil.</span></div>
                <div class="page-subtitle">Gérez vos informations personnelles et paramètres de sécurité</div>
            </div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Bonjour, Professeur <%= currentTeacher.getFullName() %></div>
                    <div style="color: var(--txt-muted); font-size: 0.8rem;"><%= java.time.LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("dd MMMM yyyy")) %></div>
                </div>
            </div>
        </header>

        <% if(request.getParameter("pwdUpdated") != null) { %>
            <div style="background: #e8f8f5; color: #27ae60; padding: 15px; border-radius: 10px; margin-top: 2rem; font-weight: bold;">
                <i class="fas fa-check-circle"></i> Mot de passe mis à jour avec succès.
            </div>
        <% } %>
        <% if(profileUpdated != null) { %>
            <div style="background: #e8f8f5; color: #27ae60; padding: 15px; border-radius: 10px; margin-top: 2rem; font-weight: bold;">
                <i class="fas fa-check-circle"></i> Informations personnelles mises à jour.
            </div>
        <% } %>

        <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 4rem; margin-top: 2rem;">
            
            <!-- Informations Personnelles -->
            <div>
                <div class="section-title">Informations Personnelles</div>
                <form action="teacher" method="POST" class="card" style="padding: 2.5rem; border-radius: 35px; display: block;">
                    <input type="hidden" name="action" value="updateProfile">
                    <input type="hidden" name="id" value="<%= currentTeacher.getId() %>">
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem;">
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label>Nom Complet</label>
                            <input type="text" value="<%= currentTeacher.getFullName() %>" readonly style="opacity: 0.7; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label>CIN</label>
                            <input type="text" value="<%= currentTeacher.getCin() != null ? currentTeacher.getCin() : "Non spécifié" %>" readonly style="opacity: 0.7; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label>Spécialité</label>
                            <input type="text" value="<%= currentTeacher.getSpecialty() %>" readonly style="opacity: 0.7; cursor: not-allowed;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label>Email <span style="color:var(--red);">*</span></label>
                            <input type="email" name="email" value="<%= currentTeacher.getEmail() != null ? currentTeacher.getEmail() : "" %>" required>
                        </div>
                        <div class="form-group">
                            <label>Date de Naissance</label>
                            <input type="date" name="birthDate" value="<%= currentTeacher.getBirthDate() != null ? currentTeacher.getBirthDate() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Lieu de naissance</label>
                            <input type="text" name="birthPlace" value="<%= currentTeacher.getBirthPlace() != null ? currentTeacher.getBirthPlace() : "" %>">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label>Téléphone <span style="color:var(--red);">*</span></label>
                            <input type="text" name="telephone" value="<%= currentTeacher.getTelephone() != null ? currentTeacher.getTelephone() : "" %>" required>
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label>Adresse <span style="color:var(--red);">*</span></label>
                            <input type="text" name="address" value="<%= currentTeacher.getAddress() != null ? currentTeacher.getAddress() : "" %>" required>
                        </div>
                        <div style="grid-column: 1 / -1; margin-top: 1rem;">
                            <button type="submit" class="btn-wow" style="width: auto; padding: 15px 30px;"><i class="fas fa-save" style="margin-right: 8px;"></i> Enregistrer mes informations</button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Changement de Mot de Passe -->
            <div>
                <div class="section-title">Sécurité</div>
                <div class="card" style="padding: 2.5rem; border-radius: 35px; background: #fdfbf7; border: 1px solid #eee;">
                    <form action="teacher" method="POST" onsubmit="return validatePassword()">
                        <input type="hidden" name="action" value="updatePassword">
                        <input type="hidden" name="id" value="<%= currentTeacher.getId() %>">
                        
                        <div class="form-group">
                            <label>Nouveau Mot de Passe</label>
                            <input type="password" id="newPwd" name="newPassword" placeholder="••••••••" required>
                        </div>
                        
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label>Confirmer le Mot de Passe</label>
                            <input type="password" id="confirmPwd" placeholder="••••••••" required>
                        </div>
                        
                        <button type="submit" class="btn-wow" style="width: 100%;">Modifier mon mot de passe</button>
                    </form>
                </div>
            </div>

        </div>
    </div>

    <script>
        function validatePassword() {
            var pwd1 = document.getElementById("newPwd").value;
            var pwd2 = document.getElementById("confirmPwd").value;
            if(pwd1 !== pwd2) {
                Swal.fire({
                    title: 'Erreur',
                    text: 'Les mots de passe ne correspondent pas.',
                    icon: 'error',
                    confirmButtonColor: '#e74c3c'
                });
                return false;
            }
            return true;
        }
    </script>
</body>
</html>
