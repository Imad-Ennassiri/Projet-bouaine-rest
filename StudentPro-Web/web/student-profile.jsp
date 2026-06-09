<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.db.DBConnection, java.sql.*"%>
<%
    Student s = (Student) session.getAttribute("student");
    if(s == null) {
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
    <%@include file="student-sidebar.jsp" %>
    
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Mon <span>Profil.</span></div>
                <div class="page-subtitle">Gérez vos informations personnelles et paramètres de sécurité</div>
            </div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Bonjour, <%= s.getFirstName() %> !</div>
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
                <form action="student" method="POST" class="card" style="padding: 2.5rem; border-radius: 35px; display: block;">
                    <input type="hidden" name="action" value="updateProfile">
                    <input type="hidden" name="id" value="<%= s.getId() %>">
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem;">
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Nom</label>
                            <input type="text" value="<%= s.getLastName() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Prénom</label>
                            <input type="text" value="<%= s.getFirstName() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">CIN</label>
                            <input type="text" value="<%= s.getCin() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Filière</label>
                            <input type="text" value="<%= s.getMajorName() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Année Académique</label>
                            <input type="text" value="<%= s.getYearLevel() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Classe / Groupe</label>
                            <input type="text" value="<%= s.getClassName() != null && !s.getClassName().isEmpty() ? s.getClassName() : "Aucun groupe affecté" %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Email <span style="color:var(--sun-warm);">*</span></label>
                            <input type="email" name="email" value="<%= s.getEmail() != null ? s.getEmail() : "" %>" required style="width: 100%; border: none; border-bottom: 2px solid var(--sun-warm); padding: 15px 0; outline: none; font-size: 1.1rem; background: transparent; transition: all 0.3s;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Téléphone <span style="color:var(--sun-warm);">*</span></label>
                            <input type="text" name="telephone" value="<%= s.getTelephone() != null ? s.getTelephone() : "" %>" required style="width: 100%; border: none; border-bottom: 2px solid var(--sun-warm); padding: 15px 0; outline: none; font-size: 1.1rem; background: transparent; transition: all 0.3s;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Adresse <span style="color:var(--sun-warm);">*</span></label>
                            <input type="text" name="address" value="<%= s.getAddress() != null ? s.getAddress() : "" %>" required style="width: 100%; border: none; border-bottom: 2px solid var(--sun-warm); padding: 15px 0; outline: none; font-size: 1.1rem; background: transparent; transition: all 0.3s;">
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
                    <form action="student" method="POST" onsubmit="return validatePassword()">
                        <input type="hidden" name="action" value="updatePassword">
                        <input type="hidden" name="id" value="<%= s.getId() %>">
                        
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Nouveau Mot de Passe</label>
                            <input type="password" id="newPwd" name="newPassword" placeholder="••••••••" required 
                                   style="width: 100%; border: none; border-bottom: 2px solid #ddd; padding: 15px 0; outline: none; font-size: 1.1rem; background: transparent;">
                        </div>
                        
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Confirmer le Mot de Passe</label>
                            <input type="password" id="confirmPwd" placeholder="••••••••" required 
                                   style="width: 100%; border: none; border-bottom: 2px solid #ddd; padding: 15px 0; outline: none; font-size: 1.1rem; background: transparent;">
                        </div>
                        
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Modifier mon mot de passe</button>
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
