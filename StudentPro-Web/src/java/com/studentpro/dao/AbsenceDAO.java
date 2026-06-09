package com.studentpro.dao;

import com.studentpro.db.DBConnection;
import com.studentpro.model.Absence;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO direct DB pour les absences (remplace les appels REST via StudentService).
 */
public class AbsenceDAO {

    public List<Absence> getStudentAbsences(int studentId) {
        List<Absence> list = new ArrayList<Absence>();
        String q = "SELECT a.*, a.absence_date as date, m.name as module_name FROM absences a " +
                   "JOIN modules m ON a.module_id = m.id " +
                   "WHERE a.student_id = ? ORDER BY a.absence_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, studentId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Absence a = new Absence();
                    a.setId(rs.getInt("id"));
                    a.setStudentId(rs.getInt("student_id"));
                    a.setModuleId(rs.getInt("module_id"));
                    a.setModuleName(rs.getString("module_name"));
                    a.setDate(rs.getString("date"));
                    a.setJustified(rs.getBoolean("justified"));
                    a.setDuration(rs.getString("duration"));
                    list.add(a);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public boolean addAbsence(int studentId, int moduleId, String date, boolean justified, String duration) {
        String q = "INSERT INTO absences (student_id, module_id, absence_date, justified, duration) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, studentId);
            stmt.setInt(2, moduleId);
            stmt.setString(3, date);
            stmt.setBoolean(4, justified);
            stmt.setString(5, duration);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean updateAbsence(int absenceId, boolean justified) {
        String q = "UPDATE absences SET justified = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setBoolean(1, justified);
            stmt.setInt(2, absenceId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean deleteAbsence(int absenceId) {
        String q = "DELETE FROM absences WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(q)) {
            stmt.setInt(1, absenceId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }
}
