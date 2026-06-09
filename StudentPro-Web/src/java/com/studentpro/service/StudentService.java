package com.studentpro.service;

import com.studentpro.model.Major;
import com.studentpro.model.Student;
import com.studentpro.model.Admin;
import com.studentpro.model.Teacher;
import java.util.List;
import javax.ws.rs.client.Client;
import javax.ws.rs.client.ClientBuilder;
import javax.ws.rs.client.Entity;
import javax.ws.rs.client.WebTarget;
import javax.ws.rs.core.GenericType;
import javax.ws.rs.core.MediaType;

public class StudentService {

    private static final String BASE_URL = "http://localhost:8080/StudentPro-WS/api";
    private final Client client;
    private final WebTarget target;

    public StudentService() {
        this.client = ClientBuilder.newClient();
        this.target = this.client.target(BASE_URL);
    }

    public List<Student> getAllStudents() {
        return target.path("/students")
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Student>>() {});
    }

    public List<Student> searchStudents(String query) {
        return target.path("/students/search")
                .queryParam("query", query)
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Student>>() {});
    }

    public List<Major> getAllMajors() {
        return target.path("/majors")
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Major>>() {});
    }

    public boolean addMajor(String name) {
        return target.path("/majors")
                .queryParam("name", name)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public boolean addModule(String name, int majorId, String yearLevel, int teacherId) {
        return target.path("/modules")
                .queryParam("name", name)
                .queryParam("majorId", majorId)
                .queryParam("yearLevel", yearLevel)
                .queryParam("teacherId", teacherId)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public boolean deleteMajor(int id) {
        return target.path("/majors/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public boolean deleteModule(int id) {
        return target.path("/modules/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public boolean updateMajor(int id, String name) {
        return target.path("/majors/" + id)
                .queryParam("name", name)
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.json(""), Boolean.class);
    }

    public boolean updateModule(int id, String name, int teacherId) {
        return target.path("/modules/" + id)
                .queryParam("name", name)
                .queryParam("teacherId", teacherId)
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.json(""), Boolean.class);
    }

    public boolean addStudent(Student s) {
        return target.path("/students")
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.entity(s, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean updateStudent(Student s) {
        return target.path("/students/" + s.getId())
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.entity(s, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean addPayment(int id, double amount) {
        return target.path("/students/" + id + "/payment")
                .queryParam("amount", amount)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public boolean deleteStudent(int id) {
        return target.path("/students/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public Student getStudentById(int id) {
        return target.path("/students/" + id)
                .request(MediaType.APPLICATION_JSON)
                .get(Student.class);
    }

    public double getTotalFees() {
        return target.path("/fees/total")
                .request(MediaType.APPLICATION_JSON)
                .get(Double.class);
    }

    public Student studentLogin(String email, String password) {
        return target.path("/login/student")
                .queryParam("email", email)
                .queryParam("password", password)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Student.class);
    }

    public Admin adminLogin(String username, String password) {
        return target.path("/login/admin")
                .queryParam("username", username)
                .queryParam("password", password)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Admin.class);
    }

    public boolean updateAdmin(Admin admin) {
        return target.path("/admin")
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.entity(admin, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean saveGrade(int studentId, int moduleId, double c1, double c2) {
        return target.path("/grades")
                .queryParam("studentId", studentId)
                .queryParam("moduleId", moduleId)
                .queryParam("c1", c1)
                .queryParam("c2", c2)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public String isDuplicate(String cin, String email, int excludeId) {
        return target.path("/students/check-duplicate")
                .queryParam("cin", cin)
                .queryParam("email", email)
                .queryParam("excludeId", excludeId)
                .request(MediaType.TEXT_PLAIN)
                .get(String.class);
    }

    public Teacher teacherLogin(String email, String password) {
        return target.path("/login/teacher")
                .queryParam("email", email)
                .queryParam("password", password)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Teacher.class);
    }

    public boolean deleteGrade(int studentId, int moduleId) {
        return target.path("/grades")
                .queryParam("studentId", studentId)
                .queryParam("moduleId", moduleId)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public boolean updateStudentProfile(int id, String email, String telephone, String address) {
        javax.ws.rs.core.Form form = new javax.ws.rs.core.Form();
        form.param("email", email);
        form.param("telephone", telephone);
        form.param("address", address);
        return target.path("/students/" + id + "/profile")
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.entity(form, MediaType.APPLICATION_FORM_URLENCODED), Boolean.class);
    }

    public List<com.studentpro.model.Absence> getStudentAbsences(int studentId) {
        return target.path("/absences/student/" + studentId)
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<com.studentpro.model.Absence>>() {});
    }

    public boolean addAbsence(int studentId, int moduleId, String date, boolean justified) {
        return target.path("/absences")
                .queryParam("studentId", studentId)
                .queryParam("moduleId", moduleId)
                .queryParam("date", date)
                .queryParam("justified", justified)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public boolean updateAbsence(int id, boolean justified) {
        return target.path("/absences/" + id)
                .queryParam("justified", justified)
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.json(""), Boolean.class);
    }

    public boolean deleteAbsence(int id) {
        return target.path("/absences/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public List<Teacher> getAllTeachers() {
        return target.path("/teachers")
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Teacher>>() {});
    }

    public boolean addTeacher(Teacher t) {
        return target.path("/teachers")
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.entity(t, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean updateTeacher(int id, Teacher t) {
        return target.path("/teachers/" + id)
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.entity(t, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean deleteTeacher(int id) {
        return target.path("/teachers/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public List<com.studentpro.model.SchoolClass> getClasses(int majorId, String yearLevel) {
        WebTarget t = target.path("/classes");
        if (majorId > 0) {
            t = t.queryParam("majorId", majorId);
        }
        if (yearLevel != null && !yearLevel.trim().isEmpty()) {
            t = t.queryParam("yearLevel", yearLevel);
        }
        return t.request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<com.studentpro.model.SchoolClass>>() {});
    }

    public boolean addClass(com.studentpro.model.SchoolClass c) {
        return target.path("/classes")
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.entity(c, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean updateClass(int id, com.studentpro.model.SchoolClass c) {
        return target.path("/classes/" + id)
                .request(MediaType.APPLICATION_JSON)
                .put(Entity.entity(c, MediaType.APPLICATION_JSON), Boolean.class);
    }

    public boolean deleteClass(int id) {
        return target.path("/classes/" + id)
                .request(MediaType.APPLICATION_JSON)
                .delete(Boolean.class);
    }

    public boolean assignClass(int studentId, int classId) {
        return target.path("/students/" + studentId + "/class")
                .queryParam("classId", classId)
                .request(MediaType.APPLICATION_JSON)
                .post(Entity.json(""), Boolean.class);
    }

    public List<Student> getStudentsByClass(int classId) {
        return target.path("/students/by-class/" + classId)
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Student>>() {});
    }

    public List<Student> getUnassignedStudents(int majorId, String yearLevel) {
        return target.path("/students/unassigned")
                .queryParam("majorId", majorId)
                .queryParam("yearLevel", yearLevel)
                .request(MediaType.APPLICATION_JSON)
                .get(new GenericType<List<Student>>() {});
    }
}
