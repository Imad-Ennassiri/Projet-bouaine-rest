<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="com.studentpro.model.Student, com.studentpro.model.Absence, com.studentpro.dao.StudentDAO, com.studentpro.dao.AbsenceDAO"%>
<%@page import="java.util.List, java.sql.*, com.studentpro.db.DBConnection"%>
<%
    if(session.getAttribute("teacher") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String idParam = request.getParameter("id");
    if(idParam == null || idParam.isEmpty()) {
        response.sendRedirect("teacher-portal.jsp");
        return;
    }
    int studentId = Integer.parseInt(idParam);
    StudentDAO studentDAO = new StudentDAO();
    AbsenceDAO absenceDAO = new AbsenceDAO();
    Student s = studentDAO.getStudentById(studentId);
    if(s == null) {
        response.sendRedirect("teacher-portal.jsp");
        return;
    }

    
    String successMsg = null;
    String errorMsg = null;
    
    // Handle POST: Add absence
    if("POST".equals(request.getMethod())) {
        String action = request.getParameter("action");
        if("add".equals(action)) {
            int moduleId = Integer.parseInt(request.getParameter("moduleId"));
            String date = request.getParameter("date");
            String duration = request.getParameter("duration") != null ? request.getParameter("duration") : "1h 30min";
            boolean justified = "true".equals(request.getParameter("justified"));
            boolean ok = absenceDAO.addAbsence(studentId, moduleId, date, justified, duration);
            successMsg = ok ? "Absence ajoutée avec succès." : null;
            errorMsg = ok ? null : "Erreur lors de l'ajout.";
        } else if("delete".equals(action)) {
            int absenceId = Integer.parseInt(request.getParameter("absenceId"));
            absenceDAO.deleteAbsence(absenceId);
            successMsg = "Absence supprimée.";
        } else if("justify".equals(action)) {
            int absenceId = Integer.parseInt(request.getParameter("absenceId"));
            absenceDAO.updateAbsence(absenceId, true);
            successMsg = "Absence justifiée.";
        } else if("unjustify".equals(action)) {
            int absenceId = Integer.parseInt(request.getParameter("absenceId"));
            absenceDAO.updateAbsence(absenceId, false);
            successMsg = "Absence marquée comme non justifiée.";
        }
    }
    
    List<Absence> absences = absenceDAO.getStudentAbsences(studentId);
    
    // Load modules for this student's major
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestion Absences | <%= s.getFirstName() %></title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .absence-card {
            background: white;
            border-radius: 20px;
            padding: 20px 25px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 12px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.05);
            border-left: 4px solid #eee;
            transition: all 0.2s;
        }
        .absence-card.justified {
            border-left-color: #27ae60;
            background: #f0fdf4;
        }
        .absence-card.unjustified {
            border-left-color: #e74c3c;
            background: #fff5f5;
        }
        .badge {
            padding: 5px 14px;
            border-radius: 50px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
        }
        .badge-green { background: #d4edda; color: #155724; }
        .badge-red { background: #f8d7da; color: #721c24; }
        .add-form {
            background: white;
            border-radius: 25px;
            padding: 2rem;
            box-shadow: var(--shadow-premium);
            margin-bottom: 3rem;
        }
        .action-btn {
            background: none;
            border: 1px solid #eee;
            border-radius: 10px;
            padding: 6px 14px;
            cursor: pointer;
            font-size: 0.8rem;
            font-weight: 600;
            transition: all 0.2s;
        }
        .action-btn:hover { opacity: 0.8; }
        .btn-delete { color: #e74c3c; border-color: #fdd; }
        .btn-justify { color: #27ae60; border-color: #c3e6cb; }
    </style>
</head>
<body>
    <jsp:include page="teacher-sidebar.jsp" />
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Gestion <span>Absences.</span></div>
                <div class="page-subtitle">Suivi d'assiduité pour <%= s.getFirstName() %></div>
            </div>
            <div>
                <a href="teacher-portal.jsp" class="btn btn-secondary"><i class="fas fa-arrow-left"></i> Retour</a>
            </div>
        </header>

        <!-- Student card -->
        <div class="student-card" style="margin-bottom: 3rem;">
            <img src="uploads/<%= s.getPhotoPath() %>" class="student-photo"
                 onerror="this.src='https://ui-avatars.com/api/?name=<%= s.getFirstName() %>+<%= s.getLastName() %>&background=e63946&color=fff&bold=true'">
            <div>
                <div class="name" style="font-size: 1.8rem;"><%= s.getFirstName() %> <%= s.getLastName() %></div>
                <span class="badge badge-info" style="margin-top: 5px;"><%= s.getMajorName() %></span>
            </div>
            <div style="margin-left: auto; text-align: right;">
                <div style="font-size: 2.5rem; font-weight: 900; color: <%= absences.size() > 5 ? "var(--red)" : "var(--txt)" %>;">
                    <%= absences.size() %>
                </div>
                <div style="font-size: 0.75rem; color: var(--txt-muted); text-transform: uppercase;">Absences totales</div>
            </div>
        </div>

        <% if(successMsg != null) { %>
        <div style="background:#e8f8f5;color:#27ae60;padding:15px;border-radius:12px;margin-bottom:2rem;font-weight:700;">
            <i class="fas fa-check-circle"></i> <%= successMsg %>
        </div>
        <% } %>
        <% if(errorMsg != null) { %>
        <div style="background:#fdf2f2;color:#e74c3c;padding:15px;border-radius:12px;margin-bottom:2rem;font-weight:700;">
            <i class="fas fa-exclamation-circle"></i> <%= errorMsg %>
        </div>
        <% } %>

        <!-- Add absence form -->
        <div class="form-section" style="margin-bottom: 3rem;">
            <div class="form-section-title"><i class="fas fa-plus"></i> Déclarer une Absence</div>
            <form action="teacher-manage-absences.jsp?id=<%= studentId %>" method="POST">
                <input type="hidden" name="action" value="add">
                <div class="form-grid" style="align-items: end;">
                    <div class="field">
                        <label>Module</label>
                        <select name="moduleId" required>
                            <%
                                Connection modConn = null;
                                PreparedStatement modStmt = null;
                                ResultSet modRs = null;
                                try {
                                    modConn = DBConnection.getConnection();
                                    String modSql = "SELECT id, name FROM modules WHERE major_id = ? AND year_level = ? ORDER BY name ASC";
                                    modStmt = modConn.prepareStatement(modSql);
                                    modStmt.setInt(1, s.getMajorId());
                                    modStmt.setString(2, s.getYearLevel());
                                    modRs = modStmt.executeQuery();
                                    while(modRs.next()) {
                            %>
                            <option value="<%= modRs.getInt("id") %>"><%= modRs.getString("name") %></option>
                            <% } } catch(Exception e) { e.printStackTrace(); } finally {
                                if(modRs != null) try{modRs.close();}catch(Exception e){}
                                if(modStmt != null) try{modStmt.close();}catch(Exception e){}
                                if(modConn != null) try{modConn.close();}catch(Exception e){}
                            } %>
                        </select>
                    </div>
                    <div class="field">
                        <label>Date</label>
                        <input type="date" name="date" required value="<%= java.time.LocalDate.now() %>">
                    </div>
                    <div class="field">
                        <label>Durée</label>
                        <select name="duration">
                            <option value="1h 30min">1h 30min</option>
                            <option value="3h">3h</option>
                        </select>
                    </div>
                    <div class="field" style="display: flex; align-items: center; gap: 10px; height: 50px;">
                        <input type="checkbox" name="justified" value="true" id="justified" style="width:18px;height:18px;">
                        <label for="justified" style="margin:0;">Justifiée ?</label>
                    </div>
                    <div class="field">
                        <button type="submit" class="btn btn-primary" style="width:100%;"><i class="fas fa-plus"></i> Ajouter</button>
                    </div>
                </div>
            </form>
        </div>

        <!-- Absences list -->
        <div class="section-title">Historique des Absences</div>

        <% if(absences.isEmpty()) { %>
        <div style="text-align:center;padding:3rem;background:white;border-radius:20px;color:#999;">
            <i class="fas fa-calendar-check" style="font-size:3rem;color:#eee;margin-bottom:15px;display:block;"></i>
            Aucune absence enregistrée pour cet étudiant.
        </div>
        <% } else { %>
        <div>
            <% for(Absence a : absences) { %>
            <div class="absence-card <%= a.isJustified() ? "justified" : "unjustified" %>">
                <div style="display:flex;align-items:center;gap:20px;">
                    <div style="background:<%= a.isJustified() ? "#27ae60" : "#e74c3c" %>;color:white;width:45px;height:45px;border-radius:12px;display:flex;align-items:center;justify-content:center;">
                        <i class="fas fa-calendar-<%= a.isJustified() ? "check" : "times" %>"></i>
                    </div>
                    <div>
                        <div style="font-weight:700;font-size:1rem;"><%= a.getModuleName() %></div>
                        <div style="color:#999;font-size:0.85rem;margin-top:3px;">
                            <i class="fas fa-calendar" style="margin-right:5px;"></i><%= a.getDate() %> &nbsp;|&nbsp; 
                            <i class="fas fa-clock" style="margin-right:5px;"></i><%= a.getDuration() != null ? a.getDuration() : "1h 30min" %>
                        </div>
                    </div>
                </div>
                <div style="display:flex;align-items:center;gap:10px;">
                    <span class="badge <%= a.isJustified() ? "badge-green" : "badge-red" %>">
                        <%= a.isJustified() ? "Justifiée" : "Non justifiée" %>
                    </span>
                    <form action="teacher-manage-absences.jsp?id=<%= studentId %>" method="POST" style="display:inline;">
                        <input type="hidden" name="action" value="<%= a.isJustified() ? "unjustify" : "justify" %>">
                        <input type="hidden" name="absenceId" value="<%= a.getId() %>">
                        <button type="submit" class="action-btn btn-justify">
                            <i class="fas fa-<%= a.isJustified() ? "times" : "check" %>"></i>
                            <%= a.isJustified() ? "Annuler justif." : "Justifier" %>
                        </button>
                    </form>
                    <form action="teacher-manage-absences.jsp?id=<%= studentId %>" method="POST" style="display:inline;"
                          onsubmit="return confirm('Supprimer cette absence ?')">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="absenceId" value="<%= a.getId() %>">
                        <button type="submit" class="action-btn btn-delete">
                            <i class="fas fa-trash"></i> Supprimer
                        </button>
                    </form>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>
</body>
</html>
