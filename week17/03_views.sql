CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_available_pets AS
SELECT
  p.id AS pet_id,
  p.microchip_number,
  p.name AS pet_name,
  p.species,
  p.breed,
  p.status
FROM pets p
WHERE p.status = 'AVAILABLE';

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_adoption_registry AS
SELECT
  a.id AS adoption_id,
  a.adopted_at,
  p.id AS pet_id,
  p.microchip_number,
  p.name AS pet_name,
  p.species,
  o.id AS owner_id,
  o.full_name AS owner_name,
  o.email AS owner_email,
  a.notes
FROM adoptions a
JOIN pets p ON p.id = a.pet_id
JOIN owners o ON o.id = a.owner_id;