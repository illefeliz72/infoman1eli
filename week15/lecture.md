# INFOMAN1 Week 15 — Database Accounts & Least Privilege

## 1. Permission Matrix

| Database Object | `root@localhost` (Schema Maintainer) | `pet_app_user@localhost` (Runtime App) | `pet_report_user@localhost` (Reporting) |
| :--- | :--- | :--- | :--- |
| **`owners`** (Base Table) | `ALL PRIVILEGES` (DDL + DML) | `SELECT, INSERT, UPDATE, DELETE` | *None (Denied)* |
| **`pets`** (Base Table) | `ALL PRIVILEGES` (DDL + DML) | `SELECT, INSERT, UPDATE, DELETE` | *None (Denied)* |
| **`adoptions`** (Base Table) | `ALL PRIVILEGES` (DDL + DML) | `SELECT, INSERT, UPDATE` *(No DELETE; historical ledger)* | *None (Denied)* |
| **`v_available_pets`** (View) | `ALL PRIVILEGES` | `SELECT` | `SELECT` |
| **`v_adoption_registry`** (View) | `ALL PRIVILEGES` | `SELECT` | `SELECT` |
| **Schema DDL (`CREATE`, `ALTER`, `DROP`)** | Allowed (Migrations only) | *None (Denied)* | *None (Denied)* |

---

## 2. Database Identity vs. Application End User
* **Application End Users (`ROLE_READER`, `ROLE_MANAGER`):** Authenticated via Spring Security sessions (`JSESSIONID`). Application authorization decides which HTTP endpoints and UI actions an individual person can invoke (e.g., hiding or blocking `POST`/`DELETE` endpoints for `ROLE_READER`).
* **Database Connection Identity (`'pet_app_user'@'localhost'`):** The Spring Boot backend connects to MySQL through HikariCP using a single dedicated runtime SQL account—not individual end-user MySQL logins.
* **Defense in Depth:** Disabling a button in HTML or guarding a controller route protects the application layer, while MySQL account privileges enforce hard boundaries at the storage engine even if a query or compromised runtime session attempts unauthorized DDL or historical record deletion.

---

## 3. Rationale for Least Privilege & Host Scope
* **Eliminating `root` at Runtime:** Running Spring Boot as `root` exposes the entire MySQL instance (including system schemas and `DROP DATABASE` / `GRANT` capabilities) to any application vulnerability. Separating the schema maintainer (`root@localhost`) from runtime (`pet_app_user@localhost`) and reporting (`pet_report_user@localhost`) limits blast radius.
* **Table-Level Restrictions:** `pet_app_user` omits `DELETE` on `adoptions` to preserve historical placement records, and lacks all DDL privileges (`CREATE`, `ALTER`, `DROP`). `pet_report_user` has `SELECT` exclusively on the two reporting views.
* **Host Scope (`'localhost'` vs. `'%'`):** In MySQL, `'pet_app_user'@'localhost'` and `'pet_app_user'@'%'` are distinct security principals. Binding accounts strictly to `'localhost'` prevents remote network logins even if credentials are exposed locally.

---

## 4. View Security Context (`SQL SECURITY DEFINER` vs. `INVOKER`)
* **Configuration (`SQL SECURITY DEFINER`):** When created by the schema maintainer (`root@localhost`), `v_available_pets` and `v_adoption_registry` default to `SQL SECURITY DEFINER`. MySQL evaluates base-table access (`owners`, `pets`, `adoptions`) against the view definer's privileges while checking that the caller (`pet_report_user@localhost`) holds `SELECT` on the view itself.
* **Why This Fits Reporting:** `pet_report_user` can query approved columns in `v_adoption_registry` without holding broad `SELECT` privileges on the underlying `owners` base table (such as `created_by` metadata or direct base-table access). Under `SQL SECURITY INVOKER`, the report user would also require direct `SELECT` grants on every underlying base table.

---

## 5. Diagnosis of Runtime Schema Ownership & Startup Privilege Issue
* **Symptom:** When switching the Spring Boot datasource from `root` to the least-privilege `pet_app_user@localhost` while `spring.jpa.hibernate.ddl-auto=update` was active, Hibernate attempted to inspect and issue `ALTER TABLE` / index DDL statements at startup, resulting in `SQLSyntaxErrorException: ALTER command denied to user 'pet_app_user'@'localhost'`.
* **Root Cause & Fix:** Runtime accounts should never hold `CREATE` or `ALTER` privileges to satisfy ORM auto-DDL. Instead of granting DDL privileges to `pet_app_user`, schema ownership was kept strictly with the maintainer scripts (`week13/schema.sql`, `week13/views.sql`), and `application-prod.properties` was configured with `spring.jpa.hibernate.ddl-auto=validate` so Spring Boot verifies schema structure using read-only metadata queries at startup.