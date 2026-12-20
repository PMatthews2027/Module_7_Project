-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase Two: AFTER-CONSTRAINT TESTS: run after 05_add_unique_constraint.sql.
-- 12-18-2026

-- Run the same test statements and use the same parameter values as baseline.
USE santa_gift_delivery;

-- TEST 1: gift search by category and age.
EXPLAIN ANALYZE
SELECT g.id, g.gift_name, b.brand_name, g.recommended_age, c.category_name
FROM Gift AS g
JOIN Brand AS b ON b.id = g.brand_id
JOIN Category AS c ON c.id = g.category_id
WHERE c.category_name = 'Toy'
  AND g.recommended_age <= 10
ORDER BY g.gift_name;

-- TEST 2: brand lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS brand_id FROM Brand WHERE brand_name = 'LEGO';

-- TEST 3: category lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS category_id FROM Category WHERE category_name = 'Toy';

-- TEST 4: existing gift lookup (the most directly affected query).
EXPLAIN ANALYZE
SELECT MIN(id) AS gift_id
FROM Gift
WHERE gift_name = 'Building Blocks Set'
  AND brand_id = 1
  AND recommended_age = 5
  AND category_id = 1;

-- TEST 5: continent packing list.
EXPLAIN ANALYZE
SELECT co.continent_name, ci.city_name, g.gift_name,
       p.person_name, gd.delivery_status
FROM Gift_Delivery AS gd
JOIN Person AS p ON p.id = gd.person_id
JOIN City AS ci ON ci.id = p.city_id
JOIN Continent AS co ON co.id = ci.continent_id
JOIN Gift AS g ON g.id = gd.gift_id
WHERE co.continent_name = 'North America'
ORDER BY ci.city_name, g.gift_name;

-- TEST 6: person lookup.
EXPLAIN ANALYZE
SELECT id, age, is_eligible FROM Person WHERE id = 1;

-- TEST 7: coal lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS coal_gift_id FROM Gift WHERE gift_name = 'Coal';

-- TEST 8: age-appropriate wishlist gifts.
EXPLAIN ANALYZE
SELECT wi.gift_id
FROM Wishlist AS w
JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
JOIN Gift AS g ON g.id = wi.gift_id
WHERE w.person_id = 1
  AND g.recommended_age <= 10
ORDER BY w.created_at DESC, wi.id
LIMIT 3;

-- Confirm the unique index is present after testing.
SHOW INDEX FROM Gift;

-- TEST 9: person-existence check.
EXPLAIN ANALYZE
SELECT 1 FROM Person WHERE id = 1 LIMIT 1;

-- TEST 10: current eligibility lookup.
EXPLAIN ANALYZE
SELECT is_eligible FROM Person WHERE id = 1;

-- TEST 11: final person/status result.
EXPLAIN ANALYZE
SELECT id, person_name, is_eligible FROM Person WHERE id = 1;

-- TEST 12: most-recent wishlist assignment query.
EXPLAIN ANALYZE
SELECT wi.gift_id
FROM Wishlist AS w
JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
JOIN Gift AS g ON g.id = wi.gift_id
WHERE w.person_id = 1
  AND g.recommended_age <= 10
ORDER BY w.created_at DESC, wi.id
LIMIT 3;
