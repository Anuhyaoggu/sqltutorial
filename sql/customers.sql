
 
-- create a table customers

--1
CREATE TABLE customers_raw (
    "Index" INT,
    "First Name" VARCHAR,
    "Last Name" VARCHAR,
    "Email" VARCHAR,
    "Phone 1" VARCHAR,
    "Phone 2" VARCHAR,
    "Country" VARCHAR,
    "Subscription Date" VARCHAR
);


--2

 CREATE TABLE customers AS
SELECT * 
FROM customers_raw 
WHERE 1 = 0;

   -- remove index ,

ALTER TABLE Customers DROP COLUMN "Index";

-- phone number should only contain numbers

UPDATE Customers
SET "Phone 1" = replace(regexp_replace("Phone 1", '[^0-9]', ''), 'x', ''),
    "Phone 2" = replace(regexp_replace("Phone 2", '[^0-9]', ''), '-', '');

   -- subscription date yyyy-mm-dd -> dd-mm-yyyy

ALTER TABLE Customers ALTER COLUMN "Subscription Date" TYPE VARCHAR;

UPDATE Customers
SET "Subscription Date" = strftime(CAST("Subscription Date" AS DATE), '%d-%m-%Y');

-- Queries
	-- First subscription user NAME
	-- Last subscription user name 

(
  SELECT "First Name", "Last Name", "Subscription Date"
  FROM Customers
  ORDER BY "Subscription Date" ASC
  LIMIT 1
)
UNION ALL
(
  SELECT "First Name", "Last Name", "Subscription Date"
  FROM Customers
  ORDER BY "Subscription Date" DESC
  LIMIT 1
);

    -- country and number of subscriptions 

SELECT "Country", COUNT(*) AS NumberOfSubscriptions
FROM Customers
GROUP BY "Country"
ORDER BY NumberOfSubscriptions DESC;

    -- email after @, count 

    SELECT 
    regexp_extract("Email", '@(.+)$', 1) AS domain,
    COUNT(*) AS num_users
FROM Customers
GROUP BY domain
ORDER BY num_users DESC
limit 10;

 -- 2022 , every month second subscription 

WITH Ranked AS (
    SELECT 
        "First Name",
        "Last Name",
        strptime("Subscription Date", '%d-%m-%Y') AS sub_date,
        date_part('year', strptime("Subscription Date", '%d-%m-%Y')) AS yr,
        date_part('month', strptime("Subscription Date", '%d-%m-%Y')) AS mon,
        ROW_NUMBER() OVER (
            PARTITION BY date_part('year', strptime("Subscription Date", '%d-%m-%Y')),
                         date_part('month', strptime("Subscription Date", '%d-%m-%Y'))
            ORDER BY strptime("Subscription Date", '%d-%m-%Y') ASC
        ) AS rn
    FROM Customers
    WHERE date_part('year', strptime("Subscription Date", '%d-%m-%Y')) = 2022
)
SELECT "First Name", "Last Name", sub_date
FROM Ranked
WHERE rn = 2
ORDER BY yr, mon;

   
   
