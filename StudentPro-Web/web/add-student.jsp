<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student"%>
<%@page import="com.studentpro.model.Major"%>
<%@page import="com.studentpro.dao.MajorDAO"%>
<%@page import="java.util.List"%>
<%
    if(session.getAttribute("admin") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    MajorDAO majorDAO = new MajorDAO();
    Student student = (Student) request.getAttribute("student");
    List<Major> majors = majorDAO.getAllMajors();
    boolean isEdit = (student != null);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= isEdit ? "Modifier" : "Nouvel" %> Étudiant | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <%@include file="sidebar.jsp" %>

    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title"><%= isEdit ? "Modifier" : "Nouvel" %> <span>Étudiant.</span></div>
                <div class="page-subtitle">Remplissez les informations du dossier d'inscription</div>
            </div>
            <div>
                <a href="dashboard.jsp" class="btn btn-secondary"><i class="fas fa-times"></i> Annuler</a>
            </div>
        </header>        <div class="form-section">
            <div class="form-section-title"><i class="fas fa-user-edit"></i> Dossier d'Inscription</div>
            <form action="student" method="POST" enctype="multipart/form-data">
                <% if(isEdit) { %>
                    <input type="hidden" name="id" value="<%= student.getId() %>">
                    <input type="hidden" name="existingPhoto" value="<%= student.getPhotoPath() %>">
                <% } %>

                <div style="display: flex; gap: 4rem; align-items: flex-start; flex-wrap: wrap;">
                    <div style="text-align: center; width: 250px;">
                        <img src="<%= isEdit ? "uploads/" + student.getPhotoPath() : "https://ui-avatars.com/api/?name=New+Student&background=fdfbf7&color=f39c12" %>" 
                             style="width: 200px; height: 200px; border-radius: 40px; object-fit: cover; border: 1px solid var(--border); margin-bottom: 1.5rem; box-shadow: var(--sh-sm);" 
                             id="preview">
                        <br>
                        <label for="photo" class="action-link" style="cursor: pointer;">
                            <i class="fas fa-camera"></i> Charger Photo
                        </label>
                        <input type="file" name="photo" id="photo" style="display: none;" onchange="previewImage(this)">
                    </div>

                    <div style="flex-grow: 1;">
                        <div class="form-grid">
                            <div class="field">
                                <label>CIN (ID)</label>
                                <input type="text" name="cin" value="<%= isEdit ? student.getCin() : "" %>" required placeholder="BK123456">
                            </div>
                            <div class="field">
                                <label>Âge</label>
                                <input type="number" name="age" value="<%= isEdit ? student.getAge() : "" %>" required>
                            </div>

                            <div class="field">
                                <label>Prénom</label>
                                <input type="text" name="firstName" value="<%= isEdit ? student.getFirstName() : "" %>" required>
                            </div>
                            <div class="field">
                                <label>Nom</label>
                                <input type="text" name="lastName" value="<%= isEdit ? student.getLastName() : "" %>" required>
                            </div>

                            <div class="field">
                                <label>Lieu de Naissance</label>
                                <input type="text" name="birthPlace" value="<%= isEdit ? student.getBirthPlace() : "" %>" required placeholder="Casablanca">
                            </div>
                            <div class="field">
                                <label>Année Académique</label>
                                <select name="yearLevel" id="yearLevelSelect" required onchange="loadClasses()">
                                    <option value="1ère année" <%= isEdit && "1ère année".equals(student.getYearLevel()) ? "selected" : "" %>>1ère année</option>
                                    <option value="2ème année" <%= isEdit && "2ème année".equals(student.getYearLevel()) ? "selected" : "" %>>2ème année</option>
                                    <option value="3ème année" <%= isEdit && "3ème année".equals(student.getYearLevel()) ? "selected" : "" %>>3ème année</option>
                                    <option value="Master 1" <%= isEdit && "Master 1".equals(student.getYearLevel()) ? "selected" : "" %>>Master 1</option>
                                    <option value="Master 2" <%= isEdit && "Master 2".equals(student.getYearLevel()) ? "selected" : "" %>>Master 2</option>
                                </select>
                            </div>
                            <div class="field">
                                <label>Téléphone</label>
                                <input type="text" name="telephone" value="<%= isEdit && student.getTelephone() != null ? student.getTelephone() : "" %>" required placeholder="06XXXXXXXX">
                            </div>
                            <div class="field">
                                <label>Email</label>
                                <input type="email" name="email" value="<%= isEdit && student.getEmail() != null ? student.getEmail() : "" %>" required placeholder="etudiant@ecole.ma">
                            </div>
                            
                            <div class="field">
                                <label>Filière</label>
                                <select name="majorId" id="majorSelect" required onchange="loadClasses()">
                                    <option value="">-- Sélectionnez une filière --</option>
                                    <% for(Major m : majors) { %>
                                        <option value="<%= m.getId() %>" <%= isEdit && student.getMajorId() == m.getId() ? "selected" : "" %>><%= m.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="field">
                                <label>Classe / Groupe</label>
                                <select name="classId" id="classSelect">
                                    <option value="0">-- Sans classe --</option>
                                </select>
                            </div>

                            <div class="field">
                                <label>Frais Totaux (Scolarité)</label>
                                <input type="number" step="0.01" name="totalFees" value="<%= isEdit ? student.getTotalFees() : "30000" %>" required>
                            </div>
                            <div class="field">
                                <label>Montant déjà Payé (DH)</label>
                                <input type="number" step="0.01" name="feesPaid" value="<%= isEdit ? student.getFeesPaid() : "0" %>" required>
                            </div>
                        </div>

                        <div style="margin-top: 3rem;">
                            <button type="submit" class="btn btn-primary" style="padding: 15px 40px; font-size: 1.1rem; width: 100%;">
                                <i class="fas fa-save" style="margin-right: 10px;"></i> <%= isEdit ? "Mettre à jour le Dossier" : "Enregistrer le Dossier" %>
                            </button>
                        </div>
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

        // Dynamic Classes Selection
        const initialClassId = <%= isEdit ? student.getClassId() : -1 %>;
        
        async function loadClasses() {
            const majorId = document.getElementById('majorSelect').value;
            const yearLevel = document.getElementById('yearLevelSelect').value;
            const classSelect = document.getElementById('classSelect');
            
            if (!majorId || !yearLevel) return;
            
            try {
                const url = "class?action=listJson&majorId=" + encodeURIComponent(majorId) + 
                            "&yearLevel=" + encodeURIComponent(yearLevel);
                const response = await fetch(url);
                const classes = await response.json();
                
                // Clear choices
                classSelect.innerHTML = '<option value="">-- Sans classe --</option>';
                
                classes.forEach(c => {
                    const opt = document.createElement('option');
                    opt.value = c.id;
                    opt.innerText = c.name;
                    if (c.id === initialClassId) {
                        opt.selected = true;
                    }
                    classSelect.appendChild(opt);
                });
            } catch (error) {
                console.error("Erreur de chargement des classes", error);
            }
        }
        
        // Load classes on page load
        window.addEventListener('DOMContentLoaded', loadClasses);
    </script>
</body>
</html>
