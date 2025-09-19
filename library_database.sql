-- Create the database
CREATE DATABASE IF NOT EXISTS library_management_db;
USE library_management_db;

-- -----------------------------------------------------
-- Table `Authors`
-- The Authors table stores information about the authors.
-- -----------------------------------------------------
CREATE TABLE Authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_year INT,
    death_year INT
);

-- -----------------------------------------------------
-- Table `Publishers`
-- The Publishers table stores information about the book publishers.
-- -----------------------------------------------------
CREATE TABLE Publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    country VARCHAR(100)
);

-- -----------------------------------------------------
-- Table `Books`
-- The Books table stores information about the books in the library.
-- A book is written by one author and published by one publisher.
-- This establishes a one-to-many relationship from Authors to Books
-- and a one-to-many relationship from Publishers to Books.
-- -----------------------------------------------------
CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    publication_year INT,
    copies_available INT NOT NULL DEFAULT 1,
    author_id INT NOT NULL,
    publisher_id INT NOT NULL,
    CONSTRAINT fk_books_author
        FOREIGN KEY (author_id)
        REFERENCES Authors(author_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_books_publisher
        FOREIGN KEY (publisher_id)
        REFERENCES Publishers(publisher_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- -----------------------------------------------------
-- Table `Members`
-- The Members table stores information about library members.
-- -----------------------------------------------------
CREATE TABLE Members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE
);

-- -----------------------------------------------------
-- Table `Borrowings`
-- The Borrowings table tracks which member has borrowed which book.
-- This establishes a many-to-many relationship between Members and Books,
-- with this table serving as a junction table.
-- -----------------------------------------------------
CREATE TABLE Borrowings (
    borrowing_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CONSTRAINT fk_borrowings_member
        FOREIGN KEY (member_id)
        REFERENCES Members(member_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_borrowings_book
        FOREIGN KEY (book_id)
        REFERENCES Books(book_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    -- A composite unique key to prevent a member from borrowing the same book
    -- multiple times on the same date.
    UNIQUE KEY (member_id, book_id, borrow_date)
);

-- -----------------------------------------------------
-- Data Insertion
-- Insert sample data into the tables
-- -----------------------------------------------------

-- Authors
INSERT INTO Authors (first_name, last_name, birth_year) VALUES
('George', 'Orwell', 1903),
('Isaac', 'Asimov', 1920),
('Agatha', 'Christie', 1890);

-- Publishers
INSERT INTO Publishers (publisher_name, city, country) VALUES
('Penguin Books', 'London', 'UK'),
('Vintage Books', 'New York', 'USA'),
('HarperCollins', 'New York', 'USA');

-- Books
INSERT INTO Books (title, isbn, publication_year, author_id, publisher_id) VALUES
('1984', '9780451524935', 1949, 1, 1),
('Foundation', '9780553293357', 1951, 2, 2),
('And Then There Were None', '9780062073488', 1939, 3, 3),
('Animal Farm', '9780451526342', 1945, 1, 1);

-- Members
INSERT INTO Members (first_name, last_name, email) VALUES
('John', 'Doe', 'john.doe@example.com'),
('Jane', 'Smith', 'jane.smith@example.com'),
('Peter', 'Jones', 'peter.jones@example.com');

-- Borrowings
INSERT INTO Borrowings (member_id, book_id, borrow_date, due_date) VALUES
(1, 1, '2025-09-18', '2025-10-02'),
(2, 3, '2025-09-15', '2025-09-29'),
(1, 4, '2025-09-19', '2025-10-03');

-- -----------------------------------------------------
-- Example Queries
-- -----------------------------------------------------

-- Select all books and their authors
SELECT
    b.title,
    b.publication_year,
    a.first_name,
    a.last_name
FROM
    Books AS b
JOIN
    Authors AS a ON b.author_id = a.author_id;

-- Select all borrowings with member and book details
SELECT
    m.first_name AS member_first_name,
    m.last_name AS member_last_name,
    b.title,
    bo.borrow_date,
    bo.due_date
FROM
    Borrowings AS bo
JOIN
    Members AS m ON bo.member_id = m.member_id
JOIN
    Books AS b ON bo.book_id = b.book_id;
