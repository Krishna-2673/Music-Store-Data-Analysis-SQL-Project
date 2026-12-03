CREATE DATABASE MUSIC;
USE MUSIC;

CREATE TABLE employee (
    employee_id INT PRIMARY KEY,
    last_name VARCHAR(15) NOT NULL,
    first_name VARCHAR(15) NOT NULL,
    title VARCHAR(15) NOT NULL,
    reports_to INT NOT NULL,
    birthdate VARCHAR(15) NOT NULL,
    hire_date VARCHAR(15) NOT NULL,
    address VARCHAR(35) NOT NULL,
    city VARCHAR(15) NOT NULL,
    state VARCHAR(15) NOT NULL,
    country VARCHAR(15) NOT NULL,
    postal_code INT(15) NOT NULL,
    phone INT(11) NOT NULL,
    fax VARCHAR(15) NOT NULL,
    email VARCHAR(15) NOT NULL
);

CREATE TABLE customer (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(15) NOT NULL,
    last_name VARCHAR(15) NOT NULL,
    company VARCHAR(15) NOT NULL,
    address VARCHAR(35) NOT NULL,
    city VARCHAR(15) NOT NULL,
    state VARCHAR(15) NOT NULL,
    country VARCHAR(15) NOT NULL,
    postal_code INT NOT NULL,
    phone INT NOT NULL,
    fax VARCHAR(15) NOT NULL,
    email VARCHAR(15) NOT NULL,
    support_rep_id INT,
    FOREIGN KEY (support_rep_id) REFERENCES employee (employee_id)
);

CREATE TABLE invoice (
    invoice_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    invoice_date VARCHAR(15) NOT NULL,
    billing_address VARCHAR(35) NOT NULL,
    billing_city VARCHAR(15) NOT NULL,
    billing_state VARCHAR(15) NOT NULL,
    billing_country VARCHAR(15) NOT NULL,
    billing_postal_code INT NOT NULL,
    total REAL,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

CREATE TABLE invoice_line (
    invoice_line_id INT PRIMARY KEY,
    invoice_id INT NOT NULL,
    track_id INT NOT NULL,
    unit_price REAL,
    quantity INT NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoice (invoice_id)
);

CREATE TABLE playlist (
    playlist_id INT PRIMARY KEY,
    name VARCHAR(15) NOT NULL
);

CREATE TABLE playlist_track(
    playlist_id INT NOT NULL,
    track_id INT NOT NULL,
    FOREIGN KEY (playlist_id) REFERENCES playlist (playlist_id)
);

CREATE TABLE track (
    track_id INT PRIMARY KEY,
    name VARCHAR(15) NOT NULL,
    album_id INT NOT NULL,
    media_type_id INT NOT NULL,
    genre_id INT NOT NULL,
    composer VARCHAR(15) NOT NULL,
    milliseconds INT NOT NULL,
    bytes INT NOT NULL,
    unit_price REAL,
    FOREIGN KEY (media_type_id) REFERENCES media_type (media_type_id),
    FOREIGN KEY (genre_id) REFERENCES genre (genre_id)
);

CREATE TABLE album (
    album_id INT PRIMARY KEY,
    title VARCHAR(15) NOT NULL,
    artist_id INT NOT NULL
);

CREATE TABLE artist (
    artist_id INT PRIMARY KEY,
    name VARCHAR(15) NOT NULL
);

CREATE TABLE media_type (
    media_type_id INT PRIMARY KEY,
    name VARCHAR(15) NOT NULL
);

CREATE TABLE genre (
    genre_id INT PRIMARY KEY,
    name VARCHAR(15) NOT NULL
);

SET SESSION sql_mode ='';

load data infile
'C:/SQL/employee.csv'
into table employee 
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/customer.csv'
into table customer 
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/invoice.csv'
into table invoice 
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/playlist.csv'
into table playlist 
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/artist.csv'
into table artist 
FIELDS TERMINATED BY ','              
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/media_type.csv'
into table media_type
FIELDS TERMINATED BY ','                    
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/genre.csv'
into table genre 
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


load data infile
'C:/SQL/playlist_track.csv'
into table playlist_track
FIELDS TERMINATED BY ','                       
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/track.csv'
into table track                        
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/album.csv'
into table album 
FIELDS TERMINATED BY ','              
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

load data infile
'C:/SQL/invoice_line.csv'
into table invoice_line         
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'                    
IGNORE 1 ROWS;

#set1

SELECT first_name, last_name, title
FROM employee
ORDER BY title ASC
LIMIT 1;

SELECT billing_country, COUNT(*) AS invoice_count
FROM invoice
GROUP BY billing_country
ORDER BY invoice_count DESC;

SELECT total
FROM invoice
ORDER BY total DESC
LIMIT 3;

SELECT billing_city, SUM(total) AS total_revenue
FROM invoice
GROUP BY billing_city
ORDER BY total_revenue DESC
LIMIT 1;

SELECT c.first_name, c.last_name, SUM(i.total) AS total_spent
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 1;

#set2

SELECT DISTINCT c.email, c.first_name, c.last_name, g.name AS genre
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id                                                  !
JOIN genre g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email ASC;

SELECT ar.name AS artist_name, COUNT(t.track_id) AS track_count
FROM artist ar
JOIN album al ON ar.artist_id = al.artist_id
JOIN track t ON al.album_id = t.album_id
JOIN genre g ON t.genre_id = g.genre_id                                                   !
WHERE g.name = 'Rock'
GROUP BY ar.artist_id
ORDER BY track_count DESC
LIMIT 10;

SELECT name, milliseconds
FROM track
WHERE milliseconds > (SELECT AVG(milliseconds) FROM track)
ORDER BY milliseconds DESC;

#set 3

SELECT c.first_name, c.last_name, COUNT(i.invoice_id) AS invoice_count
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY invoice_count DESC
LIMIT 1;

SELECT c.first_name, c.last_name, SUM(il.unit_price * il.quantity) AS total_spent
FROM customer c
JOIN invoice i ON c.customer_id = i.customer_id
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id
JOIN genre g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'                                                         !
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 1;

SELECT al.title AS album_title, COUNT(t.track_id) AS track_count
FROM album al
JOIN track t ON al.album_id = t.album_id
GROUP BY al.album_id
ORDER BY track_count DESC
LIMIT 1;

SELECT ar.name AS artist_name, SUM(il.unit_price * il.quantity) AS total_revenue
FROM artist ar
JOIN album al ON ar.artist_id = al.artist_id
JOIN track t ON al.album_id = t.album_id
JOIN invoice_line il ON t.track_id = il.track_id
GROUP BY ar.artist_id
ORDER BY total_revenue DESC
LIMIT 1;


SELECT t.name AS track_name, COUNT(il.quantity) AS purchase_count
FROM track t
JOIN invoice_line il ON t.track_id = il.track_id
GROUP BY t.track_id
ORDER BY purchase_count DESC
LIMIT 1;


SELECT g.name AS genre_name, SUM(il.unit_price * il.quantity) AS total_revenue
FROM genre g
JOIN track t ON g.genre_id = t.genre_id
JOIN invoice_line il ON t.track_id = il.track_id
GROUP BY g.genre_id
ORDER BY total_revenue DESC;
