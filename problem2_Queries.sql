USE library;

-- F2.1 Books that cost more than the average price of the library
SELECT title, price,
       (SELECT ROUND(AVG(price), 2) FROM book_details) AS average_price
FROM book_details
WHERE price > (SELECT AVG(price) FROM book_details)
ORDER BY price DESC;

-- F2.2 (a) Books that were never borrowed
SELECT b.book_id, b.title
FROM book b
WHERE NOT EXISTS (SELECT * FROM loan l
                  WHERE l.book_id = b.book_id);

-- F2.2 (b) Members who never borrowed a book
SELECT m.member_id, m.name, m.email
FROM member m
WHERE NOT EXISTS (SELECT * FROM loan l
                  WHERE l.member_id = m.member_id);

-- F2.3 (a) The most expensive book of each category
SELECT bd.category, bd.title, bd.price
FROM book_details bd
WHERE bd.price = (SELECT MAX(x.price)
                  FROM book_details x
                  WHERE x.category_id = bd.category_id)
ORDER BY bd.category;

-- F2.3 (b) Books that cost more than the average price of their own category
SELECT bd.category, bd.title, bd.price,
       (SELECT ROUND(AVG(x.price), 2)
        FROM book_details x
        WHERE x.category_id = bd.category_id) AS category_average
FROM book_details bd
WHERE bd.price > (SELECT AVG(x.price)
                  FROM book_details x
                  WHERE x.category_id = bd.category_id)
ORDER BY bd.category, bd.price DESC;

-- F2.4 (a) Average number of loans per member (members with 0 loans count too)
SELECT ROUND(AVG(t.loans), 2) AS average_loans_per_member
FROM (SELECT m.member_id, COUNT(l.loan_id) AS loans
      FROM member m
      LEFT JOIN loan l ON l.member_id = m.member_id
      GROUP BY m.member_id) t;

-- F2.4 (a) Members who have more loans than this average
SELECT t.member_id, t.name, t.loans
FROM (SELECT m.member_id, m.name, COUNT(l.loan_id) AS loans
      FROM member m
      LEFT JOIN loan l ON l.member_id = m.member_id
      GROUP BY m.member_id, m.name) t
WHERE t.loans > (SELECT AVG(c.loans)
                 FROM (SELECT COUNT(l.loan_id) AS loans
                       FROM member m
                       LEFT JOIN loan l ON l.member_id = m.member_id
                       GROUP BY m.member_id) c)
ORDER BY t.loans DESC, t.name;

-- F2.4 (b) Authors who have at least one book that was borrowed
SELECT a.author_id, a.name, a.country
FROM author a
WHERE EXISTS (SELECT * FROM book b
              JOIN loan l ON l.book_id = b.book_id
              WHERE b.author_id = a.author_id)
ORDER BY a.name;

-- F2.5 (a) Every book with its number of reviews, average rating and label
SELECT b.book_id, b.title,
       COUNT(r.review_id) AS reviews,
       COALESCE(ROUND(AVG(r.rating), 2), 0) AS average_rating,
       CASE
           WHEN COUNT(r.review_id) = 0 THEN 'No review'
           WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
           WHEN AVG(r.rating) >= 3.5 THEN 'Good'
           ELSE 'Fair'
       END AS label
FROM book b
LEFT JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY average_rating DESC, b.title;

-- F2.5 (b) Books whose average rating is higher than the average of all the ratings
SELECT b.book_id, b.title,
       ROUND(AVG(r.rating), 2) AS average_rating,
       (SELECT ROUND(AVG(rating), 2) FROM review) AS all_ratings_average
FROM book b
JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY average_rating DESC, b.title;

-- F2.6 (a) Countries of the authors and of the publishers (each country once)
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (b) Countries that have both an author and a publisher
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (c) Countries that have an author but no publisher
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country;

-- F2.6 (d) Authors and members in one list
SELECT name, 'Author' AS type FROM author
UNION
SELECT name, 'Member' AS type FROM member
ORDER BY name;
