-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase One: Synthetic benchmark data for Phase One / Phase Two preparation.
-- 12-18-2026


-- CONTINENT: 7 familiar continents + synthetic benchmark values to reach 1,000.
INSERT INTO Continent (continent_name)
SELECT CASE n
    WHEN 1 THEN 'Africa' WHEN 2 THEN 'Antarctica' WHEN 3 THEN 'Asia'
    WHEN 4 THEN 'Europe' WHEN 5 THEN 'North America'
    WHEN 6 THEN 'Oceania' WHEN 7 THEN 'South America'
    ELSE CONCAT('Benchmark Continent ', LPAD(n, 4, '0')) END
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- CITY: real examples followed by synthetic benchmark cities.
INSERT INTO City (city_name, continent_id)
SELECT CASE n
    WHEN 1 THEN 'Los Angeles' WHEN 2 THEN 'New York' WHEN 3 THEN 'Toronto'
    WHEN 4 THEN 'London' WHEN 5 THEN 'Paris' WHEN 6 THEN 'Tokyo'
    WHEN 7 THEN 'Sydney' WHEN 8 THEN 'Cairo' WHEN 9 THEN 'Sao Paulo'
    WHEN 10 THEN 'Auckland'
    ELSE CONCAT('Benchmark City ', LPAD(n, 4, '0')) END,
    CASE n WHEN 1 THEN 5 WHEN 2 THEN 5 WHEN 3 THEN 5 WHEN 4 THEN 4
         WHEN 5 THEN 4 WHEN 6 THEN 3 WHEN 7 THEN 6 WHEN 8 THEN 1
         WHEN 9 THEN 7 WHEN 10 THEN 6 ELSE 8 + MOD(n - 11, 993) END
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- BRAND: recognizable brands + synthetic brands.
INSERT INTO Brand (brand_name)
SELECT CASE n
    WHEN 1 THEN 'LEGO' WHEN 2 THEN 'Mattel' WHEN 3 THEN 'Hasbro'
    WHEN 4 THEN 'Nintendo' WHEN 5 THEN 'Sony' WHEN 6 THEN 'Crayola'
    WHEN 7 THEN 'Fisher-Price' WHEN 8 THEN 'Scholastic'
    ELSE CONCAT('Benchmark Brand ', LPAD(n, 4, '0')) END
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- CATEGORY: common gift categories + synthetic categories.
INSERT INTO Category (category_name)
SELECT CASE n
    WHEN 1 THEN 'Toy' WHEN 2 THEN 'Book' WHEN 3 THEN 'Clothes'
    WHEN 4 THEN 'Skin-care' WHEN 5 THEN 'Game' WHEN 6 THEN 'Art Supplies'
    WHEN 7 THEN 'Electronics' WHEN 8 THEN 'Sports' WHEN 9 THEN 'Puzzle'
    WHEN 10 THEN 'Music' WHEN 11 THEN 'Outdoor' WHEN 12 THEN 'Educational'
    ELSE CONCAT('Benchmark Category ', LPAD(n, 4, '0')) END
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- GIFT: 1,000 options. Gift ID 1 is coal for ineligible recipients.
INSERT INTO Gift (gift_name, brand_id, recommended_age, category_id)
SELECT CASE n
    WHEN 1 THEN 'Coal' WHEN 2 THEN 'Building Blocks Set'
    WHEN 3 THEN 'Children''s Adventure Book' WHEN 4 THEN 'Art Marker Set'
    WHEN 5 THEN 'Classic Board Game' WHEN 6 THEN 'Plush Teddy Bear'
    WHEN 7 THEN 'Science Experiment Kit' WHEN 8 THEN 'Wireless Headphones'
    WHEN 9 THEN 'Soccer Ball' WHEN 10 THEN 'Wooden Puzzle'
    ELSE CONCAT('Benchmark Gift ', LPAD(n, 4, '0')) END,
    n,
    CASE WHEN n = 1 THEN 0 ELSE 3 + MOD(n, 16) END,
    CASE n WHEN 1 THEN 1 WHEN 2 THEN 1 WHEN 3 THEN 2 WHEN 4 THEN 6
         WHEN 5 THEN 5 WHEN 6 THEN 1 WHEN 7 THEN 12 WHEN 8 THEN 7
         WHEN 9 THEN 8 WHEN 10 THEN 9 ELSE n END
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- PERSON: 1,000 recipients. Every tenth person is ineligible.
INSERT INTO Person (person_name, street_address, age, city_id, is_eligible)
SELECT CASE n WHEN 1 THEN 'Alex Rivera' WHEN 2 THEN 'Jordan Lee'
    WHEN 3 THEN 'Morgan Patel' WHEN 4 THEN 'Taylor Chen'
    ELSE CONCAT('Recipient ', LPAD(n, 4, '0')) END,
    CONCAT(100 + n, ' Example Street'),
    3 + MOD(n, 16),
    n,
    IF(MOD(n, 10) = 0, FALSE, TRUE)
FROM (
    SELECT ones.d + (tens.d * 10) + (hundreds.d * 100) + 1 AS n
    FROM
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS ones
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS tens
    CROSS JOIN
        (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
         UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
         UNION ALL SELECT 8 UNION ALL SELECT 9) AS hundreds
) AS seq;

-- One wish list per person.
INSERT INTO Wishlist (person_id)
SELECT id FROM Person ORDER BY id;

-- Three requested gift options per wish list.
INSERT INTO Wishlist_Item (wishlist_id, gift_id)
SELECT w.id, 2 + MOD((w.id * 3 + offsets.n), 999)
FROM Wishlist AS w
CROSS JOIN (
    SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2
) AS offsets;

-- Delivery records: eligible recipients get three requested gifts;
-- ineligible recipients get coal only (2,800 delivery rows total).
INSERT INTO Gift_Delivery (person_id, gift_id, delivery_status)
SELECT p.id, wi.gift_id, 'PENDING'
FROM Person AS p
JOIN Wishlist AS w ON w.person_id = p.id
JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
WHERE p.is_eligible = TRUE
UNION ALL
SELECT p.id, 1, 'PENDING'
FROM Person AS p
WHERE p.is_eligible = FALSE;

-- Verification: every table must contain at least 1,000 rows.
SELECT 'Continent' AS table_name, COUNT(*) AS row_count FROM Continent
UNION ALL SELECT 'City', COUNT(*) FROM City
UNION ALL SELECT 'Brand', COUNT(*) FROM Brand
UNION ALL SELECT 'Category', COUNT(*) FROM Category
UNION ALL SELECT 'Gift', COUNT(*) FROM Gift
UNION ALL SELECT 'Person', COUNT(*) FROM Person
UNION ALL SELECT 'Wishlist', COUNT(*) FROM Wishlist
UNION ALL SELECT 'Wishlist_Item', COUNT(*) FROM Wishlist_Item
UNION ALL SELECT 'Gift_Delivery', COUNT(*) FROM Gift_Delivery;
