IF DB_ID('StudentMarksLab') IS NULL
    EXEC('CREATE DATABASE StudentMarksLab');
GO

USE StudentMarksLab;
GO

CREATE TABLE Courses (
    CourseId INT PRIMARY KEY,
    CourseName VARCHAR(30) NOT NULL
);

CREATE TABLE Students (
    StudentId INT NOT NULL,
    StudentName VARCHAR(30) NOT NULL,
    CourseId INT NOT NULL REFERENCES Courses(CourseId),
    Marks INT NOT NULL CHECK (Marks BETWEEN 0 AND 100)
);

INSERT INTO Courses (CourseId, CourseName) VALUES
(1, 'SQL'),
(2, 'Python'),
(3, 'Java'),
(4, 'Angular');

INSERT INTO Students (StudentId, StudentName, CourseId, Marks) VALUES
(1, 'Asha', 1, 95),
(2, 'Bilal', 1, 90),
(3, 'Diya', 1, 90),
(4, 'Kabir', 1, 80),
(5, 'Meera', 1, 80),
(6, 'Ravi', 1, 75),
(7, 'Sara', 2, 95),
(8, 'Arun', 2, 85),
(9, 'Zoya', 2, 85),
(10, 'John', 2, 65),
(11, 'Isha', 3, 88),
(12, 'Omar', 3, 68);


-- SECTION 1: SELECT QUERIES

-- 1
SELECT * FROM Students
ORDER BY Marks DESC;

-- 2
SELECT StudentName, Marks
FROM Students
WHERE Marks >= 85;


-- SECTION 2: JOIN STUDENTS AND COURSES

-- 1
SELECT S.StudentName, C.CourseName, S.Marks
FROM Students S
INNER JOIN Courses C ON S.CourseId = C.CourseId;

-- 2
SELECT S.StudentName, C.CourseName, S.Marks
FROM Students S
JOIN Courses C ON S.CourseId = C.CourseId
WHERE C.CourseName = 'Python';

-- 3
SELECT S.StudentName, C.CourseName, S.Marks
FROM Students S
JOIN Courses C ON S.CourseId = C.CourseId
WHERE S.Marks >= 90;

-- 4
SELECT C.CourseName, S.StudentName, S.Marks
FROM Courses C
LEFT JOIN Students S ON C.CourseId = S.CourseId;

-- 5
SELECT C.CourseName
FROM Courses C
LEFT JOIN Students S ON C.CourseId = S.CourseId
WHERE S.StudentId IS NULL;

-- 6
SELECT C.CourseName, COUNT(S.StudentId) AS TotalStudents
FROM Courses C
LEFT JOIN Students S ON C.CourseId = S.CourseId
GROUP BY C.CourseId, C.CourseName;


-- SECTION 3: SUBQUERIES

-- 1
SELECT StudentName, Marks
FROM Students
WHERE Marks = (SELECT MAX(Marks) FROM Students);

-- 2
SELECT StudentName, Marks
FROM Students
WHERE Marks = (SELECT MIN(Marks) FROM Students);

-- 3
SELECT StudentName, Marks
FROM Students
WHERE Marks > (SELECT AVG(CAST(Marks AS DECIMAL(10,2))) FROM Students);

-- 4
SELECT * FROM Students
WHERE CourseId = (
    SELECT CourseId FROM Courses
    WHERE CourseName = 'Java'
);

-- 5
SELECT MAX(Marks) AS SecondHighest
FROM Students
WHERE Marks < (SELECT MAX(Marks) FROM Students);


-- SECTION 4: RANKING FUNCTIONS

-- 1. ROW_NUMBER AND RANK

SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum
FROM Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;

-- 2 AND 3. DENSE_RANK

SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum,
DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM Students
WHERE CourseId = 1
ORDER BY Marks DESC, StudentId;

-- 4. Kabir: RANK = 4, DENSE_RANK = 3
-- RANK skips positions after ties.
-- DENSE_RANK does not skip positions.

-- 5. PYTHON STUDENTS

SELECT StudentName, Marks,
ROW_NUMBER() OVER (ORDER BY Marks DESC, StudentId) AS RowNum,
RANK() OVER (ORDER BY Marks DESC) AS RankNum,
DENSE_RANK() OVER (ORDER BY Marks DESC) AS DenseRankNum
FROM Students
WHERE CourseId = 2
ORDER BY Marks DESC, StudentId;

-- Arun and Zoya have the same rank: 2.


-- SECTION 5: INDEX, SCAN AND SEEK

CREATE UNIQUE CLUSTERED INDEX IX_StudentId
ON Students(StudentId);
GO

-- Press Ctrl + M in SSMS before running these queries.

-- 1. FORCESCAN

SELECT * FROM Students WITH (FORCESCAN)
WHERE StudentId = 4;

-- 2. FORCESEEK

SELECT * FROM Students WITH (FORCESEEK)
WHERE StudentId = 4;

-- Both return: 4, Kabir, 1, 80

-- Expected execution plan:
-- FORCESCAN : Clustered Index Scan, 12 rows read, 1 returned
-- FORCESEEK : Clustered Index Seek, 1 row read, 1 returned

-- FORCESEEK reads fewer rows.
-- Verify actual row counts using the SSMS execution plan.