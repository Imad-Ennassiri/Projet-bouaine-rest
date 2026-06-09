package com.studentpro.dao;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Major;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO direct DB pour les filières et modules.
 * Bypasse complètement le WS REST pour éviter les erreurs de déploiement.
 */
public class MajorDAO {

    // ==================== FILIÈRES ====================

    public List<Major> getAllMajors() {
        List<Major> list = new ArrayList<Major>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("SELECT * FROM majors ORDER BY name ASC");
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(new Major(rs.getInt("id"), rs.getString("name")));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public boolean addMajor(String name) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("INSERT INTO majors (name) VALUES (?)")) {
            stmt.setString(1, name);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateMajor(int id, String name) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("UPDATE majors SET name = ? WHERE id = ?")) {
            stmt.setString(1, name);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteMajor(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("DELETE FROM majors WHERE id = ?")) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    // ==================== MODULES ====================

    public boolean addModule(String name, int majorId, String yearLevel, int teacherId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "INSERT INTO modules (name, major_id, year_level, teacher_id) VALUES (?, ?, ?, ?)")) {
            stmt.setString(1, name);
            stmt.setInt(2, majorId);
            stmt.setString(3, yearLevel);
            if (teacherId > 0) stmt.setInt(4, teacherId);
            else stmt.setNull(4, Types.INTEGER);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateModule(int id, String name, int teacherId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(
                 "UPDATE modules SET name = ?, teacher_id = ? WHERE id = ?")) {
            stmt.setString(1, name);
            if (teacherId > 0) stmt.setInt(2, teacherId);
            else stmt.setNull(2, Types.INTEGER);
            stmt.setInt(3, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteModule(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement("DELETE FROM modules WHERE id = ?")) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }
}
