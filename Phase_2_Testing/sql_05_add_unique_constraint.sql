-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase Two
-- 12-18-2026

-- Run ONLY AFTER completing and saving all initial (before-constraint) tests.
USE santa_gift_delivery;

-- Check for duplicate names first. This query must return no rows.
SELECT gift_name, COUNT(*) AS occurrences
FROM Gift
GROUP BY gift_name
HAVING COUNT(*) > 1;

-- If the duplicate check returns no rows, add the required unique constraint.
ALTER TABLE Gift
ADD CONSTRAINT uq_gift_gift_name UNIQUE (gift_name);

-- Verify that the unique index now exists.
SHOW INDEX FROM Gift;
