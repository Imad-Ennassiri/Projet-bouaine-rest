import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class UpdateDB2 {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/student_db?useSSL=false&serverTimezone=UTC";
        String user = "root";
        String pass = "";

        try (Connection conn = DriverManager.getConnection(url, user, pass);
             Statement stmt = conn.createStatement()) {

            System.out.println("Connecting to database...");
            
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN cin VARCHAR(50) DEFAULT NULL"); System.out.println("Added cin"); } catch(Exception e) {}
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN telephone VARCHAR(20) DEFAULT NULL"); System.out.println("Added telephone"); } catch(Exception e) {}
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN address VARCHAR(255) DEFAULT NULL"); System.out.println("Added address"); } catch(Exception e) {}

            System.out.println("SUCCESS!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
