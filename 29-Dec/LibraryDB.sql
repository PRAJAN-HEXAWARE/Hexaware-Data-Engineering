USE master;
GO

IF DB_ID('LibraryDB') IS NOT NULL
BEGIN
    ALTER DATABASE LibraryDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LibraryDB;
END
GO

CREATE DATABASE LibraryDB;
GO

USE LibraryDB;
GO

CREATE TABLE Authors (
    AuthorId INT PRIMARY KEY IDENTITY(1,1),
    AuthorName VARCHAR(100) NOT NULL,
    Country VARCHAR(50) NOT NULL
);

CREATE TABLE Books (
    BookId INT PRIMARY KEY IDENTITY(1,1),
    BookTitle VARCHAR(150) NOT NULL,
    AuthorId INT NOT NULL REFERENCES Authors(AuthorId),
    Category VARCHAR(50) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    AvailableCopies INT NOT NULL CHECK (AvailableCopies >= 0)
);

CREATE TABLE Members (
    MemberId INT PRIMARY KEY IDENTITY(1,1),
    MemberName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    City VARCHAR(50) NOT NULL,
    JoiningDate DATE DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

CREATE TABLE Borrowings (
    BorrowId INT PRIMARY KEY IDENTITY(1,1),
    MemberId INT NOT NULL REFERENCES Members(MemberId),
    BookId INT NOT NULL REFERENCES Books(BookId),
    BorrowDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,
    FineAmount DECIMAL(10,2) DEFAULT 0 CHECK (FineAmount >= 0)
);
GO

INSERT INTO Authors (AuthorName, Country) VALUES
('James Clear', 'USA'), ('Robert Martin', 'USA'),
('APJ Abdul Kalam', 'India'), ('JK Rowling', 'UK'),
('Morgan Housel', 'USA'), ('Chetan Bhagat', 'India'),
('Paulo Coelho', 'Brazil'), ('George Orwell', 'UK');

INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies) VALUES
('Atomic Habits', 1, 'Self Help', 550, 10),
('Clean Code', 2, 'Programming', 850, 5),
('Clean Architecture', 2, 'Programming', 950, 3),
('Wings of Fire', 3, 'Biography', 350, 12),
('Ignited Minds', 3, 'Motivation', 300, 8),
('Harry Potter 1', 4, 'Fiction', 650, 6),
('Harry Potter 2', 4, 'Fiction', 700, 4),
('Psychology of Money', 5, 'Finance', 450, 15),
('Five Point Someone', 6, 'Fiction', 250, 7),
('Two States', 6, 'Fiction', 300, 0),
('The Alchemist', 7, 'Fiction', 400, 9),
('The Pilgrimage', 7, 'Fiction', 500, 2);

INSERT INTO Members (MemberName, Email, City, JoiningDate) VALUES
('Rahul', 'rahul@example.com', 'Hyderabad', '2025-01-10'),
('Ayesha', 'ayesha@example.com', 'Chennai', '2025-02-15'),
('Vikram', 'vikram@example.com', 'Mumbai', '2025-03-20'),
('Sneha', 'sneha@example.com', 'Hyderabad', '2025-04-12'),
('Arjun', 'arjun@example.com', 'Bangalore', '2025-05-18'),
('Fatima', 'fatima@example.com', 'Pune', '2025-06-25'),
('Kiran', 'kiran@example.com', 'Hyderabad', '2025-07-14'),
('Divya', 'divya@example.com', 'Chennai', '2025-08-30'),
('Imran', 'imran@example.com', 'Mumbai', '2025-09-11'),
('Neha', 'neha@example.com', 'Delhi', '2025-10-22');

INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate, ReturnDate, FineAmount) VALUES
(1, 1, '2026-01-01', '2026-01-15', '2026-01-14', 0),
(2, 2, '2026-01-03', '2026-01-17', '2026-01-20', 30),
(3, 4, '2026-01-05', '2026-01-19', NULL, 0),
(4, 3, '2026-01-07', '2026-01-21', '2026-01-25', 40),
(1, 5, '2026-02-01', '2026-02-15', '2026-02-12', 0),
(5, 6, '2026-02-03', '2026-02-17', NULL, 0),
(6, 7, '2026-02-05', '2026-02-19', '2026-02-22', 30),
(7, 8, '2026-02-07', '2026-02-21', '2026-02-20', 0),
(2, 1, '2026-03-01', '2026-03-15', NULL, 0),
(3, 9, '2026-03-03', '2026-03-17', '2026-03-20', 30),
(4, 2, '2026-03-05', '2026-03-19', NULL, 0),
(8, 4, '2026-03-07', '2026-03-21', '2026-03-21', 0),
(1, 8, '2026-04-01', '2026-04-15', '2026-04-20', 50),
(5, 3, '2026-04-03', '2026-04-17', NULL, 0),
(6, 11, '2026-04-05', '2026-04-19', '2026-04-18', 0);
GO

-- SELECT queries
SELECT * FROM Authors;
SELECT BookTitle, Price FROM Books;
SELECT * FROM Books WHERE Category = 'Fiction';
SELECT * FROM Books WHERE Price > 500;
SELECT * FROM Books WHERE Price BETWEEN 300 AND 700;
SELECT * FROM Members WHERE City = 'Hyderabad';
SELECT * FROM Members WHERE City IN ('Hyderabad', 'Chennai');
SELECT * FROM Members WHERE MemberName LIKE 'A%';
SELECT * FROM Books WHERE BookTitle LIKE '%Clean%';
SELECT * FROM Books WHERE AvailableCopies < 5;
SELECT * FROM Books WHERE AvailableCopies = 0;
SELECT TOP 5 * FROM Books ORDER BY Price DESC;
SELECT DISTINCT Category FROM Books;
SELECT * FROM Books ORDER BY Price DESC;
SELECT * FROM Members WHERE JoiningDate > '2025-06-01';
SELECT * FROM Borrowings WHERE ReturnDate IS NULL;
SELECT * FROM Borrowings WHERE FineAmount > 0;
SELECT DISTINCT bk.BookTitle, br.BorrowDate
FROM Borrowings br
INNER JOIN Books bk ON br.BookId = bk.BookId
WHERE br.BorrowDate >= '2026-02-01' AND br.BorrowDate < '2026-03-01';

-- INNER JOIN
SELECT b.BookTitle, a.AuthorName FROM Books b INNER JOIN Authors a ON b.AuthorId = a.AuthorId;
SELECT b.BookTitle, a.AuthorName, a.Country FROM Books b INNER JOIN Authors a ON b.AuthorId = a.AuthorId;
SELECT m.MemberName, bk.BookTitle FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId;
SELECT m.MemberName, bk.BookTitle, br.BorrowDate FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId;
SELECT m.MemberName, bk.BookTitle, br.FineAmount FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId WHERE br.FineAmount > 0;
SELECT DISTINCT bk.BookTitle, m.MemberName FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId WHERE m.City = 'Hyderabad';
SELECT bk.BookTitle, m.MemberName FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId WHERE bk.Category = 'Programming';
SELECT m.MemberName, bk.BookTitle, a.AuthorName, br.BorrowDate FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId INNER JOIN Authors a ON bk.AuthorId = a.AuthorId;

-- LEFT JOIN
SELECT m.MemberName, br.* FROM Members m LEFT JOIN Borrowings br ON m.MemberId = br.MemberId;
SELECT m.MemberId, m.MemberName FROM Members m LEFT JOIN Borrowings br ON m.MemberId = br.MemberId WHERE br.BorrowId IS NULL;
SELECT bk.BookTitle, br.* FROM Books bk LEFT JOIN Borrowings br ON bk.BookId = br.BookId;
SELECT bk.BookId, bk.BookTitle FROM Books bk LEFT JOIN Borrowings br ON bk.BookId = br.BookId WHERE br.BorrowId IS NULL;
SELECT a.AuthorId, a.AuthorName FROM Authors a LEFT JOIN Books bk ON a.AuthorId = bk.AuthorId WHERE bk.BookId IS NULL;

-- RIGHT JOIN
SELECT a.AuthorName, bk.BookTitle FROM Books bk RIGHT JOIN Authors a ON bk.AuthorId = a.AuthorId;
SELECT m.MemberName, br.* FROM Borrowings br RIGHT JOIN Members m ON br.MemberId = m.MemberId;

-- FULL OUTER JOIN
SELECT a.AuthorName, bk.BookTitle FROM Authors a FULL OUTER JOIN Books bk ON a.AuthorId = bk.AuthorId;
SELECT a.AuthorName, bk.BookTitle FROM Authors a FULL OUTER JOIN Books bk ON a.AuthorId = bk.AuthorId WHERE a.AuthorId IS NULL OR bk.BookId IS NULL;

-- SELF JOIN
SELECT m1.MemberName AS Member1, m2.MemberName AS Member2, m1.City FROM Members m1 INNER JOIN Members m2 ON m1.City = m2.City AND m1.MemberId < m2.MemberId;
SELECT b1.BookTitle AS Book1, b2.BookTitle AS Book2, b1.AuthorId FROM Books b1 INNER JOIN Books b2 ON b1.AuthorId = b2.AuthorId AND b1.BookId < b2.BookId;

-- CROSS JOIN
SELECT m.MemberName, bk.BookTitle FROM Members m CROSS JOIN Books bk;

-- Aggregates, GROUP BY, HAVING
SELECT COUNT(*) AS TotalBookTitles FROM Books;
SELECT SUM(AvailableCopies) AS TotalAvailableCopies FROM Books;
SELECT MAX(Price) AS HighestPrice FROM Books;
SELECT MIN(Price) AS LowestPrice FROM Books;
SELECT AVG(Price) AS AveragePrice FROM Books;
SELECT SUM(FineAmount) AS TotalFines FROM Borrowings;
SELECT City, COUNT(*) AS MemberCount FROM Members GROUP BY City;
SELECT Category, COUNT(*) AS BookCount FROM Books GROUP BY Category;
SELECT Category, AVG(Price) AS AvgPrice FROM Books GROUP BY Category;
SELECT a.AuthorName, COUNT(bk.BookId) AS BookCount FROM Authors a LEFT JOIN Books bk ON a.AuthorId = bk.AuthorId GROUP BY a.AuthorId, a.AuthorName;
SELECT m.MemberName, COUNT(br.BorrowId) AS BorrowCount FROM Members m LEFT JOIN Borrowings br ON m.MemberId = br.MemberId GROUP BY m.MemberId, m.MemberName;
SELECT m.MemberName, COUNT(br.BorrowId) AS BorrowCount FROM Members m INNER JOIN Borrowings br ON m.MemberId = br.MemberId GROUP BY m.MemberId, m.MemberName HAVING COUNT(br.BorrowId) > 1;
SELECT Category, COUNT(*) AS TitleCount FROM Books GROUP BY Category HAVING COUNT(*) > 2;
SELECT m.MemberName, COALESCE(SUM(br.FineAmount), 0) AS TotalFine FROM Members m LEFT JOIN Borrowings br ON m.MemberId = br.MemberId GROUP BY m.MemberId, m.MemberName;

WITH BookBorrowCounts AS (
    SELECT bk.BookId, bk.BookTitle, COUNT(br.BorrowId) AS BorrowCount
    FROM Books bk
    INNER JOIN Borrowings br ON bk.BookId = br.BookId
    GROUP BY bk.BookId, bk.BookTitle
)
SELECT BookTitle, BorrowCount FROM BookBorrowCounts WHERE BorrowCount = (SELECT MAX(BorrowCount) FROM BookBorrowCounts);

SELECT SUM(Price * AvailableCopies) AS TotalInventoryValue FROM Books;

-- Challenge Questions
SELECT MAX(Price) AS SecondHighestPrice FROM Books WHERE Price < (SELECT MAX(Price) FROM Books);
SELECT * FROM Books WHERE Price > (SELECT AVG(Price) FROM Books);
SELECT b.Category, b.BookTitle, b.Price FROM Books b INNER JOIN (SELECT Category, MAX(Price) AS MaxPrice FROM Books GROUP BY Category) mp ON b.Category = mp.Category AND b.Price = mp.MaxPrice;
SELECT m.MemberName, COUNT(DISTINCT bk.Category) AS DistinctCategories FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId GROUP BY m.MemberId, m.MemberName HAVING COUNT(DISTINCT bk.Category) > 1;
SELECT m.MemberName FROM Members m INNER JOIN Borrowings br ON m.MemberId = br.MemberId GROUP BY m.MemberId, m.MemberName HAVING SUM(br.FineAmount) = 0;
SELECT br.BorrowId, m.MemberName, bk.BookTitle, br.DueDate FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId WHERE br.ReturnDate IS NULL AND br.DueDate < '2026-12-29';
SELECT br.BorrowId, m.MemberName, bk.BookTitle, br.DueDate, DATEDIFF(DAY, br.DueDate, '2026-12-29') AS OverdueDays, DATEDIFF(DAY, br.DueDate, '2026-12-29') * 10 AS PendingFine FROM Borrowings br INNER JOIN Members m ON br.MemberId = m.MemberId INNER JOIN Books bk ON br.BookId = bk.BookId WHERE br.ReturnDate IS NULL AND br.DueDate < '2026-12-29';

WITH AuthorBorrowCounts AS (
    SELECT a.AuthorId, a.AuthorName, COUNT(br.BorrowId) AS BorrowCount
    FROM Authors a
    INNER JOIN Books bk ON a.AuthorId = bk.AuthorId
    INNER JOIN Borrowings br ON bk.BookId = br.BookId
    GROUP BY a.AuthorId, a.AuthorName
)
SELECT AuthorName, BorrowCount FROM AuthorBorrowCounts WHERE BorrowCount = (SELECT MAX(BorrowCount) FROM AuthorBorrowCounts);

SELECT TOP 3 m.MemberId, m.MemberName, COUNT(br.BorrowId) AS BorrowCount FROM Members m LEFT JOIN Borrowings br ON m.MemberId = br.MemberId GROUP BY m.MemberId, m.MemberName ORDER BY BorrowCount DESC, m.MemberId ASC;

SELECT m.MemberName, m.City, bk.BookTitle, a.AuthorName, br.BorrowDate, br.DueDate, br.ReturnDate, br.FineAmount,
       CASE
           WHEN br.ReturnDate IS NOT NULL AND br.ReturnDate <= br.DueDate THEN 'Returned on Time'
           WHEN br.ReturnDate IS NOT NULL AND br.ReturnDate > br.DueDate THEN 'Returned Late'
           WHEN br.ReturnDate IS NULL AND br.DueDate < '2026-12-29' THEN 'Overdue'
           ELSE 'Currently Borrowed'
       END AS BorrowStatus
FROM Borrowings br
INNER JOIN Members m ON br.MemberId = m.MemberId
INNER JOIN Books bk ON br.BookId = bk.BookId
INNER JOIN Authors a ON bk.AuthorId = a.AuthorId;

-- INSERT
DECLARE @NewAuthorId INT;
INSERT INTO Authors (AuthorName, Country) VALUES ('Robin Sharma', 'Canada');
SET @NewAuthorId = SCOPE_IDENTITY();

INSERT INTO Books (BookTitle, AuthorId, Category, Price, AvailableCopies) VALUES
('The 5 AM Club', @NewAuthorId, 'Self Help', 600, 10),
('The Monk Who Sold His Ferrari', @NewAuthorId, 'Self Help', 450, 8);

INSERT INTO Members (MemberName, Email, City) VALUES
('Zaid', 'zaid@example.com', 'Hyderabad'),
('Kavya', 'kavya@example.com', 'Bangalore');

INSERT INTO Borrowings (MemberId, BookId, BorrowDate, DueDate, ReturnDate)
SELECT m.MemberId, bk.BookId, '2026-12-20', '2027-01-03', NULL
FROM Members m
CROSS JOIN Books bk
WHERE m.MemberName = 'Zaid' AND bk.BookTitle = 'The 5 AM Club';

-- UPDATE
UPDATE Books SET Price = 650 WHERE BookTitle = 'Atomic Habits';
UPDATE Books SET Price = Price * 1.10 WHERE Category = 'Programming';
UPDATE Books SET Price = Price * 0.95 WHERE Category = 'Fiction';
UPDATE Members SET City = 'Bangalore' WHERE MemberName = 'Rahul';
UPDATE Members SET IsActive = 0 WHERE MemberName = 'Neha';
UPDATE Books SET AvailableCopies = AvailableCopies + 5 WHERE BookTitle = 'Clean Code';
UPDATE Books SET AvailableCopies = 10 WHERE BookTitle = 'Two States';
UPDATE Books SET AvailableCopies = AvailableCopies - 1 WHERE BookTitle = 'The 5 AM Club';
UPDATE Borrowings SET ReturnDate = '2026-01-25' WHERE BorrowId = 3;
UPDATE Borrowings SET FineAmount = CASE WHEN ReturnDate > DueDate THEN DATEDIFF(DAY, DueDate, ReturnDate) * 10 ELSE 0 END WHERE BorrowId = 3;

-- DELETE
DELETE FROM Members WHERE MemberName = 'Kavya';
DELETE FROM Members WHERE IsActive = 0 AND MemberId NOT IN (SELECT MemberId FROM Borrowings);
DELETE FROM Books WHERE BookTitle = 'The Pilgrimage';
DELETE FROM Authors WHERE AuthorId NOT IN (SELECT AuthorId FROM Books);
DELETE FROM Borrowings WHERE ReturnDate < '2026-02-01';
-- DELETE FROM Authors WHERE AuthorName = 'Robert Martin';