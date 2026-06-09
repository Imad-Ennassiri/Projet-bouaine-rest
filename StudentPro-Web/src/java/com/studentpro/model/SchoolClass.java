package com.studentpro.model;

public class SchoolClass {
    private int id;
    private String name;
    private int majorId;
    private String majorName; // For display purposes
    private String yearLevel;

    public SchoolClass() {}

    public SchoolClass(int id, String name, int majorId, String majorName, String yearLevel) {
        this.id = id;
        this.name = name;
        this.majorId = majorId;
        this.majorName = majorName;
        this.yearLevel = yearLevel;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getMajorId() { return majorId; }
    public void setMajorId(int majorId) { this.majorId = majorId; }

    public String getMajorName() { return majorName; }
    public void setMajorName(String majorName) { this.majorName = majorName; }

    public String getYearLevel() { return yearLevel; }
    public void setYearLevel(String yearLevel) { this.yearLevel = yearLevel; }
}
