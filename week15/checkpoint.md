# INFOMAN1 Week 15 — Least-Privilege & Access Control Checkpoint

## 1. Environment, Repository & Lineage Mapping
* **MySQL Server Version & Host Scope:** MySQL 8.x (InnoDB), accounts scoped strictly to `'localhost'`.
* **WEBDEV2 Application Repository:** `webdev2eli` (branch: `week17`, root path: `/`)
  * Production datasource config: `src/main/resources/application-prod.properties`
* **INFOMAN1 Lineage:**
  * Schema & Views (F1): `../week13/schema.sql`, `../week13/seed.sql`, `../week13/views.sql`
  * Transaction Logic (F2): `../week14/transactions.sql`
  * Access Control (F3): `week15/access_control.sql`, `week15/lecture.md`, `week15/checkpoint.md`, `week15/evidence/`

---

## 2. Runtime Configuration & Schema Ownership
* **Schema & Migration Ownership:** Owned exclusively by the local administrator (`root@localhost`) via versioned SQL scripts (`schema.sql` and `views.sql`).
* **Application Runtime Mode:** `spring.jpa.hibernate.ddl-auto=validate` in `application-prod.properties` so `pet_app_user@localhost` starts cleanly without `CREATE`/`ALTER`/`DROP` privileges.
* **Externalized Environment Variables (Excluded from Git):**
  * `SPRING_PROFILES_ACTIVE=prod`
  * `DB_USERNAME=pet_app_user`
  * `DB_PASSWORD=<redacted-local-secret>`
  * `APP_READER_PASSWORD=<redacted-local-secret>`
  * `APP_MANAGER_PASSWORD=<redacted-local-secret>`

---

## 3. Allowed & Denied Operations Verification Matrix

| Identity (`CURRENT_USER()`) | Target / Operation | Expected Result | Actual Result | Evidence File |
| :--- | :--- | :--- | :--- | :--- |
| `pet_app_user@localhost` | Session & grants inspection (`SELECT USER(), CURRENT_USER()`, `SHOW GRANTS`) | Matches `'pet_app_user'@'localhost'` with DML-only grants | Confirmed; zero `ALL PRIVILEGES` or DDL grants | `evidence/grants_and_identities.txt` |
| `pet_app_user@localhost` | Spring Boot startup (`ddl-auto=validate`) + App CRUD (`GET/POST /api/pets`, `POST /api/owners`) | Application boots without `root` and persists CRUD changes | Started cleanly; UAT CRUD passed | `evidence/runtime_app_crud_and_denial.txt` |
| `pet_app_user@localhost` | Unauthorized DDL (`CREATE TABLE rogue_table (id INT);`) | Denied (`ERROR 1142`) | `ERROR 1142 (42000): CREATE command denied to user 'pet_app_user'@'localhost'` | `evidence/runtime_app_crud_and_denial.txt` |
| `pet_report_user@localhost` | Approved reporting view query (`SELECT * FROM v_adoption_registry;`) | Allowed; returns joined adoption rows | Allowed; returned seeded adoption records | `evidence/report_user_audit.txt` |
| `pet_report_user@localhost` | Unauthorized base-table write (`UPDATE pets SET status = 'ADOPTED' WHERE id = 1;`) | Denied (`ERROR 1142`) | `ERROR 1142 (42000): UPDATE command denied to user 'pet_report_user'@'localhost'` | `evidence/report_user_audit.txt` |
| `pet_report_user@localhost` | Query `v_adoption_registry` after admin `REVOKE SELECT` | Denied (`ERROR 1142`) | `ERROR 1142 (42000): SELECT command denied to user 'pet_report_user'@'localhost'` | `evidence/report_user_audit.txt` |
| `pet_report_user@localhost` | Query `v_adoption_registry` after admin restores `GRANT SELECT` | Allowed again | Allowed; query succeeded | `evidence/report_user_audit.txt` |