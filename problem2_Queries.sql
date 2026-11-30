USE library_lab4;
GO

-- F2.1 Above the average (scalar subquery)
SELECT title, price,
       (SELECT AVG(price) FROM BOOK) AS average_price
FROM BOOK
WHERE price > (SELECT AVG(price) FROM BOOK)
ORDER BY price DESC, title;
GO

-- F2.2 A: Books never borrowed (NOT EXISTS)
SELECT b.book_id, b.title
FROM BOOK b
WHERE NOT EXISTS (SELECT 1 FROM LOAN l WHERE l.book_id = b.book_id)
ORDER BY b.title;
GO

-- F2.2 B: Members who never borrowed (NOT EXISTS)
SELECT m.member_id, m.name, m.email
FROM MEMBER m
WHERE NOT EXISTS (SELECT 1 FROM LOAN l WHERE l.member_id = m.member_id)
ORDER BY m.name;
GO

-- F2.3 A: Most expensive book in each category (correlated subquery)
SELECT c.name AS category_name, b.title, b.price
FROM BOOK b
JOIN CATEGORY c ON c.category_id = b.category_id
WHERE b.price = (
    SELECT MAX(b2.price) FROM BOOK b2
    WHERE b2.category_id = b.category_id
)
ORDER BY c.name, b.title;
GO

-- F2.3 B: Books more expensive than their own category average
SELECT c.name AS category_name, b.title, b.price,
       (SELECT AVG(b2.price) FROM BOOK b2 WHERE b2.category_id = b.category_id) AS category_average
FROM BOOK b
JOIN CATEGORY c ON c.category_id = b.category_id
WHERE b.price > (SELECT AVG(b2.price) FROM BOOK b2 WHERE b2.category_id = b.category_id)
ORDER BY c.name, b.price DESC;
GO

-- F2.4 A: Average loans per member (including members with zero loans), and members above it
WITH member_loan_counts AS (
    SELECT m.member_id, m.name, COUNT(l.loan_id) AS loans_count
    FROM MEMBER m LEFT JOIN LOAN l ON l.member_id = m.member_id
    GROUP BY m.member_id, m.name
)
SELECT name, loans_count,
       (SELECT AVG(CAST(loans_count AS DECIMAL(10,2))) FROM member_loan_counts) AS average_loans_per_member
FROM member_loan_counts
WHERE loans_count > (SELECT AVG(CAST(loans_count AS DECIMAL(10,2))) FROM member_loan_counts)
ORDER BY loans_count DESC, name;
GO

-- F2.4 B: Authors with at least one book that has been borrowed
SELECT a.author_id, a.name
FROM AUTHOR a
WHERE EXISTS (
    SELECT 1 FROM BOOK b JOIN LOAN l ON l.book_id = b.book_id
    WHERE b.author_id = a.author_id
)
ORDER BY a.name;
GO

-- F2.5 A: Every book, review count, average rating (0 without reviews), and rating label
SELECT b.book_id, b.title, COUNT(r.review_id) AS reviews_count,
       COALESCE(AVG(CAST(r.rating AS DECIMAL(10,2))), 0) AS average_rating,
       CASE
           WHEN COUNT(r.review_id) = 0 THEN 'No review'
           WHEN AVG(CAST(r.rating AS DECIMAL(10,2))) >= 4.5 THEN 'Excellent'
           WHEN AVG(CAST(r.rating AS DECIMAL(10,2))) >= 3.5 THEN 'Good'
           ELSE 'Fair'
       END AS rating_label
FROM BOOK b LEFT JOIN REVIEW r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY average_rating DESC, b.title;
GO

-- F2.5 B: Books whose average rating is above the average of all ratings
SELECT b.book_id, b.title, AVG(CAST(r.rating AS DECIMAL(10,2))) AS average_rating
FROM BOOK b JOIN REVIEW r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(CAST(r.rating AS DECIMAL(10,2))) > (SELECT AVG(CAST(r2.rating AS DECIMAL(10,2))) FROM REVIEW r2)
ORDER BY average_rating DESC;
GO

-- F2.6 A: Countries of authors and publishers, each country once (UNION)
SELECT country FROM AUTHOR
UNION
SELECT country FROM PUBLISHER
ORDER BY country;
GO

-- F2.6 B: Countries that have both an author and a publisher (INTERSECT)
SELECT country FROM AUTHOR
INTERSECT
SELECT country FROM PUBLISHER
ORDER BY country;
GO

-- F2.6 C: Countries that have an author but no publisher (EXCEPT)
SELECT country FROM AUTHOR
EXCEPT
SELECT country FROM PUBLISHER
ORDER BY country;
GO

-- F2.6 D: One list of author and member names with their type
SELECT name, 'Author' AS person_type FROM AUTHOR
UNION ALL
SELECT name, 'Member' AS person_type FROM MEMBER
ORDER BY name, person_type;
GO
