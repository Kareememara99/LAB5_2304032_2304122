USE library_lab4;
GO

-- Lab 5 Part II: add REVIEW without dropping or recreating any Lab 4 table.
IF OBJECT_ID('dbo.REVIEW', 'U') IS NULL
BEGIN
    CREATE TABLE REVIEW (
        review_id INT IDENTITY(1,1) PRIMARY KEY,
        book_id INT NOT NULL,
        member_id INT NOT NULL,
        rating INT NOT NULL,
        review_date DATE NOT NULL,

        CONSTRAINT FK_REVIEW_BOOK
            FOREIGN KEY (book_id) REFERENCES BOOK(book_id) ON DELETE CASCADE,
        CONSTRAINT FK_REVIEW_MEMBER
            FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
        CONSTRAINT CK_REVIEW_RATING
            CHECK (rating BETWEEN 1 AND 5),
        CONSTRAINT UQ_REVIEW_BOOK_MEMBER
            UNIQUE (book_id, member_id)
    );
END;
GO

-- Optional bonus: reusable catalogue view.
CREATE OR ALTER VIEW dbo.book_details AS
SELECT b.book_id, b.title, b.price, b.publish_year,
       a.author_id, a.name AS author_name, a.country AS author_country,
       p.publisher_id, p.name AS publisher_name, p.country AS publisher_country,
       c.category_id, c.name AS category_name
FROM BOOK b
JOIN AUTHOR a ON a.author_id = b.author_id
JOIN PUBLISHER p ON p.publisher_id = b.publisher_id
JOIN CATEGORY c ON c.category_id = b.category_id;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO
