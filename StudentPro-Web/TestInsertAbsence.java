import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

public class TestInsertAbsence {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/student_db?useSSL=false&serverTimezone=UTC";
        String user = "root";
        String pass = "";

        // Get student 1 and module 1 just to test
        String q = "INSERT INTO absences (student_id, module_id, date, justified) VALUES (?, ?, ?, ?)";
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, 1); // Replace with a real student_id if possible
            stmt.setInt(2, 1); // Replace with a real module_id if possible
            stmt.setString(3, "28/05/2026");
            stmt.setBoolean(4, false);
            
            int rows = stmt.executeUpdate();
            System.out.println("Rows inserted: " + rows);
        } catch (Exception e) {
            System.out.println("ERROR OCCURRED:");
            e.printStackTrace();
        }
    }
}
