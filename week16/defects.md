# INFOMAN1 Week 16 — Defect Log & Tested Risks

## Defect 1: Hibernate Auto-DDL Startup Failure Under Least-Privilege Account
* **Symptom:** Spring Boot failed during startup when configured with `spring.datasource.username=pet_app_user`.
* **Reproduction Steps:**
  1. Provision `pet_app_user@localhost` with `SELECT, INSERT, UPDATE, DELETE` only (no `ALTER` or `CREATE`).
  2. Start the application with `spring.jpa.hibernate.ddl-auto=update`.
* **Expected vs. Actual Behavior:** Expected clean startup against the pre-installed schema; actual startup threw `SQLSyntaxErrorException: ALTER command denied to user 'pet_app_user'@'localhost'`.
* **Root Cause:** `ddl-auto=update` attempts schema inspection and `ALTER` execution at boot, violating separation between schema maintainer and runtime application user.
* **Changed File & Fix:** Updated `src/main/resources/application-prod.properties` to set `spring.jpa.hibernate.ddl-auto=validate` and standardized schema creation in `week13/schema.sql`.
* **Retest Result:** Application booted cleanly as `pet_app_user@localhost` (`TC-01`, `TC-02`, `TC-11` passed with zero regression).

---

## Defect 2: Missing SQL-Level `CHECK` Guardrail on `pets.status`
* **Symptom:** Direct SQL `INSERT` or `UPDATE` statements bypassing the Java enum could write arbitrary strings (such as `'RESERVED'` or `'UNKNOWN'`) into `pets.status`.
* **Reproduction Steps:**
  1. Connect directly to MySQL and execute `INSERT INTO pets (microchip_number, name, species, status) VALUES ('CHIP-9999', 'Bad', 'Cat', 'RESERVED');`.
* **Expected vs. Actual Behavior:** Expected MySQL to reject invalid status values; Hibernate's auto-generated DDL created `VARCHAR(20)` without a `CHECK` constraint, allowing the invalid row.
* **Root Cause:** Relied solely on JPA `@Enumerated(EnumType.STRING)` validation without a corresponding database-level `CHECK` constraint.
* **Changed File & Fix:** Added `CONSTRAINT chk_pets_status CHECK (status IN ('AVAILABLE', 'PENDING', 'ADOPTED'))` to `week13/schema.sql`.
* **Retest Result:** Re-running the invalid `INSERT` on MySQL returned `ERROR 3819 (HY000): Check constraint 'chk_pets_status' is violated` (`TC-05` passed), while valid `'AVAILABLE'`/`'ADOPTED'` transitions continued working (`TC-09` passed).

---

## Additional Tested Risk (No Defect Found): Deleting Referenced Owner
* **Risk:** Attempting to delete an owner who already has an adoption record in `adoptions` could either orphan historical records or trigger an unhandled `500` stack trace.
* **Verification:** Tested `DELETE FROM owners WHERE id = 3` and `DELETE /api/owners/3`. MySQL foreign key `fk_adoptions_owner` blocked deletion with `ERROR 1451`, and the backend returned a clean `409 Conflict` without leaking SQL details or corrupting `adoptions`.