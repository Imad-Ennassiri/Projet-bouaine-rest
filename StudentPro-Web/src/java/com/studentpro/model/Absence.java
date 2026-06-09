package com.studentpro.model;

public class Absence {
    private int id;
    private int studentId;
    private int moduleId;
    private String moduleName; // For display purposes
    private String date; // Using String for simplicity in JSON transport (YYYY-MM-DD)
    private boolean justified;
    private String duration; // e.g. "1h 30min"

    public Absence() {}

    public Absence(int id, int studentId, int moduleId, String moduleName, String date, boolean justified) {
        this.id = id;
        this.studentId = studentId;
        this.moduleId = moduleId;
        this.moduleName = moduleName;
        this.date = date;
        this.justified = justified;
    }

    public Absence(int id, int studentId, int moduleId, String moduleName, String date, boolean justified, String duration) {
        this.id = id;
        this.studentId = studentId;
        this.moduleId = moduleId;
        this.moduleName = moduleName;
        this.date = date;
        this.justified = justified;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public int getModuleId() { return moduleId; }
    public void setModuleId(int moduleId) { this.moduleId = moduleId; }

    public String getModuleName() { return moduleName; }
    public void setModuleName(String moduleName) { this.moduleName = moduleName; }

    public String getDate() { return date; }
    public void setDate(String date) { this.date = date; }

    public boolean isJustified() { return justified; }
    public void setJustified(boolean justified) { this.justified = justified; }

    public String getDuration() { return duration; }
    public void setDuration(String duration) { this.duration = duration; }
}
