# 🎵 Music Store Data Analysis SQL Project

A relational database and analytical querying project built around the `MUSIC` schema (`11` tables loaded via CSV), featuring three progressive query sets (**Easy**, **Moderate**, and **Advanced**) covering employees, customers, invoices, tracks, albums, artists, and genres[cite: 1, 2].

---

## 📌 Executive Summary & Key Insights

- **Relational Schema & Ingestion:** Creates the `MUSIC` database with `11` tables (`employee`, `customer`, `invoice`, `invoice_line`, `playlist`, `playlist_track`, `track`, `album`, `artist`, `media_type`, and `genre`) and foreign-key relationships, populated via `LOAD DATA INFILE` from `C:/SQL/*.csv`[cite: 1].
- **Easy Analytics (Set 1):** Identifies top-ranked employee job titles, invoice volume by billing country, top 3 invoice totals, highest-revenue billing city, and highest-spending customer[cite: 1, 2].
- **Moderate Analytics (Set 2):** Filters Rock music listeners ordered alphabetically by email, ranks the top 10 Rock artists by track count, and lists tracks longer than the average song length in milliseconds[cite: 1, 2].
- **Advanced Analytics (Set 3):** Explores customer invoice counts, Rock spending per customer, largest albums by track count, top-earning artists and tracks, and genre revenue rankings[cite: 1, 2].

---

## 🛠️ Tech Stack & Analytical Workflow

- **Database & Querying:** SQL (MySQL-style syntax) using `CREATE DATABASE`, `CREATE TABLE` with `PRIMARY KEY` and `FOREIGN KEY` constraints, `LOAD DATA INFILE`, multi-table `INNER JOIN`s, `GROUP BY`, `ORDER BY`, `LIMIT`, and scalar subqueries (`AVG`)[cite: 1].
- **Schema Setup & Data Loading:** Builds all 11 tables with `SET SESSION sql_mode ='';` and bulk-loads CSV datasets from `C:/SQL/`[cite: 1].
- **Tiered Business Analysis:** Organizes queries across three difficulty tiers—from single-table rankings and aggregations to multi-join genre filtering, duration comparisons, and revenue/purchase breakdowns[cite: 1, 2].

---

## 📈 Step-by-Step Questions & SQL Queries

### Set 1 — Easy

- **Q1.1 — Senior-Most Employee by Job Title:** Who is the senior-most employee based on job title?[cite: 1, 2]
  ```sql
  SELECT first_name, last_name, title
  FROM employee
  ORDER BY title ASC
  LIMIT 1;
  ```

- **Q1.2 — Invoices by Country:** Which countries have the most invoices?[cite: 1, 2]
  ```sql
  SELECT billing_country, COUNT(*) AS invoice_count
  FROM invoice
  GROUP BY billing_country
  ORDER BY invoice_count DESC;
  ```

- **Q1.3 — Top 3 Invoice Totals:** What are the top 3 values of total invoice?[cite: 1, 2]
  ```sql
  SELECT total
  FROM invoice
  ORDER BY total DESC
  LIMIT 3;
  ```

- **Q1.4 — Highest-Revenue City for Music Festival:** Which city has the best customers (highest sum of invoice totals)? Return the city name and total revenue[cite: 1, 2].
  ```sql
  SELECT billing_city, SUM(total) AS total_revenue
  FROM invoice
  GROUP BY billing_city
  ORDER BY total_revenue DESC
  LIMIT 1;
  ```

- **Q1.5 — Best Customer by Total Spend:** Who is the customer who has spent the most money overall?[cite: 1, 2]
  ```sql
  SELECT c.first_name, c.last_name, SUM(i.total) AS total_spent
  FROM customer c
  JOIN invoice i ON c.customer_id = i.customer_id
  GROUP BY c.customer_id
  ORDER BY total_spent DESC
  LIMIT 1;
  ```

### Set 2 — Moderate

- **Q2.1 — Rock Music Listeners Ordered by Email:** Return the email, first name, last name, and genre of all Rock music listeners, ordered alphabetically by email[cite: 1, 2]. *(Note: Remove the trailing `!` character at the end of the `JOIN track` line before running in SQL.)*
  ```sql
  SELECT DISTINCT c.email, c.first_name, c.last_name, g.name AS genre
  FROM customer c
  JOIN invoice i ON c.customer_id = i.customer_id
  JOIN invoice_line il ON i.invoice_id = il.invoice_id
  JOIN track t ON il.track_id = t.track_id
  JOIN genre g ON t.genre_id = g.genre_id
  WHERE g.name = 'Rock'
  ORDER BY c.email ASC;
  ```

- **Q2.2 — Top 10 Rock Artists by Track Count:** Return the artist name and total track count of the top 10 Rock artists[cite: 1, 2]. *(Note: Remove the trailing `!` character at the end of the `JOIN genre` line before running in SQL.)*
  ```sql
  SELECT ar.name AS artist_name, COUNT(t.track_id) AS track_count
  FROM artist ar
  JOIN album al ON ar.artist_id = al.artist_id
  JOIN track t ON al.album_id = t.album_id
  JOIN genre g ON t.genre_id = g.genre_id
  WHERE g.name = 'Rock'
  GROUP BY ar.artist_id
  ORDER BY track_count DESC
  LIMIT 10;
  ```

- **Q2.3 — Tracks Longer Than Average Song Length:** Return all track names and `milliseconds` with song length greater than the average song length, ordered from longest to shortest[cite: 1, 2].
  ```sql
  SELECT name, milliseconds
  FROM track
  WHERE milliseconds > (SELECT AVG(milliseconds) FROM track)
  ORDER BY milliseconds DESC;
  ```

### Set 3 — Advanced & Additional Store Queries

- **Q3.1 — Customer With Most Invoices:** Find the customer with the highest count of invoices[cite: 1].
  ```sql
  SELECT c.first_name, c.last_name, COUNT(i.invoice_id) AS invoice_count
  FROM customer c
  JOIN invoice i ON c.customer_id = i.customer_id
  GROUP BY c.customer_id
  ORDER BY invoice_count DESC
  LIMIT 1;
  ```

- **Q3.2 — Top Customer Spending on Rock Music:** Find the customer who spent the most (`unit_price * quantity`) on `Rock` tracks[cite: 1]. *(Note: Remove the trailing `!` character at the end of `WHERE g.name = 'Rock'` before running in SQL.)*
  ```sql
  SELECT c.first_name, c.last_name, SUM(il.unit_price * il.quantity) AS total_spent
  FROM customer c
  JOIN invoice i ON c.customer_id = i.customer_id
  JOIN invoice_line il ON i.invoice_id = il.invoice_id
  JOIN track t ON il.track_id = t.track_id
  JOIN genre g ON t.genre_id = g.genre_id
  WHERE g.name = 'Rock'
  GROUP BY c.customer_id
  ORDER BY total_spent DESC
  LIMIT 1;
  ```

- **Q3.3 — Album With Most Tracks:** Find the album title with the highest number of tracks[cite: 1].
  ```sql
  SELECT al.title AS album_title, COUNT(t.track_id) AS track_count
  FROM album al
  JOIN track t ON al.album_id = t.album_id
  GROUP BY al.album_id
  ORDER BY track_count DESC
  LIMIT 1;
  ```

- **Q3.4 — Highest-Revenue Artist:** Find the artist generating the highest total sales revenue (`unit_price * quantity`)[cite: 1].
  ```sql
  SELECT ar.name AS artist_name, SUM(il.unit_price * il.quantity) AS total_revenue
  FROM artist ar
  JOIN album al ON ar.artist_id = al.artist_id
  JOIN track t ON al.album_id = t.album_id
  JOIN invoice_line il ON t.track_id = il.track_id
  GROUP BY ar.artist_id
  ORDER BY total_revenue DESC
  LIMIT 1;
  ```

- **Q3.5 — Most Purchased Track:** Find the track with the highest purchase count in `invoice_line`[cite: 1].
  ```sql
  SELECT t.name AS track_name, COUNT(il.quantity) AS purchase_count
  FROM track t
  JOIN invoice_line il ON t.track_id = il.track_id
  GROUP BY t.track_id
  ORDER BY purchase_count DESC
  LIMIT 1;
  ```

- **Q3.6 — Revenue by Genre:** Rank all music genres by total sales revenue (`unit_price * quantity`) from highest to lowest[cite: 1].
  ```sql
  SELECT g.name AS genre_name, SUM(il.unit_price * il.quantity) AS total_revenue
  FROM genre g
  JOIN track t ON g.genre_id = t.genre_id
  JOIN invoice_line il ON t.track_id = il.track_id
  GROUP BY g.genre_id
  ORDER BY total_revenue DESC;
  ```

---

## 📋 Conclusion

This **Music Store Data Analysis** SQL project demonstrates end-to-end relational schema creation, CSV data loading, multi-table joins, and business reporting across customers, employees, catalog items, and sales performance[cite: 1, 2]. Structuring queries from basic aggregations to genre- and revenue-level breakdowns gives clear insights into store demand and top-performing music segments[cite: 1, 2].
