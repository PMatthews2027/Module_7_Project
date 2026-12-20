-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase Two: Initial database schemarun BEFORE adding the unique constraint.
-- 12-18-2026

USE santa_gift_delivery;

-- Confirm data volume before testing.
SELECT 'Continent' AS table_name, COUNT(*) AS row_count FROM Continent
UNION ALL SELECT 'City', COUNT(*) FROM City
UNION ALL SELECT 'Brand', COUNT(*) FROM Brand
UNION ALL SELECT 'Category', COUNT(*) FROM Category
UNION ALL SELECT 'Gift', COUNT(*) FROM Gift
UNION ALL SELECT 'Person', COUNT(*) FROM Person
UNION ALL SELECT 'Wishlist', COUNT(*) FROM Wishlist
UNION ALL SELECT 'Wishlist_Item', COUNT(*) FROM Wishlist_Item
UNION ALL SELECT 'Gift_Delivery', COUNT(*) FROM Gift_Delivery;

-- TEST 1: sp_get_gifts_by_category_age core SELECT.
EXPLAIN ANALYZE
SELECT g.id, g.gift_name, b.brand_name, g.recommended_age, c.category_name
FROM Gift AS g
JOIN Brand AS b ON b.id = g.brand_id
JOIN Category AS c ON c.id = g.category_id
WHERE c.category_name = 'Toy'
  AND g.recommended_age <= 10
ORDER BY g.gift_name;

-- TEST 2: sp_create_wishlist brand lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS brand_id
FROM Brand
WHERE brand_name = 'LEGO';

-- TEST 3: sp_create_wishlist category lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS category_id
FROM Category
WHERE category_name = 'Toy';

-- TEST 4: sp_create_wishlist existing gift lookup.
-- This is the key query affected by the later unique constraint on gift_name.
EXPLAIN ANALYZE
SELECT MIN(id) AS gift_id
FROM Gift
WHERE gift_name = 'Building Blocks Set'
  AND brand_id = 1
  AND recommended_age = 5
  AND category_id = 1;

-- TEST 5: sp_get_gifts_by_continent packing-list query.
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

-- TEST 6: sp_set_eligibility person lookup.
EXPLAIN ANALYZE
SELECT id, age, is_eligible
FROM Person
WHERE id = 1;

-- TEST 7: sp_set_eligibility coal lookup.
EXPLAIN ANALYZE
SELECT MIN(id) AS coal_gift_id
FROM Gift
WHERE gift_name = 'Coal';

-- TEST 8: sp_set_eligibility eligible recipient's age-appropriate requested gifts.
EXPLAIN ANALYZE
SELECT wi.gift_id
FROM Wishlist AS w
JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
JOIN Gift AS g ON g.id = wi.gift_id
WHERE w.person_id = 1
  AND g.recommended_age <= 10
ORDER BY w.created_at DESC, wi.id
LIMIT 3;

-- TEST 9: person-existence check used by wishlist and eligibility procedures.
EXPLAIN ANALYZE
SELECT 1 FROM Person WHERE id = 1 LIMIT 1;

-- TEST 10: current eligibility lookup used during wishlist creation.
EXPLAIN ANALYZE
SELECT is_eligible FROM Person WHERE id = 1;

-- TEST 11: final person/status result returned by sp_set_eligibility.
EXPLAIN ANALYZE
SELECT id, person_name, is_eligible FROM Person WHERE id = 1;

-- TEST 12: most-recent wishlist assignment query used when eligibility becomes true.
EXPLAIN ANALYZE
SELECT wi.gift_id
FROM Wishlist AS w
JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
JOIN Gift AS g ON g.id = wi.gift_id
WHERE w.person_id = 1
  AND g.recommended_age <= 10
ORDER BY w.created_at DESC, wi.id
LIMIT 3;
