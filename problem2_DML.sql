USE library_lab4;
GO

-- Lab 5 Part II seed data. Safe to run repeatedly.
-- Resolve BOOK and MEMBER by their actual values instead of assuming identity IDs.
-- This prevents reviews from being attached to the wrong rows if identity values differ.
DECLARE @ReviewSeed TABLE (
    book_title NVARCHAR(255),
    member_email NVARCHAR(255),
    rating INT,
    review_date DATE
);

INSERT INTO @ReviewSeed (book_title, member_email, rating, review_date)
VALUES
('Palace Walk', 'ahmed@gmail.com', 5, '2025-10-01'),
('Palace Walk', 'mohamed@gmail.com', 4, '2025-10-02'),
('Midaq Alley', 'mohamed@gmail.com', 3, '2025-10-03'),
('Children of the Alley', 'sara@gmail.com', 4, '2025-10-04'),
('Murder on the Orient Express', 'mariam@gmail.com', 2, '2025-10-05'),
('And Then There Were None', 'ahmed@gmail.com', 5, '2025-10-06'),
('Death on the Nile', 'mohamed@gmail.com', 4, '2025-10-07'),
('One Hundred Years of Solitude', 'sara@gmail.com', 3, '2025-10-08');

INSERT INTO REVIEW (book_id, member_id, rating, review_date)
SELECT b.book_id, m.member_id, s.rating, s.review_date
FROM @ReviewSeed s
INNER JOIN BOOK b ON b.title = s.book_title
INNER JOIN MEMBER m ON m.email = s.member_email
WHERE NOT EXISTS (
    SELECT 1 FROM REVIEW r
    WHERE r.book_id = b.book_id AND r.member_id = m.member_id
);
GO

SELECT r.review_id, b.title, m.name AS member_name, r.rating, r.review_date
FROM REVIEW r
INNER JOIN BOOK b ON b.book_id = r.book_id
INNER JOIN MEMBER m ON m.member_id = r.member_id
ORDER BY r.review_id;
GO
