<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Admin"%>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if(admin == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mon Profil | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <%@include file="sidebar.jsp" %>

    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Mon <span>Profil.</span></div>
                <div class="page-subtitle">Gérez vos informations personnelles</div>
            </div>
        </header>

        <div class="section-title">
            Profil & Sécurité
        </div>

        <div class="card" style="max-width: 900px; border-radius: 40px; padding: 4rem;">
            <form action="profile" method="POST" enctype="multipart/form-data">
                <div style="display: flex; gap: 4rem; align-items: flex-start;">
                    <div style="text-align: center;">
                        <img src="uploads/<%= admin.getPhotoPath() %>" 
                             style="width: 200px; height: 200px; border-radius: 50%; object-fit: cover; border: 10px solid var(--bg-page); box-shadow: 0 20px 40px rgba(0,0,0,0.1); margin-bottom: 2rem;" 
                             id="preview" onerror="this.src='https://ui-avatars.com/api/?name=<%= admin.getFullName() %>&background=fcf3f3&color=8b0000'">
                        <br>
                        <label for="photo" style="cursor: pointer; font-size: 0.75rem; font-weight: 700; text-transform: uppercase; border-bottom: 2px solid var(--accent); padding-bottom: 3px;">
                            Changer l'avatar
                        </label>
                        <input type="file" name="photo" id="photo" style="display: none;" onchange="previewImage(this)">
                    </div>

                    <div style="flex-grow: 1;">
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="display: block; color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 10px;">Nom complet</label>
                            <input type="text" name="fullName" value="<%= admin.getFullName() %>" required 
                                   style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 10px 0; font-size: 1.1rem; outline: none;">
                        </div>
                        
                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="display: block; color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 10px;">Email Professionnel</label>
                            <input type="email" name="email" value="<%= admin.getEmail() %>" required 
                                   style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 10px 0; font-size: 1.1rem; outline: none;">
                        </div>

                        <div class="form-group" style="margin-bottom: 2rem;">
                            <label style="display: block; color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 10px;">Identifiant</label>
                            <input type="text" value="<%= admin.getUsername() %>" disabled 
                                   style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 10px 0; font-size: 1.1rem; color: #ccc; outline: none; background: transparent;">
                        </div>

                        <div class="form-group" style="margin-bottom: 3rem;">
                            <label style="display: block; color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 10px;">Mot de passe de sécurité</label>
                            <input type="password" name="password" placeholder="Laisser vide pour ne pas changer" 
                                   style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 10px 0; font-size: 1.1rem; outline: none;">
                        </div>

                        <button type="submit" class="btn-wow" style="width: 100%;">Enregistrer les modifications</button>
                    </div>
                </div>
            </form>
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
    </script>
</body>
</html>
