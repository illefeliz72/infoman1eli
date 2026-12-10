-- Target database must be created and selected prior to execution:
-- CREATE DATABASE IF NOT EXISTS pet_adoption_release CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE pet_adoption_release;

CREATE TABLE IF NOT EXISTS owners (
  id BIGINT NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(30) NULL,
  created_by VARCHAR(60) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_owners_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pets (
  id BIGINT NOT NULL AUTO_INCREMENT,
  microchip_number VARCHAR(64) NOT NULL,
  name VARCHAR(100) NOT NULL,
  species VARCHAR(60) NOT NULL,
  breed VARCHAR(100) NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
  owner_id BIGINT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_pets_microchip UNIQUE (microchip_number),
  CONSTRAINT fk_pets_owner FOREIGN KEY (owner_id) REFERENCES owners (id),
  CONSTRAINT chk_pets_status CHECK (status IN ('AVAILABLE', 'PENDING', 'ADOPTED'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS adoptions (
  id BIGINT NOT NULL AUTO_INCREMENT,
  pet_id BIGINT NOT NULL,
  owner_id BIGINT NOT NULL,
  adopted_at DATETIME(6) NOT NULL,
  notes VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_adoptions_pet FOREIGN KEY (pet_id) REFERENCES pets (id),
  CONSTRAINT fk_adoptions_owner FOREIGN KEY (owner_id) REFERENCES owners (id)
) ENGINE=InnoDB;