import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class UpdateDB3 {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/student_db?useSSL=false&serverTimezone=UTC";
        String user = "root";
        String pass = "";

        try (Connection conn = DriverManager.getConnection(url, user, pass);
             Statement stmt = conn.createStatement()) {

            System.out.println("Connecting to database...");
            
            try { stmt.execute("ALTER TABLE absences ADD COLUMN duration VARCHAR(50) DEFAULT '1h 30min'"); System.out.println("Added duration"); } catch(Exception e) {}

            System.out.println("SUCCESS!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
