-- Database: student_db
CREATE DATABASE IF NOT EXISTS student_db;
USE student_db;

-- Table for Admin
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(100),
    photo_path VARCHAR(255) DEFAULT 'default-admin.png'
);

-- Table for Students
CREATE TABLE IF NOT EXISTS students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    major VARCHAR(100) NOT NULL,
    photo_path VARCHAR(255) DEFAULT 'default-student.png',
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Default Admin
INSERT IGNORE INTO admins (username, password, full_name, email) VALUES ('admin', 'admin123', 'Administrateur', 'admin@ecole.ma');

-- Sample Students
INSERT IGNORE INTO students (first_name, last_name, email, major) VALUES 
('Jean', 'Dupont', 'jean.dupont@email.com', 'Informatique'),
('Marie', 'Curie', 'marie.curie@email.com', 'Physique');
