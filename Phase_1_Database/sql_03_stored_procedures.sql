-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase One: Required stored procedures
-- 12-18-2026
USE santa_gift_delivery;

DROP PROCEDURE IF EXISTS sp_get_gifts_by_category_age;
DROP PROCEDURE IF EXISTS sp_create_wishlist;
DROP PROCEDURE IF EXISTS sp_get_gifts_by_continent;
DROP PROCEDURE IF EXISTS sp_set_eligibility;

DELIMITER $$

-- Returns gifts in a category whose recommended age is at or below
-- the recipient's age.
CREATE PROCEDURE sp_get_gifts_by_category_age(
    IN p_category_name VARCHAR(100),
    IN p_age INT
)
BEGIN
    IF p_category_name IS NULL OR TRIM(p_category_name) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Category name is required';
    END IF;

    IF p_age IS NULL OR p_age < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Age must be zero or greater';
    END IF;

    SELECT
        g.id,
        g.gift_name,
        b.brand_name,
        g.recommended_age,
        c.category_name
    FROM Gift AS g
    JOIN Brand AS b ON b.id = g.brand_id
    JOIN Category AS c ON c.id = g.category_id
    WHERE c.category_name = p_category_name
      AND g.recommended_age <= p_age
    ORDER BY g.gift_name, g.id;
END$$

-- Creates a wish list from a JSON array. Each item must contain:
-- gift_name, brand_name, recommended_age, category_name.
-- Missing brand/category/gift records are inserted as needed.
CREATE PROCEDURE sp_create_wishlist(
    IN p_person_id INT,
    IN p_gifts JSON
)
BEGIN
    DECLARE v_wishlist_id INT DEFAULT NULL;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_gift_name VARCHAR(200);
    DECLARE v_brand_name VARCHAR(150);
    DECLARE v_age INT;
    DECLARE v_category_name VARCHAR(100);
    DECLARE v_brand_id INT DEFAULT NULL;
    DECLARE v_category_id INT DEFAULT NULL;
    DECLARE v_gift_id INT DEFAULT NULL;
    DECLARE v_is_eligible BOOLEAN DEFAULT NULL;

    -- Any SQL error after the transaction begins rolls back all changes.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_person_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM Person WHERE id = p_person_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Person does not exist';
    END IF;

    IF p_gifts IS NULL OR JSON_TYPE(p_gifts) <> 'ARRAY' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'p_gifts must be a JSON array';
    END IF;

    SET v_count = JSON_LENGTH(p_gifts);
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Wish list must contain at least one gift';
    END IF;

    START TRANSACTION;

    INSERT INTO Wishlist (person_id) VALUES (p_person_id);
    SET v_wishlist_id = LAST_INSERT_ID();

    WHILE v_i < v_count DO
        -- Require all four fields before attempting conversions/inserts.
        IF JSON_TYPE(JSON_EXTRACT(p_gifts, CONCAT('$[', v_i, ']'))) <> 'OBJECT'
           OR JSON_CONTAINS_PATH(
                p_gifts, 'all',
                CONCAT('$[', v_i, '].gift_name'),
                CONCAT('$[', v_i, '].brand_name'),
                CONCAT('$[', v_i, '].recommended_age'),
                CONCAT('$[', v_i, '].category_name')
           ) = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Each gift must be an object with gift_name, brand_name, recommended_age, and category_name';
        END IF;

        SET v_gift_name = TRIM(JSON_UNQUOTE(JSON_EXTRACT(
            p_gifts, CONCAT('$[', v_i, '].gift_name')
        )));
        SET v_brand_name = TRIM(JSON_UNQUOTE(JSON_EXTRACT(
            p_gifts, CONCAT('$[', v_i, '].brand_name')
        )));
        SET v_category_name = TRIM(JSON_UNQUOTE(JSON_EXTRACT(
            p_gifts, CONCAT('$[', v_i, '].category_name')
        )));

        IF COALESCE(JSON_TYPE(JSON_EXTRACT(
            p_gifts, CONCAT('$[', v_i, '].recommended_age')
        )), 'MISSING') NOT IN ('INTEGER', 'UNSIGNED')
           OR CAST(JSON_UNQUOTE(JSON_EXTRACT(
                p_gifts, CONCAT('$[', v_i, '].recommended_age')
           )) AS SIGNED) < 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'recommended_age must be a non-negative integer';
        END IF;

        SET v_age = CAST(JSON_UNQUOTE(JSON_EXTRACT(
            p_gifts, CONCAT('$[', v_i, '].recommended_age')
        )) AS SIGNED);

        IF v_gift_name IS NULL OR v_gift_name = ''
           OR v_brand_name IS NULL OR v_brand_name = ''
           OR v_category_name IS NULL OR v_category_name = ''
           OR v_age < 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Gift name, brand, category, and a valid age are required';
        END IF;

        IF CHAR_LENGTH(v_gift_name) > 200
           OR CHAR_LENGTH(v_brand_name) > 150
           OR CHAR_LENGTH(v_category_name) > 100 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'A gift, brand, or category name exceeds the database column length';
        END IF;

        SET v_brand_id = NULL;
        SELECT MIN(id) INTO v_brand_id
        FROM Brand
        WHERE brand_name = v_brand_name;

        IF v_brand_id IS NULL THEN
            INSERT INTO Brand (brand_name) VALUES (v_brand_name);
            SET v_brand_id = LAST_INSERT_ID();
        END IF;

        SET v_category_id = NULL;
        SELECT MIN(id) INTO v_category_id
        FROM Category
        WHERE category_name = v_category_name;

        IF v_category_id IS NULL THEN
            INSERT INTO Category (category_name) VALUES (v_category_name);
            SET v_category_id = LAST_INSERT_ID();
        END IF;

        SET v_gift_id = NULL;
        SELECT MIN(id) INTO v_gift_id
        FROM Gift
        WHERE gift_name = v_gift_name
          AND brand_id = v_brand_id
          AND recommended_age = v_age
          AND category_id = v_category_id;

        IF v_gift_id IS NULL THEN
            INSERT INTO Gift (
                gift_name, brand_id, recommended_age, category_id
            )
            VALUES (
                v_gift_name, v_brand_id, v_age, v_category_id
            );
            SET v_gift_id = LAST_INSERT_ID();
        END IF;

        INSERT INTO Wishlist_Item (wishlist_id, gift_id)
        VALUES (v_wishlist_id, v_gift_id);

        SET v_i = v_i + 1;
    END WHILE;

    -- Replace only pending assignments. Completed deliveries are preserved.
    DELETE FROM Gift_Delivery
    WHERE person_id = p_person_id
      AND delivery_status = 'PENDING';

    SELECT is_eligible INTO v_is_eligible
    FROM Person
    WHERE id = p_person_id;

    IF v_is_eligible = TRUE THEN
        INSERT INTO Gift_Delivery (
            person_id, gift_id, delivery_status
        )
        SELECT p_person_id, wi.gift_id, 'PENDING'
        FROM Wishlist_Item AS wi
        JOIN Gift AS g ON g.id = wi.gift_id
        JOIN Person AS p ON p.id = p_person_id
        WHERE wi.wishlist_id = v_wishlist_id
          AND g.recommended_age <= p.age
        ORDER BY wi.id
        LIMIT 3;
    ELSE
        SELECT MIN(id) INTO v_gift_id
        FROM Gift
        WHERE gift_name = 'Coal';

        IF v_gift_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Coal gift option is missing; load the sample gift data first';
        END IF;

        INSERT INTO Gift_Delivery (
            person_id, gift_id, delivery_status
        )
        VALUES (p_person_id, v_gift_id, 'PENDING');
    END IF;

    COMMIT;
    SELECT v_wishlist_id AS wishlist_id;
END$$

-- Returns the packing list for one continent, ordered by city and gift.
CREATE PROCEDURE sp_get_gifts_by_continent(
    IN p_continent_name VARCHAR(100)
)
BEGIN
    IF p_continent_name IS NULL OR TRIM(p_continent_name) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Continent name is required';
    END IF;

    SELECT
        co.continent_name,
        ci.city_name,
        g.gift_name,
        p.person_name,
        gd.delivery_status
    FROM Gift_Delivery AS gd
    JOIN Person AS p ON p.id = gd.person_id
    JOIN City AS ci ON ci.id = p.city_id
    JOIN Continent AS co ON co.id = ci.continent_id
    JOIN Gift AS g ON g.id = gd.gift_id
    WHERE co.continent_name = p_continent_name
    ORDER BY ci.city_name, g.gift_name, p.person_name;
END$$

-- Changes eligibility and rebuilds pending delivery assignments.
CREATE PROCEDURE sp_set_eligibility(
    IN p_person_id INT,
    IN p_is_eligible BOOLEAN
)
BEGIN
    DECLARE v_person_age INT DEFAULT NULL;
    DECLARE v_coal_id INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_person_id IS NULL OR NOT EXISTS (
        SELECT 1 FROM Person WHERE id = p_person_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Person does not exist';
    END IF;

    IF p_is_eligible IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Eligibility value must be TRUE or FALSE';
    END IF;

    START TRANSACTION;

    UPDATE Person
    SET is_eligible = p_is_eligible
    WHERE id = p_person_id;

    SELECT age INTO v_person_age
    FROM Person
    WHERE id = p_person_id;

    -- Keep completed deliveries; refresh only pending assignments.
    DELETE FROM Gift_Delivery
    WHERE person_id = p_person_id
      AND delivery_status = 'PENDING';

    IF p_is_eligible = FALSE THEN
        SELECT MIN(id) INTO v_coal_id
        FROM Gift
        WHERE gift_name = 'Coal';

        IF v_coal_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Coal gift option is missing; load the sample gift data first';
        END IF;

        INSERT INTO Gift_Delivery (
            person_id, gift_id, delivery_status
        )
        VALUES (p_person_id, v_coal_id, 'PENDING');
    ELSE
        INSERT INTO Gift_Delivery (
            person_id, gift_id, delivery_status
        )
        SELECT p_person_id, wi.gift_id, 'PENDING'
        FROM Wishlist AS w
        JOIN Wishlist_Item AS wi ON wi.wishlist_id = w.id
        JOIN Gift AS g ON g.id = wi.gift_id
        WHERE w.person_id = p_person_id
          AND g.recommended_age <= v_person_age
        ORDER BY w.created_at DESC, w.id DESC, wi.id
        LIMIT 3;
    END IF;

    COMMIT;

    SELECT id, person_name, is_eligible
    FROM Person
    WHERE id = p_person_id;
END$$

DELIMITER ;

-- Quick verification after this script has run:
-- SHOW PROCEDURE STATUS WHERE Db = 'santa_gift_delivery';
-- CALL sp_get_gifts_by_category_age('Toy', 10);
-- CALL sp_get_gifts_by_continent('North America');
