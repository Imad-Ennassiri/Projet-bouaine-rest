package com.studentpro.service;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Major;
import com.studentpro.model.Student;
import com.studentpro.model.Admin;
import com.studentpro.model.Teacher;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import javax.ws.rs.*;
import javax.ws.rs.core.MediaType;

@Path("/")
public class StudentService {

    public StudentService() {
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.execute("ALTER TABLE modules ADD COLUMN year_level VARCHAR(50) DEFAULT '1ère année'");
        } catch (Exception e) {
            // La colonne existe probablement déjà, on ignore l'erreur
        }
    }

    @GET
    @Path("/students")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> getAllStudents() {
        List<Student> students = new ArrayList<>();
        String query = "SELECT s.*, m.name as major_name, c.name as class_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id ORDER BY s.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Student s = mapResultSetToStudent(rs);
                s.setMajorName(rs.getString("major_name"));
                s.setAverage(rs.getDouble("average"));
                students.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }

    @GET
    @Path("/students/search")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> searchStudents(@QueryParam("query") String keyword) {
        List<Student> students = new ArrayList<>();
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
                    s.setMajorName(rs.getString("major_name"));
                    s.setAverage(rs.getDouble("average"));
                    students.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }

    @GET
    @Path("/majors")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Major> getAllMajors() {
        List<Major> majors = new ArrayList<>();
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

    @POST
    @Path("/majors")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addMajor(@QueryParam("name") String name) {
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

    @POST
    @Path("/modules")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addModule(@QueryParam("name") String name, @QueryParam("majorId") int majorId, @QueryParam("yearLevel") String yearLevel, @QueryParam("teacherId") int teacherId) {
        String query = "INSERT INTO modules (name, major_id, year_level, teacher_id) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            stmt.setInt(2, majorId);
            stmt.setString(3, yearLevel);
            if (teacherId > 0) {
                stmt.setInt(4, teacherId);
            } else {
                stmt.setNull(4, java.sql.Types.INTEGER);
            }
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @DELETE
    @Path("/majors/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteMajor(@PathParam("id") int id) {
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

    @DELETE
    @Path("/modules/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteModule(@PathParam("id") int id) {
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

    @PUT
    @Path("/majors/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateMajor(@PathParam("id") int id, @QueryParam("name") String name) {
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

    @PUT
    @Path("/modules/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateModule(@PathParam("id") int id, @QueryParam("name") String name, @QueryParam("teacherId") int teacherId) {
        String query = "UPDATE modules SET name = ?, teacher_id = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            if (teacherId > 0) {
                stmt.setInt(2, teacherId);
            } else {
                stmt.setNull(2, java.sql.Types.INTEGER);
            }
            stmt.setInt(3, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @POST
    @Path("/students")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addStudent(Student s) {
        checkDuplicates(s.getCin(), s.getEmail(), -1);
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
            if (s.getClassId() > 0) {
                stmt.setInt(15, s.getClassId());
            } else {
                stmt.setNull(15, java.sql.Types.INTEGER);
            }
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @PUT
    @Path("/students/{id}")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateStudent(@PathParam("id") int id, Student s) {
        s.setId(id);
        checkDuplicates(s.getCin(), s.getEmail(), s.getId());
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
            if (s.getClassId() > 0) {
                stmt.setInt(15, s.getClassId());
            } else {
                stmt.setNull(15, java.sql.Types.INTEGER);
            }
            stmt.setInt(16, s.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @GET
    @Path("/students/check-duplicate")
    @Produces(MediaType.TEXT_PLAIN)
    public String isDuplicate(@QueryParam("cin") String cin, @QueryParam("email") String email, @QueryParam("excludeId") int excludeId) {
        try (Connection conn = DBConnection.getConnection()) {
            // Vérifier le CIN
            String cinQuery = "SELECT id FROM students WHERE cin = ? AND id != ?";
            try (PreparedStatement stmt = conn.prepareStatement(cinQuery)) {
                stmt.setString(1, cin);
                stmt.setInt(2, excludeId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) return "CIN";
                }
            }
            // Vérifier l'Email
            String emailQuery = "SELECT id FROM students WHERE email = ? AND id != ?";
            try (PreparedStatement stmt = conn.prepareStatement(emailQuery)) {
                stmt.setString(1, email);
                stmt.setInt(2, excludeId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) return "EMAIL";
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "NONE";
    }

    private void checkDuplicates(String cin, String email, int excludeId) {
        String result = isDuplicate(cin, email, excludeId);
        if ("CIN".equals(result)) throw new RuntimeException("CIN_EXISTS");
        if ("EMAIL".equals(result)) throw new RuntimeException("EMAIL_EXISTS");
    }

    @POST
    @Path("/students/{id}/payment")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addPayment(@PathParam("id") int id, @QueryParam("amount") double amount) {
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

    @DELETE
    @Path("/students/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteStudent(@PathParam("id") int id) {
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

    @GET
    @Path("/students/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public Student getStudentById(@PathParam("id") int id) {
        String query = "SELECT s.*, m.name as major_name, c.name as class_name FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id WHERE s.id = ?";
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

    @GET
    @Path("/fees/total")
    @Produces(MediaType.APPLICATION_JSON)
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

    @POST
    @Path("/login/student")
    @Produces(MediaType.APPLICATION_JSON)
    public Student studentLogin(@QueryParam("email") String email, @QueryParam("password") String password) {
        String query = "SELECT s.*, m.name as major_name, c.name as class_name FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id WHERE s.email = ? AND s.password = ?";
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

    @PUT
    @Path("/admin")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateAdmin(com.studentpro.model.Admin admin) {
        String query = "UPDATE admins SET full_name=?, email=?, password=?, photo_path=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, admin.getFullName());
            stmt.setString(2, admin.getEmail());
            stmt.setString(3, admin.getPassword());
            stmt.setString(4, admin.getPhotoPath());
            stmt.setInt(5, admin.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @POST
    @Path("/login/admin")
    @Produces(MediaType.APPLICATION_JSON)
    public com.studentpro.model.Admin adminLogin(@QueryParam("username") String username, @QueryParam("password") String password) {
        String query = "SELECT * FROM admins WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, username);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new com.studentpro.model.Admin(
                        rs.getInt("id"),
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("full_name"),
                        rs.getString("email"),
                        rs.getString("photo_path")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @POST
    @Path("/grades")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean saveGrade(@QueryParam("studentId") int studentId, @QueryParam("moduleId") int moduleId, @QueryParam("c1") double c1, @QueryParam("c2") double c2) {
        try (Connection conn = DBConnection.getConnection()) {
            String checkSql = "SELECT id FROM grades WHERE student_id = ? AND module_id = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setInt(1, studentId);
            checkStmt.setInt(2, moduleId);
            ResultSet rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                String updateSql = "UPDATE grades SET control1 = ?, control2 = ? WHERE student_id = ? AND module_id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setDouble(1, c1);
                updateStmt.setDouble(2, c2);
                updateStmt.setInt(3, studentId);
                updateStmt.setInt(4, moduleId);
                return updateStmt.executeUpdate() > 0;
            } else {
                String insertSql = "INSERT INTO grades (student_id, module_id, control1, control2) VALUES (?, ?, ?, ?)";
                PreparedStatement insertStmt = conn.prepareStatement(insertSql);
                insertStmt.setInt(1, studentId);
                insertStmt.setInt(2, moduleId);
                insertStmt.setDouble(3, c1);
                insertStmt.setDouble(4, c2);
                return insertStmt.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @DELETE
    @Path("/grades")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteGrade(@QueryParam("studentId") int studentId, @QueryParam("moduleId") int moduleId) {
        String query = "DELETE FROM grades WHERE student_id = ? AND module_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, studentId);
            stmt.setInt(2, moduleId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @PUT
    @Path("/students/{id}/profile")
    @Consumes(MediaType.APPLICATION_FORM_URLENCODED)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateStudentProfile(@PathParam("id") int id, @FormParam("email") String email, @FormParam("telephone") String telephone, @FormParam("address") String address) {
        String query = "UPDATE students SET email=?, telephone=?, address=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, telephone);
            stmt.setString(3, address);
            stmt.setInt(4, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @GET
    @Path("/absences/student/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public List<com.studentpro.model.Absence> getStudentAbsences(@PathParam("id") int studentId) {
        List<com.studentpro.model.Absence> absences = new ArrayList<>();
        String query = "SELECT a.*, m.name as module_name FROM absences a JOIN modules m ON a.module_id = m.id WHERE a.student_id = ? ORDER BY a.absence_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, studentId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    absences.add(new com.studentpro.model.Absence(
                        rs.getInt("id"),
                        rs.getInt("student_id"),
                        rs.getInt("module_id"),
                        rs.getString("module_name"),
                        rs.getDate("absence_date").toString(),
                        rs.getBoolean("justified")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return absences;
    }

    @POST
    @Path("/absences")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addAbsence(@QueryParam("studentId") int studentId, @QueryParam("moduleId") int moduleId, @QueryParam("date") String date, @QueryParam("justified") boolean justified) {
        String query = "INSERT INTO absences (student_id, module_id, absence_date, justified) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, studentId);
            stmt.setInt(2, moduleId);
            stmt.setDate(3, java.sql.Date.valueOf(date));
            stmt.setBoolean(4, justified);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @PUT
    @Path("/absences/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateAbsence(@PathParam("id") int id, @QueryParam("justified") boolean justified) {
        String query = "UPDATE absences SET justified = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setBoolean(1, justified);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @DELETE
    @Path("/absences/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteAbsence(@PathParam("id") int id) {
        String query = "DELETE FROM absences WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @POST
    @Path("/login/teacher")
    @Produces(MediaType.APPLICATION_JSON)
    public Teacher teacherLogin(@QueryParam("email") String email, @QueryParam("password") String password) {
        String query = "SELECT * FROM teachers WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Teacher(
                        rs.getInt("id"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("full_name"),
                        rs.getString("photo_path"),
                        rs.getString("specialty")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private Student mapResultSetToStudent(ResultSet rs) throws SQLException {
        Student s = new Student(
            rs.getInt("id"),
            rs.getString("cin"),
            rs.getString("first_name"),
            rs.getString("last_name"),
            rs.getString("email"),
            rs.getString("password"),
            rs.getInt("age"),
            rs.getString("address"),
            rs.getString("telephone"),
            rs.getString("birth_place"),
            rs.getString("year_level"),
            rs.getInt("major_id"),
            rs.getString("photo_path"),
            rs.getDouble("fees_paid"),
            rs.getDouble("total_fees")
        );
        try {
            s.setClassId(rs.getInt("class_id"));
        } catch (SQLException e) {}
        try {
            s.setClassName(rs.getString("class_name"));
        } catch (SQLException e) {}
        return s;
    }

    @GET
    @Path("/teachers")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Teacher> getAllTeachers() {
        List<Teacher> teachers = new ArrayList<>();
        String query = "SELECT * FROM teachers ORDER BY full_name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                teachers.add(new Teacher(
                        rs.getInt("id"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("full_name"),
                        rs.getString("photo_path"),
                        rs.getString("specialty")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return teachers;
    }

    @POST
    @Path("/teachers")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addTeacher(Teacher t) {
        String query = "INSERT INTO teachers (email, password, full_name, photo_path, specialty) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, t.getEmail());
            stmt.setString(2, t.getPassword());
            stmt.setString(3, t.getFullName());
            stmt.setString(4, t.getPhotoPath());
            stmt.setString(5, t.getSpecialty());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @PUT
    @Path("/teachers/{id}")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateTeacher(@PathParam("id") int id, Teacher t) {
        String query = "UPDATE teachers SET email = ?, full_name = ?, photo_path = ?, specialty = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, t.getEmail());
            stmt.setString(2, t.getFullName());
            stmt.setString(3, t.getPhotoPath());
            stmt.setString(4, t.getSpecialty());
            stmt.setInt(5, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @DELETE
    @Path("/teachers/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteTeacher(@PathParam("id") int id) {
        String query = "DELETE FROM teachers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @GET
    @Path("/classes")
    @Produces(MediaType.APPLICATION_JSON)
    public List<com.studentpro.model.SchoolClass> getClasses(@QueryParam("majorId") int majorId, @QueryParam("yearLevel") String yearLevel) {
        List<com.studentpro.model.SchoolClass> list = new ArrayList<>();
        String query = "SELECT c.*, m.name as major_name FROM classes c JOIN majors m ON c.major_id = m.id WHERE 1=1";
        if (majorId > 0) {
            query += " AND c.major_id = " + majorId;
        }
        if (yearLevel != null && !yearLevel.trim().isEmpty()) {
            query += " AND c.year_level = ?";
        }
        query += " ORDER BY c.name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            int paramIndex = 1;
            if (yearLevel != null && !yearLevel.trim().isEmpty()) {
                stmt.setString(paramIndex++, yearLevel);
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(new com.studentpro.model.SchoolClass(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getInt("major_id"),
                        rs.getString("major_name"),
                        rs.getString("year_level")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @POST
    @Path("/classes")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean addClass(com.studentpro.model.SchoolClass c) {
        String query = "INSERT INTO classes (name, major_id, year_level) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, c.getName());
            stmt.setInt(2, c.getMajorId());
            stmt.setString(3, c.getYearLevel());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @PUT
    @Path("/classes/{id}")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public boolean updateClass(@PathParam("id") int id, com.studentpro.model.SchoolClass c) {
        String query = "UPDATE classes SET name = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, c.getName());
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @DELETE
    @Path("/classes/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean deleteClass(@PathParam("id") int id) {
        String query = "DELETE FROM classes WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @POST
    @Path("/students/{id}/class")
    @Produces(MediaType.APPLICATION_JSON)
    public boolean assignClass(@PathParam("id") int studentId, @QueryParam("classId") int classId) {
        String query = "UPDATE students SET class_id = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            if (classId > 0) {
                stmt.setInt(1, classId);
            } else {
                stmt.setNull(1, java.sql.Types.INTEGER);
            }
            stmt.setInt(2, studentId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @GET
    @Path("/students/by-class/{classId}")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> getStudentsByClass(@PathParam("classId") int classId) {
        List<Student> students = new ArrayList<>();
        String query = "SELECT s.*, m.name as major_name, c.name as class_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s LEFT JOIN majors m ON s.major_id = m.id LEFT JOIN classes c ON s.class_id = c.id " +
                       "WHERE s.class_id = ? ORDER BY s.last_name, s.first_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, classId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setMajorName(rs.getString("major_name"));
                    s.setAverage(rs.getDouble("average"));
                    students.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }

    @GET
    @Path("/students/unassigned")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> getUnassignedStudents(@QueryParam("majorId") int majorId, @QueryParam("yearLevel") String yearLevel) {
        List<Student> students = new ArrayList<>();
        String query = "SELECT s.*, m.name as major_name, " +
                       "(SELECT IFNULL(AVG((control1 + control2) / 2), 0) FROM grades g WHERE g.student_id = s.id) as average " +
                       "FROM students s LEFT JOIN majors m ON s.major_id = m.id " +
                       "WHERE s.class_id IS NULL AND s.major_id = ? AND s.year_level = ? ORDER BY s.last_name, s.first_name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, majorId);
            stmt.setString(2, yearLevel);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Student s = mapResultSetToStudent(rs);
                    s.setMajorName(rs.getString("major_name"));
                    s.setAverage(rs.getDouble("average"));
                    students.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return students;
    }
}
