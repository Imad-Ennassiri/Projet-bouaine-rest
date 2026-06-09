package com.studentpro.model;

public class Student {
    private int id;
    private String cin;
    private String firstName;
    private String lastName;
    private String email;
    private String password;
    private int age;
    private String address;
    private String telephone;
    private String birthPlace;
    private String yearLevel;
    private int majorId;
    private String majorName; // For display purposes
    private String photoPath;
    private double feesPaid;
    private double totalFees;
    private double average;
    private int classId;
    private String className;

    public Student() {}

    public Student(int id, String cin, String firstName, String lastName, String email, String password, int age, String address, String telephone, String birthPlace, String yearLevel, int majorId, String photoPath, double feesPaid, double totalFees) {
        this.id = id;
        this.cin = cin;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.password = password;
        this.age = age;
        this.address = address;
        this.telephone = telephone;
        this.birthPlace = birthPlace;
        this.yearLevel = yearLevel;
        this.majorId = majorId;
        this.photoPath = photoPath;
        this.feesPaid = feesPaid;
        this.totalFees = totalFees;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCin() { return cin; }
    public void setCin(String cin) { this.cin = cin; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getBirthPlace() { return birthPlace; }
    public void setBirthPlace(String birthPlace) { this.birthPlace = birthPlace; }

    public String getYearLevel() { return yearLevel; }
    public void setYearLevel(String yearLevel) { this.yearLevel = yearLevel; }

    public int getMajorId() { return majorId; }
    public void setMajorId(int majorId) { this.majorId = majorId; }

    public String getMajorName() { return majorName; }
    public void setMajorName(String majorName) { this.majorName = majorName; }

    public String getPhotoPath() { return photoPath; }
    public void setPhotoPath(String photoPath) { this.photoPath = photoPath; }

    public double getFeesPaid() { return feesPaid; }
    public void setFeesPaid(double feesPaid) { this.feesPaid = feesPaid; }

    public double getTotalFees() { return totalFees; }
    public void setTotalFees(double totalFees) { this.totalFees = totalFees; }

    public boolean isPaymentComplete() {
        return feesPaid >= totalFees;
    }

    public double getRemainingFees() {
        return Math.max(0, totalFees - feesPaid);
    }

    public double getAverage() { return average; }
    public void setAverage(double average) { this.average = average; }

    public int getClassId() { return classId; }
    public void setClassId(int classId) { this.classId = classId; }

    public String getClassName() { return className; }
    public void setClassName(String className) { this.className = className; }
}
