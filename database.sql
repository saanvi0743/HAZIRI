CREATE DATABASE IF NOT EXISTS haziri;
USE haziri;
CREATE TABLE students(
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 roll_number VARCHAR(40) NOT NULL UNIQUE,
 full_name VARCHAR(100) NOT NULL,
 password_hash VARCHAR(100) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE student_semesters(
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 student_id BIGINT NOT NULL,
 semester TINYINT NOT NULL,
 UNIQUE KEY uq_student_semester(student_id,semester),
 FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE
);
CREATE TABLE subject_attendance(
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 student_semester_id BIGINT NOT NULL,
 subject_name VARCHAR(100) NOT NULL,
 total_classes INT NOT NULL DEFAULT 0,
 attended_classes INT NOT NULL DEFAULT 0,
 missed_classes INT NOT NULL DEFAULT 0,
 duty_leaves INT NOT NULL DEFAULT 0,
 medical_leaves INT NOT NULL DEFAULT 0,
 UNIQUE KEY uq_subject(student_semester_id,subject_name),
 FOREIGN KEY(student_semester_id) REFERENCES student_semesters(id) ON DELETE CASCADE
);
CREATE TABLE remember_tokens(
 id BIGINT PRIMARY KEY AUTO_INCREMENT,
 student_id BIGINT NOT NULL,
 student_semester_id BIGINT NOT NULL,
 token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at DATETIME NOT NULL,
 FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE,
 FOREIGN KEY(student_semester_id) REFERENCES student_semesters(id) ON DELETE CASCADE
);