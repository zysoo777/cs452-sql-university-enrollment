# CS452 – Natural Language AI SQL Project (University Enrollment)

This project demonstrates a natural language interface to a SQLite university enrollment database.

Natural language question → GPT generates SQL → SQL runs on SQLite → GPT summarizes the results in plain English.

## Database Purpose

This database models a university enrollment system including:

- Students
- Instructors
- Courses
- Departments
- Enrollments

It allows tracking:

- Which students take which courses
- Which instructors teach which courses
- Course credits
- Student grades
- GPA calculations

Users can ask questions in plain English and receive accurate answers generated from real database data.

## Tech Stack

- Backend: Python
- Database: SQLite
- AI Model: OpenAI API (gpt-4o-mini)
- Prompting: Zero-shot, Schema-based, Few-shot experimentation

## How It Works

1. User enters a natural language question.
2. The app sends the database schema and question to GPT.
3. GPT generates a SQL query.
4. The SQL query executes on SQLite.
5. The query results are sent back to GPT.
6. GPT returns a natural language explanation.


## Prompting Strategies Tested

Based on the paper:

Chang & Fosler-Lussier (2023).  
“How to Prompt LLMs for Text-to-SQL”  
https://arxiv.org/abs/2305.11853

We experimented with:

### 1. Zero-shot Prompting
Only schema + question.  
More likely to hallucinate tables or make incorrect joins.

### 2. Schema-based Prompting
Explicit schema included in the prompt.  
Much more reliable SQL generation.

### 3. Few-shot Prompting
Added example Question → SQL pairs before asking a new question.  
Improved stability for aggregation and GROUP BY queries.

Conclusion:
Schema-based prompting significantly improves accuracy. Few-shot prompting further stabilizes complex queries.

## Schema Overview

Main Tables:

- Student
- Instructor
- Course
- Department
- Enrollment

Relationships:

- Students enroll in Courses through Enrollment.
- Courses belong to Departments.
- Courses are taught by Instructors.
- Instructors belong to Departments.

Schema image included as:
![Schema Diagram](schema.png)

## Sample that worked

- **Question**: How many students are there?

- **Generated SQL**:

```sql
SELECT COUNT(*) AS student_count FROM Student;
```

 - **Result**: student_count 4
 
 - **Response**: The results show that there are 4 students in total.

 ## Sample that did not work

 - **Question**: Which courses have prerequisites?

 - **Generated SQL**:

 ```sql
 SELECT *
 FROM Prerequisite;
 ```

 - **Error**: no such table: Prerequisite

 - **What went wrong**: The database schema does not include a Prerequisite table. GPT assumed a typical university schema and hallucinated a common table name. Even though the SQL was syntactically valid, it did not match the actual schema. This highlights a limitation of LLM-based SQL systems: schema assumptions can override real schema constraints.

## More examples

### Example 1
- **Question**: List each student and the courses they are enrolled in.
- **Generated SQL**:

```sql
SELECT Student.first_name, Student.last_name, Course.title
FROM Student
JOIN Enrollment ON Student.student_id = Enrollment.student_id
JOIN Course ON Enrollment.course_id = Course.course_id;
```

### Example 2
- **Question**: What is the average GPA of all students?
- **Generated SQL**:

```sql
SELECT AVG(CASE
             WHEN grade = 'A' THEN 4.0
             WHEN grade = 'A-' THEN 3.7
             WHEN grade = 'B+' THEN 3.3
             WHEN grade = 'B' THEN 3.0
             WHEN grade = 'B-' THEN 2.7
             WHEN grade = 'C+' THEN 2.3
             WHEN grade = 'C' THEN 2.0
             WHEN grade = 'C-' THEN 1.7
             WHEN grade = 'D+' THEN 1.3
             WHEN grade = 'D' THEN 1.0
             WHEN grade = 'F' THEN 0.0
             ELSE NULL
           END) AS average_gpa
FROM Enrollment;
```

### Example 3
- **Question**: Which student has the highest GPA?
- **Generated SQL**:

```sql
SELECT student_id,
       AVG(CASE grade
           WHEN 'A' THEN 4.0
           WHEN 'A-' THEN 3.7
           WHEN 'B+' THEN 3.3
           WHEN 'B' THEN 3.0
           WHEN 'B-' THEN 2.7
           WHEN 'C+' THEN 2.3
           WHEN 'C' THEN 2.0
           WHEN 'C-' THEN 1.7
           WHEN 'D+' THEN 1.3
           WHEN 'D' THEN 1.0
           WHEN 'F' THEN 0.0
           ELSE NULL
       END) AS gpa
FROM Enrollment
GROUP BY student_id
ORDER BY gpa DESC
LIMIT 1;
```

### Example 4
- **Question**: Which department has the highest average GPA?
- **Generated SQL**:

```sql
SELECT d.name,
       AVG(CASE 
           WHEN e.grade = 'A' THEN 4.0
           WHEN e.grade = 'A-' THEN 3.7
           WHEN e.grade = 'B+' THEN 3.3
           WHEN e.grade = 'B' THEN 3.0
           WHEN e.grade = 'B-' THEN 2.7
           WHEN e.grade = 'C+' THEN 2.3
           WHEN e.grade = 'C' THEN 2.0
           WHEN e.grade = 'C-' THEN 1.7
           WHEN e.grade = 'D+' THEN 1.3
           WHEN e.grade = 'D' THEN 1.0
           WHEN e.grade = 'F' THEN 0.0
           ELSE NULL
       END) AS average_gpa
FROM Department d
JOIN Course c ON d.department_id = c.department_id
JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY d.department_id
ORDER BY average_gpa DESC
LIMIT 1;
```

### Example 5
- **Question**: Which instructor teaches the most credits?
- **Generated SQL**:

```sql
SELECT I.first_name, I.last_name, SUM(C.credits) AS total_credits
FROM Instructor I
JOIN Course C ON I.instructor_id = C.instructor_id
GROUP BY I.instructor_id
ORDER BY total_credits DESC
LIMIT 1;
```

### Example 6
- **Question**: List all students who have never enrolled in any course.
- **Generated SQL**:

```sql
SELECT *
FROM Student
WHERE student_id NOT IN (SELECT DISTINCT student_id FROM Enrollment);
```

## Notes
- A valid OPENAI_API_KEY is required to generate SQL queries. Only safe SELECT queries are allowed.
- Dangerous SQL keywords such as DROP, DELETE, PRAGMA, or ATTACH are blocked.
- Schema-based prompting significantly improves accuracy compared to zero-shot prompting.

## Final Reflection
- This project demonstrates that natural language to SQL systems are highly feasible using modern LLMs.
- Schema-based prompting improves reliability, and few-shot prompting further stabilizes complex queries.
- However, hallucination of non-existent tables remains a key limitation in real-world deployment.

## Experimental Observation

In my experiments, zero-shot prompting occasionally produced hallucinated tables or incorrect joins. When the full schema was explicitly included in the prompt (schema-based prompting), SQL correctness improved significantly. Adding few-shot examples further stabilized aggregation and multi-join queries. These observations align with the findings in Chang & Fosler-Lussier (2023), where in-domain few-shot prompting improved SQL reliability compared to zero-shot prompting.