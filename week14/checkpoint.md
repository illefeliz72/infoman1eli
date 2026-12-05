# INFOMAN1 Week 14 — CRUD & Transaction Checkpoint

## 1. Repository & Lineage Links
* **F1 Baseline Scripts:** `../week13/schema.sql`, `../week13/seed.sql`, `../week13/views.sql` (no destructive schema changes required for F2).
* **WEBDEV2 Application Repository:** `webdev2eli` (branch: `week14` / `week17`, root path: `/`)
  * Controllers & Services: `src/main/java/com/elifelize/webdev2eli/`
  * Transaction & CRUD Tests: `src/test/java/com/elifelize/webdev2eli/AdoptionAndOwnerServiceTest.java`, `AdoptionTransactionMySqlTest.java`
* **INFOMAN1 Week 14 Path:** `week14/` (`lecture.md`, `transactions.sql`, `checkpoint.md`, `evidence/`)

---

## 2. Principal Resources CRUD Summary (`owners` & `pets`)

| Resource | Create | Read (List & Detail) | Update | Delete Policy & Verification |
| :--- | :--- | :--- | :--- | :--- |
| **`owners`** | `POST /api/owners` (`OwnerController` -> `OwnerRepository.save`); enforces `NOT NULL` `full_name` and `UNIQUE` `email`. | `GET /api/owners` & `GET /api/owners/{id}` returns persisted MySQL rows after reload. | `PUT /api/owners/{id}` locates by PK first (`findById`), checks existence (`404` if missing), updates fields, and verifies saved state. | **Restrict / Referential Guard:** Deleting an owner referenced by `pets.owner_id` or `adoptions.owner_id` is blocked by FK (`fk_pets_owner`, `fk_adoptions_owner`) and returns a clear conflict error rather than cascading historical adoption records. |
| **`pets`** | `POST /api/pets` (`PetController` -> `PetRepository.save`); enforces `UNIQUE` `microchip_number` and valid `status`. | `GET /api/pets` (with optional `?species=` filter) & `GET /api/pets/{id}`. | `PUT /api/pets/{id}` locates by PK (`findById`), validates state, and persists updates. | **Restrict / Status Guard:** Pets referenced in `adoptions` cannot be deleted (`fk_adoptions_pet`); unreferenced `AVAILABLE` pets are located by PK before `deleteById` and verified absent afterward. |

### Affected-Row & Error Handling
* Updates and deletes look up the entity by primary key first; missing IDs throw `EntityNotFoundException` (`404 Not Found`) rather than returning a false success message.
* Duplicate `email` or `microchip_number` triggers `DataIntegrityViolationException` (`409 Conflict`), backed by MySQL `UNIQUE` indexes.

---

## 3. Transaction Verification Matrix

| Scenario | Execution Path | Expected Result | Evidence File |
| :--- | :--- | :--- | :--- |
| **Application `@Transactional` Path** | `AdoptionService` + `AdoptionTransactionMySqlTest.java` | Commits `pets` + `adoptions` together; rolls back both on runtime error | `evidence/app_transaction_code_and_test.txt` |
| **Committed Multi-Record Workflow** | `transactions.sql` Scenario 3 (`pet id=3`) | `pets.status = 'ADOPTED'`, `owner_id = 1`, new row in `adoptions` visible across connections | `evidence/tx_commit_result.txt` |
| **Controlled Failure & Rollback** | `transactions.sql` Scenario 2 (`pet id=2`, invalid `owner_id=99999`) | `ERROR 1452` on second write; `ROLLBACK` restores `pet id=2` to `AVAILABLE` | `evidence/tx_rollback_result.txt` |
| **Savepoint Partial + Full Rollback** | `transactions.sql` Scenario 1 (`pet id=1`, `SAVEPOINT after_pet_update`) | `ROLLBACK TO SAVEPOINT` reverts `owners.phone` while keeping `pets` update; final `ROLLBACK` reverts all | `evidence/tx_savepoint_result.txt` |