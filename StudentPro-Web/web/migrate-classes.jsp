<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, com.studentpro.db.DBConnection"%>
<!DOCTYPE html>
<html>
<head>
    <title>Migration DB: Classes & Groupes</title>
</head>
<body style="font-family: sans-serif; padding: 20px;">
    <h2>Exécution de la Migration pour la gestion des classes...</h2>
    <ul>
<%
    Connection conn = null;
    Statement stmt = null;
    try {
        conn = DBConnection.getConnection();
        stmt = conn.createStatement();
        
        // 1. Créer la table classes
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS classes (" +
                         "id INT AUTO_INCREMENT PRIMARY KEY," +
                         "name VARCHAR(100) NOT NULL," +
                         "major_id INT NOT NULL," +
                         "year_level VARCHAR(50) NOT NULL," +
                         "FOREIGN KEY (major_id) REFERENCES majors(id) ON DELETE CASCADE" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci");
            out.println("<li style='color:green'>Table 'classes' créée avec succès (ou existait déjà).</li>");
        } catch (Exception e) {
            out.println("<li style='color:red'>Erreur de création de la table 'classes': " + e.getMessage() + "</li>");
        }

        // 2. Ajouter la colonne class_id à students
        try {
            stmt.execute("ALTER TABLE students ADD COLUMN class_id INT DEFAULT NULL");
            out.println("<li style='color:green'>Colonne 'class_id' ajoutée à la table 'students'.</li>");
        } catch (Exception e) {
            out.println("<li style='color:orange'>La colonne 'class_id' existe déjà dans 'students'.</li>");
        }

        // 3. Ajouter la contrainte de clé étrangère
        try {
            stmt.execute("ALTER TABLE students ADD CONSTRAINT fk_student_class FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE SET NULL");
            out.println("<li style='color:green'>Contrainte de clé étrangère 'fk_student_class' ajoutée avec succès.</li>");
        } catch (Exception e) {
            out.println("<li style='color:orange'>La contrainte 'fk_student_class' existe déjà ou ne peut être ajoutée (" + e.getMessage() + ").</li>");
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
