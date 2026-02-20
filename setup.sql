-- University Enrollment System (SQLite)

PRAGMA foreign_keys = ON;

-- Drop in dependency order (child -> parent)
DROP TABLE IF EXISTS Enrollment;
DROP TABLE IF EXISTS Course;
DROP TABLE IF EXISTS Student;
DROP TABLE IF EXISTS Instructor;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
  department_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  building TEXT,
  budget REAL
);

CREATE TABLE Instructor (
  instructor_id INTEGER PRIMARY KEY,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  department_id INTEGER NOT NULL,
  FOREIGN KEY (department_id) REFERENCES Department(department_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE Student (
  student_id INTEGER PRIMARY KEY,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  major TEXT NOT NULL,
  enrollment_year INTEGER NOT NULL,
  birthdate TEXT  -- store as ISO date string: YYYY-MM-DD
);

CREATE TABLE Course (
  course_id INTEGER PRIMARY KEY,
  course_code TEXT NOT NULL,      
  title TEXT NOT NULL,
  credits REAL NOT NULL,   -- supports 0.5 / 1.5 etc.
  department_id INTEGER NOT NULL,
  instructor_id INTEGER NOT NULL,
  FOREIGN KEY (department_id) REFERENCES Department(department_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  FOREIGN KEY (instructor_id) REFERENCES Instructor(instructor_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE Enrollment (
  enrollment_id INTEGER PRIMARY KEY,
  student_id INTEGER NOT NULL,
  course_id INTEGER NOT NULL,
  term TEXT NOT NULL,       -- e.g., 2026W
  grade TEXT,                -- A, B, C, D, F, W (or NULL if in progress)
  enrolled_at TEXT NOT NULL,       -- ISO date string: YYYY-MM-DD

  FOREIGN KEY (student_id) REFERENCES Student(student_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (course_id) REFERENCES Course(course_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

  -- Prevent duplicate enrollments for the same student/course/term
  UNIQUE (student_id, course_id, term),

  -- Optional basic validation
  CHECK (length(term) >= 4),
  CHECK (grade IS NULL OR grade IN ('A','B','C','D','F','W'))
);

-- Helpful indexes for common queries
CREATE INDEX idx_instructor_department ON Instructor(department_id);
CREATE INDEX idx_course_department     ON Course(department_id);
CREATE INDEX idx_course_instructor     ON Course(instructor_id);
CREATE INDEX idx_enroll_student        ON Enrollment(student_id);
CREATE INDEX idx_enroll_course         ON Enrollment(course_id);
CREATE INDEX idx_enroll_term           ON Enrollment(term);