package com.studentpro.service;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Major;
import com.studentpro.model.Student;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import javax.jws.WebMethod;
import javax.jws.WebService;
import javax.jws.WebParam;

@WebService(serviceName = "StudentService")
public class StudentService {

    public StudentService() {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.execute("ALTER TABLE modules ADD COLUMN year_level VARCHAR(50) DEFAULT '1ère année'");
        } catch (Exception e) {
            // La colonne existe probablement déjà, on ignore l'erreur
        }
    }

    @WebMethod(operationName = "getAllStudents")
    public List<Student> getAllStudents() {
        List<Student> students = new ArrayList<>();
        String query = "SELECT s.*, m.name as major_name FROM students s LEFT JOIN majors m ON s.major_id = m.id ORDER BY s.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Student s = mapResultSetToStudent(rs);
                s.setMajorName(rs.getString("major_name"));
                students.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }

    @WebMethod(operationName = "searchStudents")
    public List<Student> searchStudents(@WebParam(name = "query") String keyword) {
        List<Student> students = new ArrayList<>();
        String query = "SELECT s.*, m.name as major_name FROM students s LEFT JOIN majors m ON s.major_id = m.id " +
                       "WHERE s.first_name LIKE ? OR s.last_name LIKE ? OR s.cin LIKE ? OR m.name LIKE ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            String pattern = "%" + keyword + "%";
            stmt.setString(1, pattern);
            stmt.setString(2, pattern);
            stmt.setString(3, pattern);
            stmt.setString(4, pattern);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setMajorName(rs.getString("major_name"));
                    students.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }

    @WebMethod(operationName = "getAllMajors")
    public List<Major> getAllMajors() {
        List<Major> majors = new ArrayList<Major>();
        String query = "SELECT * FROM majors ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                majors.add(new Major(rs.getInt("id"), rs.getString("name")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return majors;
    }

    @WebMethod(operationName = "addMajor")
    public boolean addMajor(@WebParam(name = "name") String name) {
        String query = "INSERT INTO majors (name) VALUES (?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "addModule")
    public boolean addModule(@WebParam(name = "name") String name, @WebParam(name = "majorId") int majorId, @WebParam(name = "yearLevel") String yearLevel) {
        String query = "INSERT INTO modules (name, major_id, year_level) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            stmt.setInt(2, majorId);
            stmt.setString(3, yearLevel);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "deleteMajor")
    public boolean deleteMajor(@WebParam(name = "id") int id) {
        String query = "DELETE FROM majors WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "deleteModule")
    public boolean deleteModule(@WebParam(name = "id") int id) {
        String query = "DELETE FROM modules WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "updateMajor")
    public boolean updateMajor(@WebParam(name = "id") int id, @WebParam(name = "name") String name) {
        String query = "UPDATE majors SET name = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "updateModule")
    public boolean updateModule(@WebParam(name = "id") int id, @WebParam(name = "name") String name) {
        String query = "UPDATE modules SET name = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "addStudent")
    public boolean addStudent(@WebParam(name = "student") Student s) {
        String query = "INSERT INTO students (cin, first_name, last_name, email, password, age, address, birth_place, year_level, major_id, photo_path, fees_paid, total_fees) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, s.getCin());
            stmt.setString(2, s.getFirstName());
            stmt.setString(3, s.getLastName());
            stmt.setString(4, s.getEmail());
            stmt.setString(5, s.getPassword());
            stmt.setInt(6, s.getAge());
            stmt.setString(7, s.getAddress());
            stmt.setString(8, s.getBirthPlace());
            stmt.setString(9, s.getYearLevel());
            stmt.setInt(10, s.getMajorId());
            stmt.setString(11, s.getPhotoPath());
            stmt.setDouble(12, s.getFeesPaid());
            stmt.setDouble(13, s.getTotalFees());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "updateStudent")
    public boolean updateStudent(@WebParam(name = "student") Student s) {
        String query = "UPDATE students SET cin=?, first_name=?, last_name=?, email=?, password=?, age=?, address=?, birth_place=?, year_level=?, major_id=?, photo_path=?, fees_paid=?, total_fees=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, s.getCin());
            stmt.setString(2, s.getFirstName());
            stmt.setString(3, s.getLastName());
            stmt.setString(4, s.getEmail());
            stmt.setString(5, s.getPassword());
            stmt.setInt(6, s.getAge());
            stmt.setString(7, s.getAddress());
            stmt.setString(8, s.getBirthPlace());
            stmt.setString(9, s.getYearLevel());
            stmt.setInt(10, s.getMajorId());
            stmt.setString(11, s.getPhotoPath());
            stmt.setDouble(12, s.getFeesPaid());
            stmt.setDouble(13, s.getTotalFees());
            stmt.setInt(14, s.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "addPayment")
    public boolean addPayment(@WebParam(name = "studentId") int id, @WebParam(name = "amount") double amount) {
        String query = "UPDATE students SET fees_paid = fees_paid + ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setDouble(1, amount);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "deleteStudent")
    public boolean deleteStudent(@WebParam(name = "id") int id) {
        String query = "DELETE FROM students WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @WebMethod(operationName = "getStudentById")
    public Student getStudentById(@WebParam(name = "id") int id) {
        String query = "SELECT s.*, m.name as major_name FROM students s LEFT JOIN majors m ON s.major_id = m.id WHERE s.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setMajorName(rs.getString("major_name"));
                    return s;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @WebMethod(operationName = "getTotalFees")
    public double getTotalFees() {
        String query = "SELECT SUM(fees_paid) as total FROM students";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getDouble("total");
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    @WebMethod(operationName = "studentLogin")
    public Student studentLogin(@WebParam(name = "email") String email, @WebParam(name = "password") String password) {
        String query = "SELECT s.*, m.name as major_name FROM students s LEFT JOIN majors m ON s.major_id = m.id WHERE s.email = ? AND s.password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setMajorName(rs.getString("major_name"));
                    return s;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private Student mapResultSetToStudent(ResultSet rs) throws SQLException {
        return new Student(
            rs.getInt("id"),
            rs.getString("cin"),
            rs.getString("first_name"),
            rs.getString("last_name"),
            rs.getString("email"),
            rs.getString("password"),
            rs.getInt("age"),
            rs.getString("address"),
            rs.getString("birth_place"),
            rs.getString("year_level"),
            rs.getInt("major_id"),
            rs.getString("photo_path"),
            rs.getDouble("fees_paid"),
            rs.getDouble("total_fees")
        );
    }
}
