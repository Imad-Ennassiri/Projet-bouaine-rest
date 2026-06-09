package com.studentpro.model;

public class Teacher {
    private int id;
    private String email;
    private String password;
    private String fullName;
    private String photoPath;
    private String specialty;
    private String cin;
    private String telephone;
    private String address;
    private String birthDate;
    private String birthPlace;

    public Teacher() {}

    public Teacher(int id, String email, String password, String fullName, String photoPath, String specialty) {
        this.id = id;
        this.email = email;
        this.password = password;
        this.fullName = fullName;
        this.photoPath = photoPath;
        this.specialty = specialty;
    }

    public Teacher(int id, String email, String password, String fullName, String photoPath, String specialty, String cin, String telephone, String address, String birthDate, String birthPlace) {
        this.id = id;
        this.email = email;
        this.password = password;
        this.fullName = fullName;
        this.photoPath = photoPath;
        this.specialty = specialty;
        this.cin = cin;
        this.telephone = telephone;
        this.address = address;
        this.birthDate = birthDate;
        this.birthPlace = birthPlace;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getPhotoPath() { return photoPath; }
    public void setPhotoPath(String photoPath) { this.photoPath = photoPath; }

    public String getSpecialty() { return specialty; }
    public void setSpecialty(String specialty) { this.specialty = specialty; }

    public String getCin() { return cin; }
    public void setCin(String cin) { this.cin = cin; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getBirthDate() { return birthDate; }
    public void setBirthDate(String birthDate) { this.birthDate = birthDate; }

    public String getBirthPlace() { return birthPlace; }
    public void setBirthPlace(String birthPlace) { this.birthPlace = birthPlace; }
}
