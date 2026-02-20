-- setupData.sql
-- Sample data for University Enrollment System (SQLite)

PRAGMA foreign_keys = ON;

-- clear existing data (child -> parent)
DELETE FROM Enrollment;
DELETE FROM Course;
DELETE FROM Student;
DELETE FROM Instructor;
DELETE FROM Department;

-- -----------------------
-- Department
-- -----------------------
INSERT INTO Department (department_id, name, building, budget) VALUES
(1, 'Computer Science', 'TMCB', 2500000),
(2, 'Mathematics', 'TMCB', 1800000),
(3, 'English', 'JFSB', 900000);

-- -----------------------
-- Instructor
-- -----------------------
INSERT INTO Instructor (instructor_id, first_name, last_name, department_id) VALUES
(101, 'Chris', 'Archibald', 1),
(102, 'Eric', 'Mercer', 1),
(201, 'Mary', 'Rosen', 2),
(301, 'Brian', 'Jackson', 3);

-- -----------------------
-- Student
-- -----------------------
INSERT INTO Student (student_id, first_name, last_name, major, enrollment_year, birthdate) VALUES
(1001, 'CheonSeok', 'Oh', 'Computer Science', 2025, '2000-01-11'),
(1002, 'Jin', 'Kim', 'Mathematics', 2024, '2001-02-02'),
(1003, 'Soo', 'Park', 'Computer Science', 2025, '2003-11-11'),
(1004, 'Min', 'Lee', 'English', 2025, '2002-03-07');

-- -----------------------
-- Course
-- -----------------------
INSERT INTO Course (course_id, course_code, title, credits, department_id, instructor_id) VALUES
(5001, 'CS452', 'Database Modeling Concepts', 3.0, 1, 101),
(5002, 'CS203', 'Software Engineering Lab 2', 1.0, 1, 102),
(6001, 'MATH213', 'Linear Algebra', 2.0, 2, 201),
(6002, 'MATH290', 'Fundamentals of Mathematics', 3.0, 2, 201),
(7001, 'WRTG 316', 'Technical Communication', 3.0, 3, 301);

-- -----------------------
-- Enrollment
-- term example: 2025F / 2026W
-- grade: NULL means in progress
-- -----------------------
INSERT INTO Enrollment (enrollment_id, student_id, course_id, term, grade, enrolled_at) VALUES
(9001, 1001, 6001, '2025F', 'A', '2025-09-01'),
(9002, 1001, 5002, '2026W', NULL, '2026-01-01'),
(9003, 1001, 6001, '2026W', NULL, '2026-01-01'),
(9004, 1002, 6001, '2025F', 'A', '2025-09-01'),
(9005, 1002, 6002, '2025F', 'B', '2025-09-01'),
(9006, 1003, 5001, '2026W', NULL, '2026-01-01'),
(9007, 1003, 7001, '2026W', NULL, '2026-01-01'),
(9008, 1004, 7001, '2025F', 'A', '2025-09-01');