-- a. Create table and insert rows
CREATE TABLE people (name TEXT, width INTEGER, height INTEGER, birthday DATE);
INSERT INTO people (name, width, height, birthday) VALUES 
('Gal', 65, 178, '1991-06-17'),
('Shlomo', 75, 195, '1992-09-17'),
('Dan', 65, 185, '1990-10-17'),
('Tom', 90, 191, '1994-11-17');

-- b. Order by width, then height desc
SELECT name FROM people ORDER BY width ASC, height DESC;

-- c. Average height born between 1990-01-01 and 1993-01-01
SELECT AVG(height) FROM people WHERE birthday BETWEEN '1990-01-01' AND '1993-01-01';

-- d. View table 'proportion' with 'proportion_height'
CREATE VIEW proportion AS
SELECT name, width, height, birthday,
       CAST(height AS REAL) / (SELECT AVG(height) FROM people WHERE birthday BETWEEN '1990-01-01' AND '1993-01-01') AS proportion_height
FROM people
WHERE birthday BETWEEN '1990-01-01' AND '1993-01-01';

-- e. Join view with people, width > 75 and height > 185
SELECT p.name, p.width, p.height, p.birthday, v.proportion_height
FROM people p
LEFT JOIN proportion v ON p.name = v.name
WHERE p.width > 75 AND p.height > 185;