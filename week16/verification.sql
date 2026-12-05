USE pet_adoption_week13;

-- ============================================================================
-- 1. REPORT VERIFICATION (LEFT JOIN + COUNT(child.id) vs COUNT(*))
-- Expected dataset from week13/seed.sql:
--   Owner 1 (Alex Rivera)  -> 0 adoptions
--   Owner 2 (Jamie Cruz)   -> 0 adoptions
--   Owner 3 (Rick Sanchez) -> 1 adoption (pet id=4, Mory)
-- Using LEFT JOIN + COUNT(a.id) preserves owners with 0 adoptions (returns 0, not 1).
-- ============================================================================
SELECT
  o.id AS owner_id,
  o.full_name,
  COUNT(a.id) AS total_adoptions
FROM owners o
LEFT JOIN adoptions a ON a.owner_id = o.id
GROUP BY o.id, o.full_name
ORDER BY o.id;

-- Verify live reporting view matches seeded adoption join
SELECT adoption_id, pet_id, pet_name, owner_id, owner_name
FROM v_adoption_registry
ORDER BY adoption_id;

-- ============================================================================
-- 2. MYSQL CONSTRAINT ENFORCEMENT TESTS (Deliberate rejections on MySQL)
-- ============================================================================
-- Test A: Duplicate UNIQUE microchip_number (Expected: ERROR 1062)
INSERT INTO pets (microchip_number, name, species, status)
VALUES ('CHIP-1001', 'CloneBuddy', 'Dog', 'AVAILABLE');

-- Test B: CHECK constraint violation on invalid status (Expected: ERROR 3819)
INSERT INTO pets (microchip_number, name, species, status)
VALUES ('CHIP-9999', 'BadStatusPet', 'Cat', 'RESERVED');

-- Test C: Invalid FOREIGN KEY owner_id (Expected: ERROR 1452)
INSERT INTO adoptions (pet_id, owner_id, adopted_at, notes)
VALUES (1, 99999, NOW(), 'Invalid FK test');

-- Test D: Restricted DELETE on owner referenced by adoptions (Expected: ERROR 1451)
DELETE FROM owners WHERE id = 3;

-- ============================================================================
-- 3. QUERY PLAN & INDEX DIAGNOSTIC (EXPLAIN)
-- ============================================================================
EXPLAIN
SELECT
  a.id AS adoption_id,
  a.adopted_at,
  p.microchip_number,
  p.name AS pet_name,
  o.full_name AS owner_name
FROM adoptions a
JOIN pets p ON p.id = a.pet_id
JOIN owners o ON o.id = a.owner_id
WHERE p.species = 'Dog'
ORDER BY a.adopted_at DESC;