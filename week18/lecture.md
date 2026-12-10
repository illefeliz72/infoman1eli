# INFOMAN1 Week 17 — Reproducible Database Release & Handoff

## 1. Release Architecture & End-to-End Data Flow
* **Application & Schema Alignment:** The Spring Boot release (`webdev2eli`, branch `week17`) operates in `spring.jpa.hibernate.ddl-auto=validate` mode against the exact relational schema defined in `week17/release/01_schema.sql` (`owners`, `pets`, `adoptions`) and `03_views.sql` (`v_available_pets`, `v_adoption_registry`).
* **Request & Persistence Flow:**
  1. Authenticated users (`ROLE_READER` or `ROLE_MANAGER`) submit requests via the web UI or REST endpoints (`/api/owners`, `/api/pets`, `/api/adoptions`).
  2. Spring Security enforces role permissions before delegating to `@Transactional` service methods (`AdoptionService`, `PetService`, `OwnerService`).
  3. HikariCP connects to MySQL 8 over JDBC using the least-privilege `'pet_app_user'@'localhost'` identity.
  4. InnoDB enforces primary keys, unique constraints (`uk_owners_email`, `uk_pets_microchip`), foreign keys (`fk_pets_owner`, `fk_adoptions_pet`, `fk_adoptions_owner`), and `chk_pets_status`, committing or rolling back multi-table writes atomically.

## 2. Backup Consistency & Safe Restore Strategy
* **Consistent Snapshot (`--single-transaction`):** Running `mysqldump --single-transaction --no-tablespaces` initiates an InnoDB repeatable-read transaction at dump start, capturing a point-in-time consistent snapshot across `owners`, `pets`, and `adoptions` without blocking concurrent reads (provided schema DDL is frozen during the backup window).
* **Source/Target Isolation:** Backups export only tables and views from the source project schema (`pet_adoption_week13`) without `--databases` or `CREATE DATABASE`/`USE` statements, and are imported into a newly created, empty target database (`pet_adoption_restore_check`). This prevents accidental overwrites of the active development database.
* **Post-Restore Verification Limits:** Logical SQL dumps reconstruct tables, data, constraints, and views, but do **not** transfer MySQL account grants (`mysql.user` / `mysql.db`). Least-privilege accounts must be provisioned against the restore target using `04_access_control.sql`, followed by row-count, view, constraint, and live application smoke tests.

## 3. Schema & Account Portability Decisions
* **Omission of Hardcoded `USE <db>` in Release DDL:** `01_schema.sql` through `03_views.sql` omit hardcoded database names so an assessor or maintainer can install the bundle into any target database name (e.g., `pet_adoption_release` or `pet_adoption_restore_check`).
* **View `DEFINER` Portability:** Logical dumps include `DEFINER=\`root\`@\`localhost\`` on `CREATE VIEW` statements. When restoring onto a host where the maintainer account differs, stripping or rewriting the `DEFINER` clause via an authorized maintainer ensures `SQL SECURITY DEFINER` views remain queryable by `pet_report_user@localhost` without embedding admin credentials.
* **Externalized Secrets:** All database and application login passwords are supplied via environment variables (`DB_USERNAME`, `DB_PASSWORD`, `APP_READER_PASSWORD`, `APP_MANAGER_PASSWORD`) rather than committed properties or SQL files.

## 4. UAT Finding Analysis & Defense Preparation
* **UAT Finding:** During clean-checkout UAT, a tester attempted to delete an owner (`id = 3`, Rick Sanchez) who had an active adoption record (`id = 1`). MySQL blocked the delete via `fk_adoptions_owner` (`ERROR 1451`), and the API returned `409 Conflict` with a user-friendly message explaining that owners with adoption history cannot be deleted.
* **Impact & Takeaway:** Confirmed that referential integrity rules protect historical audit data without exposing raw SQL stack traces, and guided the user-facing limitation note in `setup.md` and `uat.md`.
* **Week 18 Defense Sequence:** Structured around live execution of the pinned `week17` release: (1) Requirements & ERD/3NF walkthrough, (2) Clean-state CRUD demo (`owners` & `pets`), (3) Joined reporting view (`v_adoption_registry`), (4) Atomic adoption commit + simulated failure rollback, (5) Least-privilege denial (`pet_app_user` & `pet_report_user`), and (6) Separate-target backup/restore verification.