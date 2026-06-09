import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class UpdateDB {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/student_db?useSSL=false&serverTimezone=UTC";
        String user = "root";
        String pass = "";

        try (Connection conn = DriverManager.getConnection(url, user, pass);
             Statement stmt = conn.createStatement()) {

            System.out.println("Connecting to database...");
            
            try { stmt.execute("ALTER TABLE teachers DROP COLUMN age"); System.out.println("Dropped age column."); } catch(Exception e) {}
            try { stmt.execute("ALTER TABLE teachers DROP COLUMN birth_place"); System.out.println("Dropped old birth_place column."); } catch(Exception e) {}

            stmt.execute("ALTER TABLE teachers ADD COLUMN birth_date VARCHAR(20) DEFAULT NULL");
            System.out.println("Added birth_date column.");
            stmt.execute("ALTER TABLE teachers ADD COLUMN birth_place VARCHAR(100) DEFAULT NULL");
            System.out.println("Added birth_place column.");

            stmt.execute("CREATE TABLE IF NOT EXISTS absences (" +
                         "id INT AUTO_INCREMENT PRIMARY KEY, " +
                         "student_id INT, " +
                         "module_id INT, " +
                         "date VARCHAR(20) NOT NULL, " +
                         "justified TINYINT(1) DEFAULT 0, " +
                         "FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE, " +
                         "FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE" +
                         ")");
            System.out.println("Created absences table.");

            System.out.println("SUCCESS!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
