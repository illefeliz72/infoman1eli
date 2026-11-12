# INFOMAN1 — Week 11 Lab Answers

Name: HERRERIA, ELI FELIZE C.
Student ID: 2511101
GitHub repo: https://github.com/illefeliz72/infoman1eli
Date submitted: November 12, 2026

## Task 1 — Diagnose the Anomalies

**Approach / explanation:**
I ran three targeted `SELECT` queries against the denormalized `student_enrollment` seed table to expose update, insert, and delete risks without altering the starting records. By counting repeated department rows, checking for missing student keys, and isolating single-course records, I proved that mixing student, course, and department facts in one table causes severe data integrity issues.

* **Update anomaly:** Renaming department `D01` requires updating 3 separate rows, which risks inconsistent department names if a row is missed because department data is duplicated across every enrollment.

* **Insert anomaly:** Adding course `IT103` (`Intro to Networks`, `D01`) with no enrolled students fails or forces fake/NULL `student_id` placeholders because courses cannot exist without a student row in this combined schema.

* **Delete anomaly:** Removing Ana Cruz's `IT102` row erases the only record of `Web Development` (`IT102`) in the database because course metadata is tied directly to student enrollment rows.

**Code / query used (if applicable):**

```sql
-- Setup seed database
CREATE DATABASE IF NOT EXISTS infoman1_normalization;
USE infoman1_normalization;

DROP TABLE IF EXISTS student_enrollment;
CREATE TABLE student_enrollment (
  student_id INT,
  student_name VARCHAR(100),
  enrolled_courses VARCHAR(200),
  course_id VARCHAR(10),
  course_title VARCHAR(100),
  dept_id VARCHAR(10),
  department_name VARCHAR(100),
  grade DECIMAL(4,2)
);

INSERT INTO student_enrollment VALUES
  (101, 'Ana Cruz', 'IT101, IT102', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.50),
  (102, 'Ben Lim', 'IT101', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.75),
  (101, 'Ana Cruz', 'IT101, IT102', 'IT102', 'Web Development', 'D01', 'Computing Studies', 1.25);

-- 1a. Update anomaly check (3 rows carry D01)
SELECT COUNT(*) AS rows_to_update, dept_id, department_name
FROM student_enrollment
WHERE dept_id = 'D01'
GROUP BY dept_id, department_name;

-- 1b. Insert anomaly check (no course exists without a student_id)
SELECT course_id, course_title, student_id
FROM student_enrollment
WHERE student_id IS NULL;

-- 1c. Delete anomaly check (only 1 row holds IT102 facts)
SELECT student_id, student_name, course_id, course_title, dept_id, department_name
FROM student_enrollment
WHERE course_id = 'IT102';
```

**Evidence (screenshot filename, output, or file reference in this folder):**
`task1_output.png`

**Reflection question:**
The delete anomaly surprised me most because simply dropping a student's class accidentally wipes out the entire course catalog entry for `IT102`. All three anomalies stem from a single structural flaw: bundling multiple distinct business entities (students, courses, departments, and enrollments) into one flat table without separate primary keys.

## Task 2 — Reach First Normal Form

**Approach / explanation:**
To achieve First Normal Form (1NF), I created `enrollment_1nf` by dropping the multi-valued `enrolled_courses` column so that every row represents exactly one atomic student-course pair. I assigned a composite primary key `(student_id, course_id)` to guarantee reliable row identity and verified via `SELECT` that every cell holds a single atomic value. While 1NF eliminates repeating groups, it deliberately leaves behind partial and transitive redundancies—such as `student_name` repeating per course and `course_title` and `department_name` repeating per student—to be resolved in 2NF and 3NF.

**Code / query used (if applicable):**

```sql
CREATE TABLE enrollment_1nf (
  student_id INT,
  student_name VARCHAR(100),
  course_id VARCHAR(10),
  course_title VARCHAR(100),
  dept_id VARCHAR(10),
  department_name VARCHAR(100),
  grade DECIMAL(4,2),
  PRIMARY KEY (student_id, course_id)
);

INSERT INTO enrollment_1nf (student_id, student_name, course_id, course_title, dept_id, department_name, grade)
SELECT student_id, student_name, course_id, course_title, dept_id, department_name, grade
FROM student_enrollment;

SELECT * FROM enrollment_1nf;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
`task2_output.png`

**Reflection question:**
Splitting the multi-valued cell still leaves student names repeating because each row tracks a unique `(student_id, course_id)` pair, meaning a student taking two courses still occupies two rows. Second Normal Form (2NF) removes this repetition next by separating attributes that depend on only part of the composite key.

## Task 3 — Reach Second Normal Form

**Approach / explanation:**
Using the composite key `(student_id, course_id)`, I identified three functional dependencies: `(student_id, course_id) -> grade` (full), `student_id -> student_name` (partial), and `course_id -> course_title, dept_id, department_name` (partial). I split the partial dependencies into `students` and `courses_2nf`, kept `enrollments_2nf` with the full composite key plus `grade`, and ran a `JOIN` query proving the original report reconstructs without data loss. Grade stays with the full key because a grade only exists for a specific student enrolled in a specific course.

**Code / query used (if applicable):**

```sql
CREATE TABLE students (
  student_id INT PRIMARY KEY,
  student_name VARCHAR(100) NOT NULL
);

CREATE TABLE courses_2nf (
  course_id VARCHAR(10) PRIMARY KEY,
  course_title VARCHAR(100) NOT NULL,
  dept_id VARCHAR(10) NOT NULL,
  department_name VARCHAR(100) NOT NULL
);

CREATE TABLE enrollments_2nf (
  student_id INT,
  course_id VARCHAR(10),
  grade DECIMAL(4,2),
  PRIMARY KEY (student_id, course_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id) REFERENCES courses_2nf(course_id)
);

INSERT INTO students VALUES (101, 'Ana Cruz'), (102, 'Ben Lim');

INSERT INTO courses_2nf VALUES 
  ('IT101', 'Database Systems', 'D01', 'Computing Studies'),
  ('IT102', 'Web Development', 'D01', 'Computing Studies');

INSERT INTO enrollments_2nf VALUES 
  (101, 'IT101', 1.50),
  (102, 'IT101', 1.75),
  (101, 'IT102', 1.25);

-- Reconstructing JOIN
SELECT s.student_id, s.student_name, c.course_id, c.course_title, c.dept_id, c.department_name, e.grade
FROM enrollments_2nf e
JOIN students s ON e.student_id = s.student_id
JOIN courses_2nf c ON e.course_id = c.course_id
ORDER BY e.student_id, e.course_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
`task3_output.png`

**Reflection question:**
You can tell `student_name` depends on part of the key because knowing `student_id` alone (`101`) always tells you the name (`Ana Cruz`), whereas knowing only `student_id` or only `course_id` cannot tell you the `grade`—you need both keys together to look up a specific mark.

## Task 4 — Reach Third Normal Form

**Approach / explanation:**
In `courses_2nf`, I identified the transitive dependency `course_id -> dept_id -> department_name`, where a non-key attribute (`department_name`) depended on another non-key attribute (`dept_id`). I extracted `departments(dept_id, department_name)`, reduced `courses` to `(course_id, course_title, dept_id)` with a foreign key reference, and linked `enrollments` to the final `courses` table before verifying everything with a four-table `JOIN`.

* **`students(student_id, student_name)`:** Multi-valued? No. Partial? No. Transitive? No. **Verdict: 3NF.**

* **`departments(dept_id, department_name)`:** Multi-valued? No. Partial? No. Transitive? No. **Verdict: 3NF.**

* **`courses(course_id, course_title, dept_id)`:** Multi-valued? No. Partial? No. Transitive? No (`dept_id` is a foreign key, not a transitive determinant). **Verdict: 3NF.**

* **`enrollments(student_id, course_id, grade)`:** Multi-valued? No. Partial? No. Transitive? No. **Verdict: 3NF.**

**Code / query used (if applicable):**

```sql
CREATE TABLE departments (
  dept_id VARCHAR(10) PRIMARY KEY,
  department_name VARCHAR(100) NOT NULL
);

CREATE TABLE courses (
  course_id VARCHAR(10) PRIMARY KEY,
  course_title VARCHAR(100) NOT NULL,
  dept_id VARCHAR(10) NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE enrollments (
  student_id INT,
  course_id VARCHAR(10),
  grade DECIMAL(4,2),
  PRIMARY KEY (student_id, course_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO departments VALUES ('D01', 'Computing Studies');

INSERT INTO courses VALUES 
  ('IT101', 'Database Systems', 'D01'),
  ('IT102', 'Web Development', 'D01');

INSERT INTO enrollments VALUES 
  (101, 'IT101', 1.50),
  (102, 'IT101', 1.75),
  (101, 'IT102', 1.25);

-- Final Four-Table JOIN
SELECT s.student_name, c.course_title, d.department_name, e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN departments d ON c.dept_id = d.dept_id
ORDER BY s.student_id, c.course_id;
```

**Evidence (screenshot filename, output, or file reference in this folder):**
`task4_output.png`

**Reflection question:**
`department_name` is indirectly dependent because `course_id` determines `dept_id`, and `dept_id` determines `department_name`, rather than `course_id` directly defining the department's text title. The final four-table join returns all three original enrollment rows with zero missing fields or extra duplicate rows, proving the split was lossless.

## Task 5 — Reflection

**Approach / explanation:**
I contrasted strict 3NF transactional design against intentional read-optimized denormalization using examples from our campus enrollment schema. I also documented a common normalization pitfall regarding foreign-key repetition in the `courses` table and explained how dependency rules resolve it.

**Code / query used (if applicable):**

```sql
-- No additional SQL required for reflection task
```

**Evidence (screenshot filename, output, or file reference in this folder):**
In a campus enrollment system, normalizing to 3NF is essential for transactional integrity. Separating `students`, `courses`, `departments`, and `enrollments` ensures that updating a department name like `Computing Studies` happens in one place without risking update anomalies, and new courses like `IT103` can be added before students enroll. However, deliberately leaving denormalized repetition—such as storing a calculated `gpa` or historical `course_title_at_enrollment` inside a reporting archive—makes sense when fast read performance or historical audit accuracy matters more than write efficiency, avoiding expensive four-table joins during peak registration.

While working through Task 4, I initially mistook the repeated `dept_id` values (`D01`) inside the `courses` table for leftover redundancy that needed further splitting. The symptom was hesitating to declare `courses` in 3NF because `D01` appeared on multiple rows. I fixed this by applying the functional dependency rule: `dept_id` acts as a foreign key linking to `departments`, and no non-key attribute in `courses` depends on it, confirming the schema had already reached 3NF.

**Reflection question:**
You should keep denormalized repetition on purpose in read-heavy reporting or transcript archive tables where fast retrieval and historical point-in-time accuracy matter more than write efficiency. The single clearest symptom that a split dropped a key is when reconstructing the original data with a `JOIN` produces a Cartesian product (extra duplicate rows) or fails to link rows back together at all.

## Self-Check

* [x] All tasks committed with individual, meaningful commit messages

* [x] All files placed inside `week11/`

* [x] This file completed and renamed `answers.md`

* [x] Repository link pasted into Moodle (no files uploaded)