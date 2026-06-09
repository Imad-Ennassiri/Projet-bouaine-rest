package com.studentpro.dao;

import com.studentpro.db.DBConnection;
import com.studentpro.model.SchoolClass;
import com.studentpro.model.Student;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO direct DB pour les classes/groupes.
 * Auto-crée les tables si elles n'existent pas.
 */
public class ClassDAO {

    /**
     * Crée automatiquement la table 'classes' et la colonne 'class_id' dans students si elles n'existent pas.
     * Appeler une fois au démarrage.
     */
    public static void ensureTablesExist() {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {

            // 1. Créer la table classes
            stmt.execute("CREATE TABLE IF NOT EXISTS classes (" +
                         "id INT AUTO_INCREMENT PRIMARY KEY," +
                         "name VARCHAR(100) NOT NULL," +
                         "major_id INT NOT NULL," +
                         "year_level VARCHAR(50) NOT NULL," +
                         "FOREIGN KEY (major_id) REFERENCES majors(id) ON DELETE CASCADE" +
                         ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

            // 2. Ajouter class_id dans students si elle n'existe pas
            try {
                stmt.execute("ALTER TABLE students ADD COLUMN class_id INT DEFAULT NULL");
            } catch (Exception e) {
                // colonne existe déjà, on ignore
            }

            // 3. Ajouter la clé étrangère si elle n'existe pas
            try {
                stmt.execute("ALTER TABLE students ADD CONSTRAINT fk_student_class " +
                             "FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE SET NULL");
            } catch (Exception e) {
                // contrainte existe déjà, on ignore
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ==================== CLASSES ====================

    public List<SchoolClass> getAllClasses() {
        ensureTablesExist();
        List<SchoolClass> list = new ArrayList<SchoolClass>();
        String query = "SELECT c.*, m.name as major_name FROM classes c " +
                       "JOIN majors m ON c.major_id = m.id ORDER BY m.name ASC, c.year_level ASC, c.name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(new SchoolClass(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getInt("major_id"),
                    rs.getString("major_name"),
                    rs.getString("year_level")
                ));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<SchoolClass> getClasses(int majorId, String yearLevel) {
        ensureTablesExist();
        List<SchoolClass> list = new ArrayList<SchoolClass>();
        String query = "SELECT c.*, m.name as major_name FROM classes c " +
                       "JOIN majors m ON c.major_id = m.id WHERE 1=1";
        if (majorId > 0) query += " AND c.major_id = ?";
        if (yearLevel != null && !yearLevel.trim().isEmpty()) query += " AND c.year_level = ?";
        query += " ORDER BY c.name ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            int idx = 1;
            if (majorId > 0) stmt.setInt(idx++, majorId);
            if (yearLevel != null && !yearLevel.trim().isEmpty()) stmt.setString(idx++, yearLevel);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(new SchoolClass(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getInt("major_id"),
                        rs.getString("major_name"),
                        rs.getString("year_level")
                    ));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public boolean addClass(SchoolClass c) {
        ensureTablesExist();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "INSERT INTO classes (name, major_id, year_level) VALUES (?, ?, ?)")) {
            stmt.setString(1, c.getName());
            stmt.setInt(2, c.getMajorId());
            stmt.setString(3, c.getYearLevel());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateClass(int id, String name) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "UPDATE classes SET name = ? WHERE id = ?")) {
            stmt.setString(1, name);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteClass(int id) {
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement s1 = conn.prepareStatement(
                     "UPDATE students SET class_id = NULL WHERE class_id = ?")) {
                s1.setInt(1, id);
                s1.executeUpdate();
            }
            try (PreparedStatement s2 = conn.prepareStatement(
                     "DELETE FROM classes WHERE id = ?")) {
                s2.setInt(1, id);
                return s2.executeUpdate() > 0;
            }
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean assignClass(int studentId, int classId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "UPDATE students SET class_id = ? WHERE id = ?")) {
            if (classId > 0) stmt.setInt(1, classId);
            else stmt.setNull(1, Types.INTEGER);
            stmt.setInt(2, studentId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    // ==================== ÉTUDIANTS ====================

    public List<Student> getStudentsByClass(int classId) {
        List<Student> list = new ArrayList<Student>();
        String q = "SELECT s.*, m.name as major_name, c.name as class_name " +
                   "FROM students s " +
                   "LEFT JOIN majors m ON s.major_id = m.id " +
                   "LEFT JOIN classes c ON s.class_id = c.id " +
                   "WHERE s.class_id = ? ORDER BY s.last_name, s.first_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, classId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(mapStudent(rs));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Student> getUnassignedStudents(int majorId, String yearLevel) {
        List<Student> list = new ArrayList<Student>();
        String q = "SELECT s.*, m.name as major_name " +
                   "FROM students s LEFT JOIN majors m ON s.major_id = m.id " +
                   "WHERE s.class_id IS NULL AND s.major_id = ? AND s.year_level = ? " +
                   "ORDER BY s.last_name, s.first_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, majorId);
            stmt.setString(2, yearLevel);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(mapStudent(rs));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    /** Retourne un JSON de classes pour l'appel AJAX dans add-student.jsp */
    public String getClassesAsJson(int majorId, String yearLevel) {
        List<SchoolClass> classes = getClasses(majorId, yearLevel);
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < classes.size(); i++) {
            SchoolClass c = classes.get(i);
            json.append("{\"id\":").append(c.getId())
                .append(",\"name\":\"").append(c.getName().replace("\"", "\\\"")).append("\"}");
            if (i < classes.size() - 1) json.append(",");
        }
        json.append("]");
        return json.toString();
    }

    private Student mapStudent(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.setId(rs.getInt("id"));
        s.setCin(rs.getString("cin"));
        s.setFirstName(rs.getString("first_name"));
        s.setLastName(rs.getString("last_name"));
        s.setEmail(rs.getString("email"));
        s.setAge(rs.getInt("age"));
        try { s.setAddress(rs.getString("address")); } catch (Exception e) {}
        try { s.setTelephone(rs.getString("telephone")); } catch (Exception e) {}
        try { s.setBirthPlace(rs.getString("birth_place")); } catch (Exception e) {}
        s.setYearLevel(rs.getString("year_level"));
        s.setMajorId(rs.getInt("major_id"));
        try { s.setMajorName(rs.getString("major_name")); } catch (Exception e) {}
        try { s.setTotalFees(rs.getDouble("total_fees")); } catch (Exception e) {}
        try { s.setFeesPaid(rs.getDouble("fees_paid")); } catch (Exception e) {}
        try { s.setClassId(rs.getInt("class_id")); } catch (Exception e) {}
        try { s.setClassName(rs.getString("class_name")); } catch (Exception e) {}
        try { s.setPhotoPath(rs.getString("photo_path")); } catch (Exception e) {}
        return s;
    }
}
