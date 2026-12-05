USE pet_adoption_week13;

INSERT INTO owners (id, full_name, email, phone, created_by) VALUES
  (1, 'Alex Rivera', 'alex@example.com', '555-0101', 'system_seed'),
  (2, 'Jamie Cruz', 'jamie@example.com', '555-0102', 'system_seed'),
  (3, 'Rick Sanchez', 'rickandmortyforlife@example.com', '555-0612', 'coordinator_mgr');

INSERT INTO pets (id, microchip_number, name, species, breed, status, owner_id) VALUES
  (1, 'CHIP-1001', 'Buddy', 'Dog', 'Golden Retriever', 'AVAILABLE', NULL),
  (2, 'CHIP-1002', 'Luna', 'Cat', 'Siamese', 'AVAILABLE', NULL),
  (3, 'CHIP-1003', 'Milo', 'Dog', 'Beagle', 'AVAILABLE', NULL),
  (4, 'CHIP-1004', 'Mory', 'Dog', 'Shi Tzu', 'ADOPTED', 3);

INSERT INTO adoptions (id, pet_id, owner_id, adopted_at, notes) VALUES
  (1, 4, 3, '2026-11-29 01:48:00.000000', 'Initial adoption placement verified in UAT');