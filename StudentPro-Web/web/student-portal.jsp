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
    <title>Mon Portail | The Student Society</title>
    <link rel="stylesheet" href="css/style.css?v=7">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <%@include file="student-sidebar.jsp" %>
    
    <div class="main-wrapper">
        <header class="page-header">
            <div>
                <div class="page-title">Espace <span>Étudiant.</span></div>
                <div class="page-subtitle">Bienvenue sur votre portail académique personnel</div>
            </div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Bonjour, <%= s.getFirstName() %> !</div>
                    <div style="color: var(--txt-muted); font-size: 0.8rem;">
                        <%= s.getMajorName() %> - <%= s.getYearLevel() %>
                        <% if (s.getClassName() != null && !s.getClassName().isEmpty()) { %>
                            - <span style="color: var(--sun-warm); font-weight: 800;"><%= s.getClassName() %></span>
                        <% } %>
                    </div>
                </div>
            </div>
        </header>

        <div class="stats-grid" style="margin-top: 2rem;">
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper <%= s.isPaymentComplete() ? "icon-green" : "icon-red" %>">
                    <i class="fas fa-wallet"></i>
                </div>
                <div class="stat-info">
                    <span class="value" style="font-size: 2rem;"><%= s.isPaymentComplete() ? "REGLÉ" : (int)s.getRemainingFees() + " DH" %></span>
                    <span class="label">Statut Paiement</span>
                </div>
            </div>
            
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper icon-blue">
                    <i class="fas fa-star"></i>
                </div>
                <%
                    double totalMoy = 0;
                    int count = 0;
                    Connection connStat = null;
                    PreparedStatement pstmtStat = null;
                    ResultSet rsStat = null;
                    try {
                        connStat = DBConnection.getConnection();
                        // Prendre en compte le year_level pour la moyenne si possible, sinon on prend tout
                        String sql = "SELECT (g.control1 + g.control2)/2 as moy FROM grades g JOIN modules m ON g.module_id = m.id WHERE g.student_id = ? AND m.year_level = ?";
                        pstmtStat = connStat.prepareStatement(sql);
                        pstmtStat.setInt(1, s.getId());
                        pstmtStat.setString(2, s.getYearLevel());
                        rsStat = pstmtStat.executeQuery();
                        while(rsStat.next()) {
                            totalMoy += rsStat.getDouble("moy");
                            count++;
                        }
                    } catch(Exception e) { e.printStackTrace(); }
                    finally {
                        if(rsStat != null) try { rsStat.close(); } catch(SQLException e) {}
                        if(pstmtStat != null) try { pstmtStat.close(); } catch(SQLException e) {}
                        if(connStat != null) try { connStat.close(); } catch(SQLException e) {}
                    }
                    double moyenneFinale = count > 0 ? totalMoy / count : 0;
                %>
                <div class="stat-info">
                    <span class="value"><%= String.format("%.2f", moyenneFinale) %></span>
                    <span class="label">Moyenne (<%= s.getYearLevel() %>)</span>
                </div>
            </div>

            <%
                java.util.List<com.studentpro.model.Absence> absences = new com.studentpro.dao.AbsenceDAO().getStudentAbsences(s.getId());
                int nonJustified = 0;
                for(com.studentpro.model.Absence a : absences) {
                    if(!a.isJustified()) nonJustified++;
                }
            %>
            <div class="stat-card-premium">
                <div class="stat-icon-wrapper <%= nonJustified > 3 ? "icon-red" : "icon-yellow" %>">
                    <i class="fas fa-calendar-times"></i>
                </div>
                <div class="stat-info">
                    <span class="value"><%= absences.size() %></span>
                    <span class="label">Absences (<%= nonJustified %> non justifiées)</span>
                </div>
            </div>
        </div>

        <div class="section-title" style="margin-top: 3rem;">Mes Notes - <%= s.getYearLevel() %></div>
        
        <div class="student-list" style="grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));">
            <%
                Connection connList = null;
                PreparedStatement pstmtList = null;
                ResultSet rsList = null;
                try {
                    connList = DBConnection.getConnection();
                    // On filtre par l'année de l'étudiant
                    String sql = "SELECT m.name, g.control1, g.control2 " +
                               "FROM modules m LEFT JOIN grades g ON m.id = g.module_id AND g.student_id = ? " +
                               "WHERE m.major_id = ? AND m.year_level = ?";
                    pstmtList = connList.prepareStatement(sql);
                    pstmtList.setInt(1, s.getId());
                    pstmtList.setInt(2, s.getMajorId());
                    pstmtList.setString(3, s.getYearLevel());
                    rsList = pstmtList.executeQuery();
                    
                    boolean hasModules = false;
                    while(rsList.next()) {
                        hasModules = true;
                        double c1 = rsList.getDouble("control1");
                        double c2 = rsList.getDouble("control2");
                        double moy = (c1 + c2) / 2;
            %>
            <div class="card" style="padding: 1.5rem; display: flex; flex-direction: column; gap: 15px;">
                <div style="width: 100%; border-bottom: 1px solid var(--border); padding-bottom: 10px;">
                    <div style="font-weight: 700; font-size: 1.1rem; color: var(--sun-warm);"><%= rsList.getString("name") %></div>
                </div>
                
                <div style="display: flex; justify-content: space-between; width: 100%;">
                    <div>
                        <div style="color: var(--txt-muted); font-size: 0.85rem; margin-bottom: 5px;">
                            Contrôle 1: <b style="color: var(--txt); font-size: 1rem;"><%= c1 %></b>
                        </div>
                        <div style="color: var(--txt-muted); font-size: 0.85rem;">
                            Contrôle 2: <b style="color: var(--txt); font-size: 1rem;"><%= c2 %></b>
                        </div>
                    </div>
                    
                    <div style="text-align: right; background: #fdfbf7; padding: 10px 15px; border-radius: 15px;">
                        <div style="font-size: 0.65rem; color: var(--txt-muted); text-transform: uppercase; margin-bottom: 2px; font-weight: 700;">Moyenne</div>
                        <div style="font-size: 1.4rem; font-weight: 900; color: <%= moy >= 10 ? "var(--green)" : "var(--red)" %>;">
                            <%= String.format("%.2f", moy) %>
                        </div>
                    </div>
                </div>
            </div>
            <%
                    }
                } catch(Exception e) { e.printStackTrace(); }
                finally {
                    if(rsList != null) try { rsList.close(); } catch(SQLException e) {}
                    if(pstmtList != null) try { pstmtList.close(); } catch(SQLException e) {}
                    if(connList != null) try { connList.close(); } catch(SQLException e) {}
                }
            %>
        </div>

        <div class="section-title" style="margin-top: 4rem;">Mes Absences</div>
        
        <% if(absences.isEmpty()) { %>
        <div style="grid-column: 1 / -1; text-align: center; padding: 3rem; color: #999; background: white; border-radius: 20px; border: 1px solid #f5f5f5;">
            <i class="fas fa-calendar-check" style="font-size: 3rem; margin-bottom: 15px; color: #eee;"></i>
            <p>Super ! Vous n'avez aucune absence enregistrée.</p>
        </div>
        <% } else { %>
        <div class="card" style="padding: 2rem;">
            <table class="premium-table">
                <thead>
                    <tr>
                        <th>Date</th>
                        <th>Module</th>
                        <th>Statut</th>
                    </tr>
                </thead>
                <tbody>
                    <% for(com.studentpro.model.Absence a : absences) { %>
                    <tr>
                        <td style="font-weight: 600;"><i class="fas fa-calendar-alt" style="color: var(--txt-muted); margin-right: 8px;"></i> <%= a.getDate() %></td>
                        <td><%= a.getModuleName() %></td>
                        <td>
                            <% if(a.isJustified()) { %>
                                <span class="badge badge-success"><i class="fas fa-check"></i> Justifiée</span>
                            <% } else { %>
                                <span class="badge badge-danger"><i class="fas fa-times"></i> Non justifiée</span>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>

    </div>
</body>
</html>
