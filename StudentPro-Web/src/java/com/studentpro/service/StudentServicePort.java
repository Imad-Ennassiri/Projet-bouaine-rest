package com.studentpro.service;

import com.studentpro.model.Major;
import com.studentpro.model.Student;
import com.studentpro.model.Admin;
import java.util.List;
import javax.jws.WebMethod;
import javax.jws.WebParam;
import javax.jws.WebService;

@WebService(name = "StudentService", targetNamespace = "http://service.studentpro.com/")
public interface StudentServicePort {

    @WebMethod
    public List<Student> getAllStudents();

    @WebMethod
    public List<Student> searchStudents(@WebParam(name = "query") String keyword);

    @WebMethod
    public List<Major> getAllMajors();

    @WebMethod
    public boolean addMajor(@WebParam(name = "name") String name);

    @WebMethod
    public boolean addModule(@WebParam(name = "name") String name, @WebParam(name = "majorId") int majorId, @WebParam(name = "yearLevel") String yearLevel);

    @WebMethod
    public boolean deleteMajor(@WebParam(name = "id") int id);

    @WebMethod
    public boolean deleteModule(@WebParam(name = "id") int id);

    @WebMethod
    public boolean updateMajor(@WebParam(name = "id") int id, @WebParam(name = "name") String name);

    @WebMethod
    public boolean updateModule(@WebParam(name = "id") int id, @WebParam(name = "name") String name);

    @WebMethod
    public boolean addStudent(@WebParam(name = "student") Student s);

    @WebMethod
    public boolean updateStudent(@WebParam(name = "student") Student s);

    @WebMethod
    public boolean addPayment(@WebParam(name = "studentId") int id, @WebParam(name = "amount") double amount);

    @WebMethod
    public boolean deleteStudent(@WebParam(name = "id") int id);

    @WebMethod
    public Student getStudentById(@WebParam(name = "id") int id);

    @WebMethod
    public double getTotalFees();

    @WebMethod
    public Student studentLogin(@WebParam(name = "email") String email, @WebParam(name = "password") String password);

    @WebMethod
    public Admin adminLogin(@WebParam(name = "username") String username, @WebParam(name = "password") String password);

    @WebMethod
    public boolean updateAdmin(@WebParam(name = "admin") Admin admin);

    @WebMethod
    public boolean saveGrade(@WebParam(name = "studentId") int studentId, @WebParam(name = "moduleId") int moduleId, @WebParam(name = "c1") double c1, @WebParam(name = "c2") double c2);

    @WebMethod
    public String isDuplicate(@WebParam(name = "cin") String cin, @WebParam(name = "email") String email, @WebParam(name = "excludeId") int excludeId);
}
