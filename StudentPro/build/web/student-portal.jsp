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
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <%@include file="student-sidebar.jsp" %>
    
    <div class="main-wrapper">
        <header class="header">
            <div class="logo-text">Espace <span>Étudiant.</span></div>
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="text-align: right;">
                    <div class="name">Bonjour, <%= s.getFirstName() %> !</div>
                    <div style="color: #666; font-size: 0.8rem;"><%= java.time.LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("dd MMMM yyyy")) %></div>
                </div>
            </div>
        </header>

        <div class="stats-grid" style="margin-top: 2rem;">
            <div class="stat-widget" style="background: white;">
                <i class="fas fa-wallet" style="color: <%= s.isPaymentComplete() ? "#27ae60" : "#e74c3c" %>;"></i>
                <span class="stat-num" style="font-size: 1.8rem; color: <%= s.isPaymentComplete() ? "#27ae60" : "#e74c3c" %>;">
                    <%= s.isPaymentComplete() ? "REGLÉ" : (int)s.getRemainingFees() + " DH" %>
                </span>
                <span style="font-size: 0.7rem; color: #999; text-transform: uppercase;">Statut Paiement</span>
            </div>
            
            <div class="stat-widget" style="background: var(--accent-gradient); color: white;">
                <i class="fas fa-star" style="color: white;"></i>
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
                <span class="stat-num" style="color: white;"><%= String.format("%.2f", moyenneFinale) %></span>
                <span style="font-size: 0.7rem; color: rgba(255,255,255,0.8); text-transform: uppercase;">Moyenne de l'année (<%= s.getYearLevel() %>)</span>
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
            <div class="student-card" style="justify-content: space-between; flex-direction: column; align-items: flex-start; gap: 15px;">
                <div style="width: 100%; border-bottom: 1px solid #f5f5f5; padding-bottom: 10px;">
                    <div style="font-weight: 700; font-size: 1.1rem; color: var(--sun-warm);"><%= rsList.getString("name") %></div>
                </div>
                
                <div style="display: flex; justify-content: space-between; width: 100%;">
                    <div>
                        <div style="color: var(--text-muted); font-size: 0.85rem; margin-bottom: 5px;">
                            Contrôle 1: <b style="color: var(--text-main); font-size: 1rem;"><%= c1 %></b>
                        </div>
                        <div style="color: var(--text-muted); font-size: 0.85rem;">
                            Contrôle 2: <b style="color: var(--text-main); font-size: 1rem;"><%= c2 %></b>
                        </div>
                    </div>
                    
                    <div style="text-align: right; background: #fdfbf7; padding: 10px 15px; border-radius: 15px;">
                        <div style="font-size: 0.65rem; color: #999; text-transform: uppercase; margin-bottom: 2px; font-weight: 700;">Moyenne</div>
                        <div style="font-size: 1.4rem; font-weight: 900; color: <%= moy >= 10 ? "#27ae60" : "#e74c3c" %>;">
                            <%= String.format("%.2f", moy) %>
                        </div>
                    </div>
                </div>
            </div>
            <%
                    }
                    if(!hasModules) {
            %>
                        <div style="grid-column: 1 / -1; text-align: center; padding: 3rem; color: #999; background: white; border-radius: 20px;">
                            <i class="fas fa-book-open" style="font-size: 3rem; margin-bottom: 15px; color: #eee;"></i>
                            <p>Aucun module n'a encore été attribué à votre année d'étude.</p>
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
    </div>
</body>
</html>
