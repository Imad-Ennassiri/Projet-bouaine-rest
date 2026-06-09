<%@page contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, com.studentpro.db.DBConnection"%>
<%
    Connection conn = null;
    Statement stmt = null;
    try {
        conn = DBConnection.getConnection();
        stmt = conn.createStatement();
        
        // Remove age column if it exists (from previous tests)
        try { stmt.execute("ALTER TABLE teachers DROP COLUMN age"); } catch(Exception e) {}
        
        // Add birth_date and birth_place
        try { stmt.execute("ALTER TABLE teachers ADD COLUMN birth_date VARCHAR(20) DEFAULT NULL"); } catch(Exception e) {}
        try { stmt.execute("ALTER TABLE teachers ADD COLUMN birth_place VARCHAR(100) DEFAULT NULL"); } catch(Exception e) {}
        
        // Add absences table
        stmt.execute("CREATE TABLE IF NOT EXISTS absences (" +
                     "id INT AUTO_INCREMENT PRIMARY KEY, " +
                     "student_id INT, " +
                     "module_id INT, " +
                     "date VARCHAR(20) NOT NULL, " +
                     "justified TINYINT(1) DEFAULT 0, " +
                     "FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE, " +
                     "FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE" +
                     ")");
                     
        out.println("SUCCESS");
    } catch (Exception e) {
        out.println("ERROR: " + e.getMessage());
        e.printStackTrace();
    } finally {
        if(stmt != null) try { stmt.close(); } catch(Exception e) {}
        if(conn != null) try { conn.close(); } catch(Exception e) {}
    }
%>
