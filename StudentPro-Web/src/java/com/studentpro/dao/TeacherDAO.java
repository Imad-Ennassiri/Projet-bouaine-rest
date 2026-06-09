package com.studentpro.dao;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Teacher;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO direct DB pour les enseignants.
 */
public class TeacherDAO {

    public List<Teacher> getAllTeachers() {
        List<Teacher> list = new ArrayList<Teacher>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "SELECT * FROM teachers ORDER BY full_name ASC");
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Teacher t = new Teacher();
                t.setId(rs.getInt("id"));
                t.setFullName(rs.getString("full_name"));
                t.setEmail(rs.getString("email"));
                t.setSpecialty(rs.getString("specialty"));
                try { t.setCin(rs.getString("cin")); } catch (Exception e) {}
                try { t.setTelephone(rs.getString("telephone")); } catch (Exception e) {}
                try { t.setAddress(rs.getString("address")); } catch (Exception e) {}
                try { t.setPhotoPath(rs.getString("photo_path")); } catch (Exception e) {}
                try { t.setBirthDate(rs.getString("birth_date")); } catch (Exception e) {}
                try { t.setBirthPlace(rs.getString("birth_place")); } catch (Exception e) {}
                list.add(t);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public Teacher getTeacherById(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("SELECT * FROM teachers WHERE id = ?")) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Teacher t = new Teacher();
                    t.setId(rs.getInt("id"));
                    t.setFullName(rs.getString("full_name"));
                    t.setEmail(rs.getString("email"));
                    t.setPassword(rs.getString("password"));
                    t.setSpecialty(rs.getString("specialty"));
                    try { t.setCin(rs.getString("cin")); } catch (Exception e) {}
                    try { t.setTelephone(rs.getString("telephone")); } catch (Exception e) {}
                    try { t.setAddress(rs.getString("address")); } catch (Exception e) {}
                    try { t.setPhotoPath(rs.getString("photo_path")); } catch (Exception e) {}
                    try { t.setBirthDate(rs.getString("birth_date")); } catch (Exception e) {}
                    try { t.setBirthPlace(rs.getString("birth_place")); } catch (Exception e) {}
                    return t;
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public boolean addTeacher(Teacher t) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "INSERT INTO teachers (email, password, full_name, photo_path, specialty, cin, telephone, address, birth_date, birth_place) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")) {
            stmt.setString(1, t.getEmail());
            stmt.setString(2, t.getPassword());
            stmt.setString(3, t.getFullName());
            stmt.setString(4, t.getPhotoPath());
            stmt.setString(5, t.getSpecialty());
            stmt.setString(6, t.getCin());
            stmt.setString(7, t.getTelephone());
            stmt.setString(8, t.getAddress());
            stmt.setString(9, t.getBirthDate());
            stmt.setString(10, t.getBirthPlace());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateTeacher(int id, Teacher t) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "UPDATE teachers SET email = ?, full_name = ?, photo_path = ?, specialty = ?, cin = ?, telephone = ?, address = ?, password = ?, birth_date = ?, birth_place = ? WHERE id = ?")) {
            stmt.setString(1, t.getEmail());
            stmt.setString(2, t.getFullName());
            stmt.setString(3, t.getPhotoPath());
            stmt.setString(4, t.getSpecialty());
            stmt.setString(5, t.getCin());
            stmt.setString(6, t.getTelephone());
            stmt.setString(7, t.getAddress());
            stmt.setString(8, t.getPassword());
            stmt.setString(9, t.getBirthDate());
            stmt.setString(10, t.getBirthPlace());
            stmt.setInt(11, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteTeacher(int id) {
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement s1 = conn.prepareStatement(
                     "UPDATE modules SET teacher_id = NULL WHERE teacher_id = ?")) {
                s1.setInt(1, id);
                s1.executeUpdate();
            }
            try (PreparedStatement s2 = conn.prepareStatement(
                     "DELETE FROM teachers WHERE id = ?")) {
                s2.setInt(1, id);
                return s2.executeUpdate() > 0;
            }
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }
}
