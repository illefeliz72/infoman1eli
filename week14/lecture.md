# INFOMAN1 Week 14 — CRUD Integrity & Reliable Transactions

## 1. Business Invariant & Transaction Boundary
* **Business Invariant:** Every pet marked `ADOPTED` must have a non-null `owner_id` and exactly one corresponding historical record in `adoptions`, and an `AVAILABLE` pet can be adopted at most once (never double-booked).
* **Transaction Boundary (`AdoptionService.adoptPet`):**
  * **Start:** Upon entering the public `@Transactional` service method (`AdoptionService`), Spring opens a single JDBC transaction bound to the current thread (`autocommit = false`).
  * **Mutations:** (1) Lock/verify the target `pets` row is `AVAILABLE` and update `status = 'ADOPTED'` and `owner_id = :ownerId`; (2) Insert the matching record into `adoptions`.
  * **Success Commit:** Both repository operations succeed without exception; Spring commits the transaction when the method returns.
  * **Failure Rollback:** Any `RuntimeException` (such as `IllegalStateException` if the pet is already adopted, `EntityNotFoundException` if the owner/pet ID does not exist, or `DataIntegrityViolationException`) triggers an immediate rollback of both writes.

---

## 2. ACID Properties in the Adoption Workflow
* **Atomicity:** Updating `pets.status` and inserting into `adoptions` execute as one indivisible unit. If the `adoptions` insert fails after `pets` was updated, the `pets` update is rolled back so no pet is left stranded as `ADOPTED` without an adoption record.
* **Consistency:** Database constraints (`uk_pets_microchip`, `uk_owners_email`, `fk_adoptions_pet`, `fk_adoptions_owner`, `chk_pets_status`) and service checks ensure the database transitions only from one valid state to another.
* **Isolation:** Concurrent adoption requests cannot read uncommitted partial state (`READ COMMITTED` / `REPEATABLE READ` in InnoDB) or overwrite a pet mid-transaction because row-level locking serializes competing updates on the same `pets.id`.
* **Durability:** Once `COMMIT` succeeds on InnoDB, the changes are flushed to the redo log and persisted across MySQL server restarts.

---

## 3. Full Rollback vs. Savepoint Rollback
* **Savepoint Rollback (`ROLLBACK TO SAVEPOINT <name>`):** Rewinds changes made *after* the named marker inside an active transaction while keeping earlier mutations intact and keeping the transaction open. Useful when an optional sub-step fails and the application wants to recover without discarding prior work.
* **Full Rollback (`ROLLBACK`):** Reverts **all** mutations made since `START TRANSACTION`, releases all row locks, and terminates the transaction completely. Used when a required invariant fails so zero partial changes persist.

---

## 4. Concurrency Risk & Control Analysis
* **Concurrency Risk (Lost Update / Double Adoption):** If two coordinators submit an adoption for the same last `AVAILABLE` pet (`id = 3`) simultaneously using an unlocked `SELECT` followed by an unconditional `UPDATE`, both requests read `status = 'AVAILABLE'` and both create `adoptions` rows for the same pet.
* **Chosen Control:**
  1. **Row-Level Locking / Atomic Conditional Update:** Using `SELECT ... FOR UPDATE` (or a conditional update `WHERE id = :petId AND status = 'AVAILABLE'` with an affected-row check `changed_rows == 1`) forces the second transaction to wait until the first commits or rolls back. Once the first commits, the second sees `status = 'ADOPTED'` (`changed_rows == 0`) and aborts cleanly.
  2. **Spring Proxy & Exception Rules:** `@Transactional` is placed on a `public` method in `AdoptionService` invoked externally by `AdoptionController` (avoiding self-invocation bypass), and runtime exceptions are allowed to propagate rather than being swallowed in a `catch` block.