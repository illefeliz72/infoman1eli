-- ============================================================================
-- INFOMAN1 Week 15 — Sanitized Database Access Control Provisioning Template
-- Database: pet_adoption_db (or disposable pet_adoption_week13)
--
-- SECURE SUBSTITUTION INSTRUCTIONS:
-- 1. Copy this file locally outside Git (e.g., /tmp/provision_local.sql).
-- 2. Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD> with strong
--    randomly generated passwords.
-- 3. Execute as an authorized local administrator (e.g., root@localhost).
-- 4. Delete the temporary local file after execution.
-- ============================================================================

-- 1. Runtime Application Account (Least-Privilege DML on application tables)
CREATE USER IF NOT EXISTS 'pet_app_user'@'localhost'
  IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE ON pet_adoption_db.owners TO 'pet_app_user'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON pet_adoption_db.pets TO 'pet_app_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON pet_adoption_db.adoptions TO 'pet_app_user'@'localhost';
GRANT SELECT ON pet_adoption_db.v_available_pets TO 'pet_app_user'@'localhost';
GRANT SELECT ON pet_adoption_db.v_adoption_registry TO 'pet_app_user'@'localhost';

-- 2. Read-Only Reporting Account (Approved reporting views only; no base-table access)
CREATE USER IF NOT EXISTS 'pet_report_user'@'localhost'
  IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT ON pet_adoption_db.v_available_pets TO 'pet_report_user'@'localhost';
GRANT SELECT ON pet_adoption_db.v_adoption_registry TO 'pet_report_user'@'localhost';

-- 3. Inspect Active Grants
SHOW GRANTS FOR 'pet_app_user'@'localhost';
SHOW GRANTS FOR 'pet_report_user'@'localhost';

-- ============================================================================
-- 4. Administrative Revoke & Restore Verification (Run during Week 15 audit)
-- ============================================================================
-- Step A: Temporarily revoke reporting view SELECT to verify denial
REVOKE SELECT ON pet_adoption_db.v_adoption_registry FROM 'pet_report_user'@'localhost';
SHOW GRANTS FOR 'pet_report_user'@'localhost';

-- (Reconnect in separate session as 'pet_report_user'@'localhost' and verify SELECT is denied)

-- Step B: Restore intended reporting SELECT privilege
GRANT SELECT ON pet_adoption_db.v_adoption_registry TO 'pet_report_user'@'localhost';
SHOW GRANTS FOR 'pet_report_user'@'localhost';