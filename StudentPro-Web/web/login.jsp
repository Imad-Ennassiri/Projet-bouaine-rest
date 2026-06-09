<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Connexion | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script>
        function setRole(role) {
            document.getElementById('roleInput').value = role;
            document.getElementById('adminBtn').classList.toggle('active', role === 'admin');
            document.getElementById('studentBtn').classList.toggle('active', role === 'student');
            document.getElementById('teacherBtn').classList.toggle('active', role === 'teacher');
            
            // Changer le texte dynamiquement
            const title = document.getElementById('loginTitle');
            const desc = document.getElementById('loginDesc');
            const idLabel = document.getElementById('idLabel');
            
            if(role === 'admin') {
                title.innerText = "Espace Admin";
                desc.innerText = "Gestion du cercle privé.";
                idLabel.innerText = "Identifiant Admin";
            } else if(role === 'teacher') {
                title.innerText = "Espace Enseignant";
                desc.innerText = "Saisissez et gérez les notes de vos étudiants.";
                idLabel.innerText = "Email Enseignant";
            } else {
                title.innerText = "Portail Étudiant";
                desc.innerText = "Accédez à vos notes et résultats.";
                idLabel.innerText = "Email Étudiant";
            }
        }
    </script>
</head>
<body class="login-body">
    <div class="login-card">
        <div class="logo-text">The Student <span>Society.</span></div>
        
        <div class="role-selector">
            <button type="button" id="adminBtn" class="role-btn active" onclick="setRole('admin')">Administrateur</button>
            <button type="button" id="teacherBtn" class="role-btn" onclick="setRole('teacher')">Enseignant</button>
            <button type="button" id="studentBtn" class="role-btn" onclick="setRole('student')">Étudiant</button>
        </div>

        <h2 id="loginTitle" style="font-family: 'Playfair Display', serif; font-size: 2rem; margin-bottom: 0.5rem;">Espace Admin</h2>
        <p id="loginDesc" style="color: var(--text-muted); margin-bottom: 3rem; font-size: 0.9rem;">Gestion du cercle privé.</p>

        <% if(request.getAttribute("error") != null) { %>
            <div style="color: #e74c3c; font-size: 0.85rem; margin-bottom: 2rem; background: #fff1f0; padding: 1rem; border-radius: 15px;">
                <i class="fas fa-exclamation-circle" style="margin-right: 10px;"></i> <%= (String)request.getAttribute("error") %>
            </div>
        <% } %>

        <form action="login" method="POST">
            <input type="hidden" name="role" id="roleInput" value="admin">
            
            <div class="form-group">
                <label id="idLabel">Identifiant Admin</label>
                <input type="text" name="username" placeholder="votre-identifiant" required>
            </div>
            
            <div class="form-group" style="margin-bottom: 3rem;">
                <label>Mot de passe</label>
                <input type="password" name="password" placeholder="••••••••" required>
            </div>
            
            <button type="submit" class="btn-wow">Commencer la journée</button>
        </form>
        
        <div style="margin-top: 3rem; font-size: 0.7rem; color: #bbb; letter-spacing: 1px; text-transform: uppercase;">
            &copy; 2026 THE STUDENT SOCIETY
        </div>
    </div>
</body>
</html>
