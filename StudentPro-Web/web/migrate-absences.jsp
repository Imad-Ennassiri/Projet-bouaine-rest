<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, com.studentpro.db.DBConnection"%>
<!DOCTYPE html>
<html>
<head>
    <title>Migration Base de données</title>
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
        
        // 1. Ajouter la colonne telephone
        try {
            stmt.execute("ALTER TABLE students ADD COLUMN telephone VARCHAR(20) DEFAULT NULL");
            out.println("<li style='color:green'>Colonne 'telephone' ajoutée à la table 'students'.</li>");
        } catch (Exception e) {
            out.println("<li style='color:orange'>La colonne 'telephone' existe déjà (ou erreur mineure ignorée).</li>");
        }
        
        // 2. Créer la table absences
        String createAbsences = "CREATE TABLE IF NOT EXISTS absences ("
                + "id INT AUTO_INCREMENT PRIMARY KEY, "
                + "student_id INT NOT NULL, "
                + "module_id INT NOT NULL, "
                + "absence_date DATE NOT NULL, "
                + "justified BOOLEAN DEFAULT FALSE, "
                + "FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE, "
                + "FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE"
                + ")";
        stmt.execute(createAbsences);
        out.println("<li style='color:green'>Table 'absences' créée avec succès.</li>");
        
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
