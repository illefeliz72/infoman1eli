-- SANITIZED TEMPLATE: Replace <DB_NAME>, <LOCAL_APP_PASSWORD>, <LOCAL_REPORT_PASSWORD>,
-- and <LOCAL_BACKUP_PASSWORD> locally outside Git before running as root@localhost.

CREATE USER IF NOT EXISTS 'pet_app_user'@'localhost' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
GRANT SELECT, INSERT, UPDATE, DELETE ON `<DB_NAME>`.owners TO 'pet_app_user'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON `<DB_NAME>`.pets TO 'pet_app_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON `<DB_NAME>`.adoptions TO 'pet_app_user'@'localhost';
GRANT SELECT ON `<DB_NAME>`.v_available_pets TO 'pet_app_user'@'localhost';
GRANT SELECT ON `<DB_NAME>`.v_adoption_registry TO 'pet_app_user'@'localhost';

CREATE USER IF NOT EXISTS 'pet_report_user'@'localhost' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';
GRANT SELECT ON `<DB_NAME>`.v_available_pets TO 'pet_report_user'@'localhost';
GRANT SELECT ON `<DB_NAME>`.v_adoption_registry TO 'pet_report_user'@'localhost';

CREATE USER IF NOT EXISTS 'pet_backup_user'@'localhost' IDENTIFIED BY '<LOCAL_BACKUP_PASSWORD>';
GRANT SELECT, LOCK TABLES, SHOW VIEW, EVENT, TRIGGER ON `<DB_NAME>`.* TO 'pet_backup_user'@'localhost';