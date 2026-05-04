<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.db.DBConnection, java.sql.*"%>
<%
    Student s = (Student) session.getAttribute("student");
    if(s == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mon Profil | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <%@include file="student-sidebar.jsp" %>
    
    <div class="main-wrapper">
        <header class="header">
            <div class="logo-text">Mon <span>Profil.</span></div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Bonjour, <%= s.getFirstName() %> !</div>
                    <div style="color: #666; font-size: 0.8rem;"><%= java.time.LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("dd MMMM yyyy")) %></div>
                </div>
            </div>
        </header>

        <% if(request.getParameter("pwdUpdated") != null) { %>
            <div style="background: #e8f8f5; color: #27ae60; padding: 15px; border-radius: 10px; margin-top: 2rem; font-weight: bold;">
                <i class="fas fa-check-circle"></i> Mot de passe mis à jour avec succès.
            </div>
        <% } %>

        <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 4rem; margin-top: 2rem;">
            
            <!-- Informations Personnelles (Read-only) -->
            <div>
                <div class="section-title">Informations Personnelles</div>
                <div class="card" style="padding: 2.5rem; border-radius: 35px;">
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
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Email</label>
                            <input type="text" value="<%= s.getEmail() != null ? s.getEmail() : "Non renseigné" %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Filière</label>
                            <input type="text" value="<%= s.getMajorName() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                        <div class="form-group" style="grid-column: 1 / -1;">
                            <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; letter-spacing: 1px;">Année d'étude</label>
                            <input type="text" value="<%= s.getYearLevel() %>" readonly style="width: 100%; border: none; border-bottom: 2px solid #eee; padding: 15px 0; outline: none; font-size: 1.1rem; color: #666; background: transparent; cursor: not-allowed;">
                        </div>
                    </div>
                </div>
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
