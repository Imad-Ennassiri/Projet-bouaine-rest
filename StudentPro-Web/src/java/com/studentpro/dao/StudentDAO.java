package com.studentpro.dao;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Student;
import com.studentpro.model.Admin;
import com.studentpro.model.Teacher;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class StudentDAO {

    private Student mapResultSetToStudent(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.setId(rs.getInt("id"));
        s.setCin(rs.getString("cin"));
        s.setFirstName(rs.getString("first_name"));
        s.setLastName(rs.getString("last_name"));
        s.setEmail(rs.getString("email"));
        s.setPassword(rs.getString("password"));
        s.setAge(rs.getInt("age"));
        try { s.setAddress(rs.getString("address")); } catch (Exception e) {}
        try { s.setTelephone(rs.getString("telephone")); } catch (Exception e) {}
        try { s.setBirthPlace(rs.getString("birth_place")); } catch (Exception e) {}
        s.setYearLevel(rs.getString("year_level"));
        s.setMajorId(rs.getInt("major_id"));
        try { s.setPhotoPath(rs.getString("photo_path")); } catch (Exception e) {}
        try { s.setFeesPaid(rs.getDouble("fees_paid")); } catch (Exception e) {}
        try { s.setTotalFees(rs.getDouble("total_fees")); } catch (Exception e) {}
        try { s.setClassId(rs.getInt("class_id")); } catch (Exception e) {}
        try { s.setClassName(rs.getString("class_name")); } catch (Exception e) {}
        try { s.setMajorName(rs.getString("major_name")); } catch (Exception e) {}
        return s;
    }

    public List<Student> getAllStudents() {
        List<Student> list = new ArrayList<Student>();
        String query = "SELECT s.*, m.name as major_name, c.name as class_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id ORDER BY s.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Student s = mapResultSetToStudent(rs);
                s.setAverage(rs.getDouble("average"));
                list.add(s);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Student> searchStudents(String keyword) {
        List<Student> list = new ArrayList<Student>();
        String query = "SELECT s.*, m.name as major_name, c.name as class_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id " +
                       "WHERE s.first_name LIKE ? OR s.last_name LIKE ? OR s.cin LIKE ? OR m.name LIKE ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            String pattern = "%" + (keyword != null ? keyword : "") + "%";
            stmt.setString(1, pattern);
            stmt.setString(2, pattern);
            stmt.setString(3, pattern);
            stmt.setString(4, pattern);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setAverage(rs.getDouble("average"));
                    list.add(s);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Student> getStudentsByTeacher(int teacherId) {
        List<Student> list = new ArrayList<Student>();
        // Get students who belong to a major AND year level where this teacher has at least one module
        String query = "SELECT DISTINCT s.*, maj.name as major_name, c.name as class_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s " +
                       "JOIN modules m ON s.major_id = m.major_id AND s.year_level = m.year_level " +
                       "LEFT JOIN majors maj ON s.major_id = maj.id " +
                       "LEFT JOIN classes c ON s.class_id = c.id " +
                       "WHERE m.teacher_id = ? ORDER BY s.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, teacherId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setAverage(rs.getDouble("average"));
                    list.add(s);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public Student getStudentById(int id) {
        String query = "SELECT s.*, m.name as major_name, c.name as class_name FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id WHERE s.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToStudent(rs);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public String isDuplicate(String cin, String email, int excludeId) {
        try (Connection conn = DBConnection.getConnection()) {
            String cinQuery = "SELECT id FROM students WHERE cin = ? AND id != ?";
            try (PreparedStatement stmt = conn.prepareStatement(cinQuery)) {
                stmt.setString(1, cin);
                stmt.setInt(2, excludeId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) return "CIN";
                }
            }
            String emailQuery = "SELECT id FROM students WHERE email = ? AND id != ?";
            try (PreparedStatement stmt = conn.prepareStatement(emailQuery)) {
                stmt.setString(1, email);
                stmt.setInt(2, excludeId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) return "EMAIL";
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return "NONE";
    }

    public boolean addStudent(Student s) {
        String query = "INSERT INTO students (cin, first_name, last_name, email, password, age, address, telephone, birth_place, year_level, major_id, photo_path, fees_paid, total_fees, class_id) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, s.getCin());
            stmt.setString(2, s.getFirstName());
            stmt.setString(3, s.getLastName());
            stmt.setString(4, s.getEmail());
            stmt.setString(5, s.getPassword());
            stmt.setInt(6, s.getAge());
            stmt.setString(7, s.getAddress());
            stmt.setString(8, s.getTelephone());
            stmt.setString(9, s.getBirthPlace());
            stmt.setString(10, s.getYearLevel());
            stmt.setInt(11, s.getMajorId());
            stmt.setString(12, s.getPhotoPath());
            stmt.setDouble(13, s.getFeesPaid());
            stmt.setDouble(14, s.getTotalFees());
            if (s.getClassId() > 0) stmt.setInt(15, s.getClassId());
            else stmt.setNull(15, java.sql.Types.INTEGER);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateStudent(Student s) {
        String query = "UPDATE students SET cin=?, first_name=?, last_name=?, email=?, password=?, age=?, address=?, telephone=?, birth_place=?, year_level=?, major_id=?, photo_path=?, fees_paid=?, total_fees=?, class_id=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, s.getCin());
            stmt.setString(2, s.getFirstName());
            stmt.setString(3, s.getLastName());
            stmt.setString(4, s.getEmail());
            stmt.setString(5, s.getPassword());
            stmt.setInt(6, s.getAge());
            stmt.setString(7, s.getAddress());
            stmt.setString(8, s.getTelephone());
            stmt.setString(9, s.getBirthPlace());
            stmt.setString(10, s.getYearLevel());
            stmt.setInt(11, s.getMajorId());
            stmt.setString(12, s.getPhotoPath());
            stmt.setDouble(13, s.getFeesPaid());
            stmt.setDouble(14, s.getTotalFees());
            if (s.getClassId() > 0) stmt.setInt(15, s.getClassId());
            else stmt.setNull(15, java.sql.Types.INTEGER);
            stmt.setInt(16, s.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteStudent(int id) {
        String query = "DELETE FROM students WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean addPayment(int id, double amount) {
        String query = "UPDATE students SET fees_paid = fees_paid + ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setDouble(1, amount);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public double getTotalFees() {
        String query = "SELECT SUM(fees_paid) as total FROM students";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getDouble("total");
        } catch (SQLException e) { e.printStackTrace(); }
        return 0.0;
    }

    public boolean updateStudentProfile(int id, String email, String telephone, String address) {
        String query = "UPDATE students SET email=?, telephone=?, address=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, telephone);
            stmt.setString(3, address);
            stmt.setInt(4, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    // ==================== AUTHENTICATIONS ====================

    public Student studentLogin(String email, String password) {
        String query = "SELECT s.*, m.name as major_name, c.name as class_name FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id WHERE s.email = ? AND s.password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToStudent(rs);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public Teacher teacherLogin(String email, String password) {
        String query = "SELECT * FROM teachers WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Teacher t = new Teacher();
                    t.setId(rs.getInt("id"));
                    t.setEmail(rs.getString("email"));
                    t.setPassword(rs.getString("password"));
                    t.setFullName(rs.getString("full_name"));
                    t.setSpecialty(rs.getString("specialty"));
                    try { t.setCin(rs.getString("cin")); } catch (Exception e) {}
                    try { t.setTelephone(rs.getString("telephone")); } catch (Exception e) {}
                    try { t.setAddress(rs.getString("address")); } catch (Exception e) {}
                    try { t.setPhotoPath(rs.getString("photo_path")); } catch (Exception e) {}
                    return t;
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public Admin adminLogin(String username, String password) {
        String query = "SELECT * FROM admins WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, username);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Admin(
                        rs.getInt("id"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("full_name"),
                        rs.getString("email"),
                        rs.getString("photo_path")
                    );
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public boolean updateAdmin(Admin admin) {
        String query = "UPDATE admins SET full_name=?, email=?, password=?, photo_path=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, admin.getFullName());
            stmt.setString(2, admin.getEmail());
            stmt.setString(3, admin.getPassword());
            stmt.setString(4, admin.getPhotoPath());
            stmt.setInt(5, admin.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }
}
