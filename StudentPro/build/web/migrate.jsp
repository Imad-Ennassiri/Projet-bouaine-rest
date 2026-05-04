<%@page import="java.sql.*"%>
<%@page import="com.studentpro.db.DBConnection"%>
<%
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement()) {
        stmt.execute("ALTER TABLE modules ADD COLUMN year_level VARCHAR(50) DEFAULT '1ère année'");
        out.println("Migration successful!");
    } catch (Exception e) {
        if(e.getMessage() != null && e.getMessage().contains("Duplicate column")) {
            out.println("Column already exists.");
        } else {
            out.println("Migration failed: " + e.getMessage());
        }
    }
%>
