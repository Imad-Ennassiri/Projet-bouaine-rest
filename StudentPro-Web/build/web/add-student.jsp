<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%@page import="com.studentpro.model.Major"%>
<%@page import="com.studentpro.service.StudentService"%>
<%@page import="java.util.List"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    StudentService service = new StudentService();
    Student student = (Student) request.getAttribute("student");
    List<Major> majors = service.getAllMajors();
    boolean isEdit = (student != null);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= isEdit ? "Modifier" : "Nouvel" %> Étudiant | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <%@include file="sidebar.jsp" %>

    <div class="main-wrapper">
        <header class="header">
            <div class="logo-text">The Student <span>Society.</span></div>
            <a href="dashboard.jsp" style="text-decoration: none; color: #999; font-size: 0.85rem; font-weight: 700; text-transform: uppercase; padding: 10px 20px; border: 1px solid #eee; border-radius: 12px; transition: all 0.3s;" onmouseover="this.style.borderColor='#e74c3c'; this.style.color='#e74c3c'" onmouseout="this.style.borderColor='#eee'; this.style.color='#999'">Annuler</a>
        </header>

        <div class="section-title">
            Dossier d'Inscription
        </div>

        <div class="card" style="max-width: 1000px; border-radius: 40px; padding: 4rem;">
            <form action="student" method="POST" enctype="multipart/form-data">
                <% if(isEdit) { %>
                    <input type="hidden" name="id" value="<%= student.getId() %>">
                    <input type="hidden" name="existingPhoto" value="<%= student.getPhotoPath() %>">
                <% } %>

                <div style="display: flex; gap: 4rem; align-items: flex-start;">
                    <div style="text-align: center; width: 250px;">
                        <img src="<%= isEdit ? "uploads/" + student.getPhotoPath() : "https://ui-avatars.com/api/?name=New+Student&background=fcf3f3&color=8b0000" %>" 
                             style="width: 200px; height: 200px; border-radius: 40px; object-fit: cover; border: 1px solid #eee; margin-bottom: 1.5rem;" 
                             id="preview">
                        <br>
                        <label for="photo" style="cursor: pointer; font-size: 0.7rem; font-weight: 700; text-transform: uppercase; border-bottom: 2px solid var(--accent);">
                            Charger Photo
                        </label>
                        <input type="file" name="photo" id="photo" style="display: none;" onchange="previewImage(this)">
                    </div>

                    <div style="flex-grow: 1;">
                        <!-- Identité -->
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">CIN (ID)</label>
                                <input type="text" name="cin" value="<%= isEdit ? student.getCin() : "" %>" required placeholder="BK123456" style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Âge</label>
                                <input type="number" name="age" value="<%= isEdit ? student.getAge() : "" %>" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Prénom</label>
                                <input type="text" name="firstName" value="<%= isEdit ? student.getFirstName() : "" %>" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Nom</label>
                                <input type="text" name="lastName" value="<%= isEdit ? student.getLastName() : "" %>" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Lieu de Naissance</label>
                                <input type="text" name="birthPlace" value="<%= isEdit ? student.getBirthPlace() : "" %>" required placeholder="Casablanca" style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Année Académique</label>
                                <select name="yearLevel" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none; background: transparent;">
                                    <option value="1ère année" <%= isEdit && "1ère année".equals(student.getYearLevel()) ? "selected" : "" %>>1ère année</option>
                                    <option value="2ème année" <%= isEdit && "2ème année".equals(student.getYearLevel()) ? "selected" : "" %>>2ème année</option>
                                    <option value="3ème année" <%= isEdit && "3ème année".equals(student.getYearLevel()) ? "selected" : "" %>>3ème année</option>
                                    <option value="Master 1" <%= isEdit && "Master 1".equals(student.getYearLevel()) ? "selected" : "" %>>Master 1</option>
                                    <option value="Master 2" <%= isEdit && "Master 2".equals(student.getYearLevel()) ? "selected" : "" %>>Master 2</option>
                                </select>
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Adresse de Résidence</label>
                                <input type="text" name="address" value="<%= isEdit && student.getAddress() != null ? student.getAddress() : "" %>" required placeholder="Rue, Quartier, Ville" style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Email</label>
                                <input type="email" name="email" value="<%= isEdit && student.getEmail() != null ? student.getEmail() : "" %>" required placeholder="etudiant@ecole.ma" style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Filière</label>
                                <select name="majorId" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none; background: transparent;">
                                    <% for(Major m : majors) { %>
                                        <option value="<%= m.getId() %>" <%= isEdit && student.getMajorId() == m.getId() ? "selected" : "" %>><%= m.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Frais Totaux (Scolarité)</label>
                                <input type="number" step="0.01" name="totalFees" value="<%= isEdit ? student.getTotalFees() : "30000" %>" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 3rem;">
                            <div class="form-group">
                                <label style="color: #999; text-transform: uppercase; font-size: 0.7rem; margin-bottom: 5px; display: block;">Montant déjà Payé (DH)</label>
                                <input type="number" step="0.01" name="feesPaid" value="<%= isEdit ? student.getFeesPaid() : "0" %>" required style="border: none; border-bottom: 1px solid #eee; width: 100%; padding: 8px 0; font-size: 1rem; outline: none;">
                            </div>
                        </div>

                        <button type="submit" class="btn-wow" style="width: 100%; padding: 1.2rem;">Enregistrer le Dossier</button>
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

        // AJAX Validation for CIN and Email
        const cinInput = document.getElementsByName('cin')[0];
        const emailInput = document.getElementsByName('email')[0];
        const submitBtn = document.querySelector('button[type="submit"]');
        const excludeId = <%= isEdit ? student.getId() : -1 %>;

        async function checkDuplicate() {
            const cin = cinInput.value.trim();
            const email = emailInput.value.trim();
            
            // On ne vérifie que si les deux champs ont au moins 3 caractères
            if (cin.length < 3 && email.length < 3) return;

            try {
                const url = "student?action=checkDuplicate&cin=" + encodeURIComponent(cin) + 
                            "&email=" + encodeURIComponent(email) + 
                            "&excludeId=" + excludeId;
                const response = await fetch(url);
                const result = await response.text();

                // Nettoyer les anciens messages d'erreur
                document.querySelectorAll('.error-ajax').forEach(el => el.remove());
                cinInput.style.borderColor = '#eee';
                emailInput.style.borderColor = '#eee';

                if (result === 'CIN') {
                    showError(cinInput, 'Ce CIN est déjà utilisé par un autre étudiant');
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                } else if (result === 'EMAIL') {
                    showError(emailInput, 'Cet email est déjà utilisé par un autre étudiant');
                    submitBtn.disabled = true;
                    submitBtn.style.opacity = '0.5';
                } else {
                    submitBtn.disabled = false;
                    submitBtn.style.opacity = '1';
                }
            } catch (error) {
                console.error("Erreur de validation AJAX", error);
            }
        }

        function showError(input, msg) {
            input.style.borderColor = '#e74c3c';
            const error = document.createElement('div');
            error.className = 'error-ajax';
            error.style.color = '#e74c3c';
            error.style.fontSize = '0.7rem';
            error.style.fontWeight = '700';
            error.style.marginTop = '5px';
            error.style.textTransform = 'uppercase';
            error.innerText = msg;
            input.parentNode.appendChild(error);
        }

        cinInput.addEventListener('blur', checkDuplicate);
        emailInput.addEventListener('blur', checkDuplicate);
    </script>
</body>
</html>
