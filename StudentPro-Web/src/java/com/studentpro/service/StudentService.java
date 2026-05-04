package com.studentpro.service;

import com.studentpro.model.Major;
import com.studentpro.model.Student;
import com.studentpro.model.Admin;
import java.net.URL;
import java.util.List;
import javax.xml.namespace.QName;
import javax.xml.ws.Service;

/**
 * Cette classe agit comme un client SOAP pour communiquer avec le serveur StudentPro-WS.
 */
public class StudentService {

    private StudentServicePort port;

    public StudentService() {
        // Le port sera initialisé à la première demande
    }

    private void checkPort() {
        if (this.port == null) {
            try {
                URL url = new URL("http://localhost:8080/StudentPro-WS/StudentService?WSDL");
                QName qname = new QName("http://service.studentpro.com/", "StudentService");
                Service service = Service.create(url, qname);
                
                // On précise le nom du Port tel qu'il est écrit dans le WSDL
                QName portName = new QName("http://service.studentpro.com/", "StudentServicePort");
                this.port = service.getPort(portName, StudentServicePort.class);
            } catch (Exception e) {
                throw new RuntimeException("Erreur de connexion SOAP : " + e.getMessage(), e);
            }
        }
    }

    public List<Student> getAllStudents() { checkPort(); return port.getAllStudents(); }
    public List<Student> searchStudents(String query) { checkPort(); return port.searchStudents(query); }
    public List<Major> getAllMajors() { checkPort(); return port.getAllMajors(); }
    public boolean addMajor(String name) { checkPort(); return port.addMajor(name); }
    public boolean addModule(String name, int majorId, String yearLevel) { checkPort(); return port.addModule(name, majorId, yearLevel); }
    public boolean deleteMajor(int id) { checkPort(); return port.deleteMajor(id); }
    public boolean deleteModule(int id) { checkPort(); return port.deleteModule(id); }
    public boolean updateMajor(int id, String name) { checkPort(); return port.updateMajor(id, name); }
    public boolean updateModule(int id, String name) { checkPort(); return port.updateModule(id, name); }
    public boolean addStudent(Student s) { checkPort(); return port.addStudent(s); }
    public boolean updateStudent(Student s) { checkPort(); return port.updateStudent(s); }
    public boolean addPayment(int id, double amount) { checkPort(); return port.addPayment(id, amount); }
    public boolean deleteStudent(int id) { checkPort(); return port.deleteStudent(id); }
    public Student getStudentById(int id) { checkPort(); return port.getStudentById(id); }
    public double getTotalFees() { checkPort(); return port.getTotalFees(); }
    public Student studentLogin(String email, String password) { checkPort(); return port.studentLogin(email, password); }
    public Admin adminLogin(String user, String pass) { checkPort(); return port.adminLogin(user, pass); }
    public boolean updateAdmin(Admin admin) { checkPort(); return port.updateAdmin(admin); }
    public boolean saveGrade(int studentId, int moduleId, double c1, double c2) { checkPort(); return port.saveGrade(studentId, moduleId, c1, c2); }
    public String isDuplicate(String cin, String email, int excludeId) { checkPort(); return port.isDuplicate(cin, email, excludeId); }
}
