<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, com.studentpro.db.DBConnection"%>
<!DOCTYPE html>
<html>
<head>
    <title>Migration DB: Enseignants & Modules</title>
</head>
<body style="font-family: sans-serif; padding: 20px;">
    <h2>Exécution de la Migration...</h2>
    <ul>
<%
    Connection conn = null;
    Statement stmt = null;
    try {
        conn = DBConnection.getConnection();
        stmt = conn.createStatement();
        
        // Ajouter la colonne teacher_id
        try {
            stmt.execute("ALTER TABLE modules ADD COLUMN teacher_id INT DEFAULT NULL");
            out.println("<li style='color:green'>Colonne 'teacher_id' ajoutée à la table 'modules'.</li>");
        } catch (Exception e) {
            out.println("<li style='color:orange'>La colonne 'teacher_id' existe déjà.</li>");
        }

        // Ajouter la contrainte de clé étrangère
        try {
            stmt.execute("ALTER TABLE modules ADD CONSTRAINT fk_module_teacher FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE SET NULL");
            out.println("<li style='color:green'>Contrainte 'fk_module_teacher' ajoutée.</li>");
        } catch (Exception e) {
            out.println("<li style='color:orange'>Contrainte de clé étrangère déjà existante ou impossible à ajouter (" + e.getMessage() + ").</li>");
        }
        
    } catch (Exception e) {
        out.println("<li style='color:red'>Erreur fatale: " + e.getMessage() + "</li>");
        e.printStackTrace();
    } finally {
        if(stmt != null) try { stmt.close(); } catch(SQLException e) {}
        if(conn != null) try { conn.close(); } catch(SQLException e) {}
    }
%>
    </ul>
    <h3>✅ Terminé ! Vous pouvez retourner à l'application.</h3>
</body>
</html>
