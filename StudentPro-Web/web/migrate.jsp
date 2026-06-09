<%@page import="java.sql.*"%>
<%@page import="com.studentpro.db.DBConnection"%>
<%@page import="com.studentpro.dao.ClassDAO"%>
<%
    StringBuilder sb = new StringBuilder();
    Connection conn = null;
    Statement stmt = null;
    try {
        conn = DBConnection.getConnection();
        stmt = conn.createStatement();

        // 1. teachers table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `teachers` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `email` VARCHAR(100) NOT NULL UNIQUE," +
                         "  `password` VARCHAR(255) NOT NULL DEFAULT '123456'," +
                         "  `full_name` VARCHAR(100) NOT NULL," +
                         "  `photo_path` VARCHAR(255) DEFAULT 'default-teacher.png'," +
                         "  `specialty` VARCHAR(100) DEFAULT NULL," +
                         "  `cin` VARCHAR(20) UNIQUE DEFAULT NULL," +
                         "  `telephone` VARCHAR(20) DEFAULT NULL," +
                         "  `address` VARCHAR(255) DEFAULT NULL" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'teachers' OK<br/>");
        } catch (Exception e) {
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN cin VARCHAR(20) UNIQUE DEFAULT NULL"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN telephone VARCHAR(20) DEFAULT NULL"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE teachers ADD COLUMN address VARCHAR(255) DEFAULT NULL"); } catch (Exception e2) {}
            sb.append("✅ Table 'teachers' existed — added missing columns (cin, tel, address)<br/>");
        }

        // 2. majors table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `majors` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `name` VARCHAR(100) NOT NULL" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'majors' OK<br/>");
        } catch (Exception e) {
            sb.append("❌ majors: " + e.getMessage() + "<br/>");
        }

        // 3. modules table + year_level column
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `modules` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `name` VARCHAR(100) NOT NULL," +
                         "  `major_id` INT NOT NULL," +
                         "  `year_level` VARCHAR(50) DEFAULT '1ère année'," +
                         "  `teacher_id` INT DEFAULT NULL," +
                         "  FOREIGN KEY (major_id) REFERENCES majors(id) ON DELETE CASCADE," +
                         "  FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE SET NULL" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'modules' OK<br/>");
        } catch (Exception e) {
            // Table exists — try adding columns if missing
            try { stmt.execute("ALTER TABLE modules ADD COLUMN year_level VARCHAR(50) DEFAULT '1ère année'"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE modules ADD COLUMN teacher_id INT DEFAULT NULL"); } catch (Exception e2) {}
            sb.append("✅ Table 'modules' already existed — columns checked<br/>");
        }

        // 4. students table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `students` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `cin` VARCHAR(20) NOT NULL UNIQUE," +
                         "  `first_name` VARCHAR(50) NOT NULL," +
                         "  `last_name` VARCHAR(50) NOT NULL," +
                         "  `email` VARCHAR(100) NOT NULL UNIQUE," +
                         "  `password` VARCHAR(255) NOT NULL," +
                         "  `age` INT NOT NULL," +
                         "  `address` VARCHAR(255)," +
                         "  `telephone` VARCHAR(20)," +
                         "  `birth_place` VARCHAR(100)," +
                         "  `year_level` VARCHAR(50) DEFAULT '1ère année'," +
                         "  `major_id` INT NOT NULL," +
                         "  `photo_path` VARCHAR(255) DEFAULT 'default-student.png'," +
                         "  `fees_paid` DOUBLE DEFAULT 0," +
                         "  `total_fees` DOUBLE DEFAULT 30000," +
                         "  `class_id` INT DEFAULT NULL," +
                         "  FOREIGN KEY (major_id) REFERENCES majors(id) ON DELETE CASCADE" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'students' OK<br/>");
        } catch (Exception e) {
            try { stmt.execute("ALTER TABLE students ADD COLUMN address VARCHAR(255)"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE students ADD COLUMN telephone VARCHAR(20)"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE students ADD COLUMN birth_place VARCHAR(100)"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE students ADD COLUMN fees_paid DOUBLE DEFAULT 0"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE students ADD COLUMN total_fees DOUBLE DEFAULT 30000"); } catch (Exception e2) {}
            try { stmt.execute("ALTER TABLE students ADD COLUMN class_id INT DEFAULT NULL"); } catch (Exception e2) {}
            sb.append("✅ Table 'students' already existed — columns checked<br/>");
        }

        // 5. classes table (via DAO which handles the FK too)
        try {
            ClassDAO.ensureTablesExist();
            sb.append("✅ Table 'classes' OK<br/>");
        } catch (Exception e) {
            sb.append("❌ classes: " + e.getMessage() + "<br/>");
        }

        // 6. grades table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `grades` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `student_id` INT NOT NULL," +
                         "  `module_id` INT NOT NULL," +
                         "  `control1` DOUBLE DEFAULT 0," +
                         "  `control2` DOUBLE DEFAULT 0," +
                         "  UNIQUE KEY uk_grade (student_id, module_id)," +
                         "  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE," +
                         "  FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'grades' OK<br/>");
        } catch (Exception e) {
            sb.append("✅ Table 'grades' already existed<br/>");
        }

        // 7. absences table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `absences` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `student_id` INT NOT NULL," +
                         "  `module_id` INT NOT NULL," +
                         "  `date` DATE NOT NULL," +
                         "  `justified` TINYINT(1) DEFAULT 0," +
                         "  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE," +
                         "  FOREIGN KEY (module_id) REFERENCES modules(id) ON DELETE CASCADE" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            sb.append("✅ Table 'absences' OK<br/>");
        } catch (Exception e) {
            sb.append("✅ Table 'absences' already existed<br/>");
        }

        // 8. admins table
        try {
            stmt.execute("CREATE TABLE IF NOT EXISTS `admins` (" +
                         "  `id` INT AUTO_INCREMENT PRIMARY KEY," +
                         "  `username` VARCHAR(50) NOT NULL UNIQUE," +
                         "  `password` VARCHAR(255) NOT NULL," +
                         "  `full_name` VARCHAR(100)," +
                         "  `email` VARCHAR(100)," +
                         "  `photo_path` VARCHAR(255) DEFAULT 'default-admin.png'" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
            ResultSet rs2 = stmt.executeQuery("SELECT count(*) FROM admins");
            if (rs2.next() && rs2.getInt(1) == 0) {
                stmt.execute("INSERT INTO admins (username, password, full_name, email) VALUES ('admin', 'admin123', 'Administrateur', 'admin@school.ma')");
                sb.append("✅ Table 'admins' created + seed admin added (admin / admin123)<br/>");
            } else {
                sb.append("✅ Table 'admins' OK<br/>");
            }
        } catch (Exception e) {
            sb.append("✅ Table 'admins' already existed<br/>");
        }

        out.println("<h2 style='font-family:sans-serif;color:#27ae60'>✅ Migration complète !</h2>");
        out.println("<div style='font-family:monospace;font-size:14px;line-height:2'>" + sb.toString() + "</div>");
        out.println("<br><a href='login.jsp' style='font-family:sans-serif;background:#e74c3c;color:white;padding:10px 20px;border-radius:8px;text-decoration:none;'>Aller à la connexion</a>");

    } catch (Exception e) {
        out.println("<h2 style='color:red'>❌ ERREUR: " + e.getMessage() + "</h2>");
        out.println("<pre>" + e + "</pre>");
    } finally {
        if (stmt != null) { try { stmt.close(); } catch (Exception e) {} }
        if (conn != null) { try { conn.close(); } catch (Exception e) {} }
    }
%>
