# INFOMAN1 Week 13 — Architecture, Normalization & Database Design

## 1. Checkable Functional Requirements
1. **REQ-01 (List Pets):** An authenticated user can retrieve a list of registered pets with their microchip number, species, breed, and status (`AVAILABLE`, `PENDING`, or `ADOPTED`).
2. **REQ-02 (Filter Pets):** An authenticated user can filter pets by species (e.g., `Dog`) or look up an individual pet by primary key ID.
3. **REQ-03 (Create Owner):** A coordinator can register a new owner with a required full name and unique email address.
4. **REQ-04 (Create Pet):** A coordinator can register a new pet with a required unique microchip number, name, and species.
5. **REQ-05 (Enforce Uniqueness & Integrity):** The database rejects duplicate owner emails (`uk_owners_email`), duplicate pet microchips (`uk_pets_microchip`), and adoptions referencing non-existent pets or owners (`fk_adoptions_pet`, `fk_adoptions_owner`).
6. **REQ-06 (Atomic Adoption Placement):** A coordinator can record an adoption linking an `AVAILABLE` pet to an existing owner, updating `pets.status` to `ADOPTED` and inserting a row into `adoptions` in one transaction.

---

## 2. Baseline Audit (Pre-Hardening Inventory)

| Component / Artifact | Location / Reference | Status | Notes |
| :--- | :--- | :--- | :--- |
| `owners`, `pets`, `adoptions` JPA Entities | `src/main/java/com/elifelize/webdev2eli/...` | **Working** | Mapped with `@Entity`, `@Id`, `@GeneratedValue`, and `@ManyToOne` foreign keys. |
| Spring Data JPA Repositories | `src/main/java/com/elifelize/webdev2eli/...` | **Working** | Repository interfaces discovered at startup; parameterized JPQL/derived queries used. |
| Service & Integration Tests | `src/test/java/com/elifelize/webdev2eli/AdoptionAndOwnerServiceTest.java`, `AdoptionTransactionMySqlTest.java` | **Working** | Verifies owner creation, pet filtering, and transactional rollback on failure. |
| Reproducible Standalone SQL DDL (`schema.sql`) | `week13/schema.sql` | **Incomplete -> Completed** | Previously generated via Hibernate `ddl-auto=update`; exported and hardened with explicit `CHECK` and constraint names. |
| Reporting SQL View (`views.sql`) | `week13/views.sql` | **Missing -> Completed** | Added `v_adoption_registry` and `v_available_pets` to support read-only reporting without duplicating data. |
| Row-level `CHECK` constraint on `pets.status` | `pets` table DDL | **Missing -> Completed** | Hibernate DDL did not emit a SQL `CHECK` constraint on `status`; added explicitly in `schema.sql`. |

---

## 3. Entity-Relationship Diagram (ERD)

```text
+-----------------------------------+          +------------------------------------+
|              owners               |          |                pets                |
+-----------------------------------+          +------------------------------------+
| PK  id            BIGINT NOT NULL |<---+     | PK  id             BIGINT NOT NULL |
| UK  email         VARCHAR(255) NN |    |     | UK  microchip_num  VARCHAR(64) NN  |
|     full_name     VARCHAR(120) NN |    +-----| FK  owner_id       BIGINT NULL     |
|     phone         VARCHAR(30) NULL|    |     |     name           VARCHAR(100) NN |
|     created_by    VARCHAR(60) NULL|    |     |     species        VARCHAR(60) NN  |
+-----------------------------------+    |     |     breed          VARCHAR(100)    |
                 ^                       |     |     status         VARCHAR(20) NN  |
                 | (1)                   |     +------------------------------------+
                 |                       |                      ^
                 | (0..*)                |                      | (1)
                 |                       |                      | (0..*)
+-----------------------------------+    |     +------------------------------------+
|             adoptions             |    |     | (Note: pets.owner_id tracks        |
+-----------------------------------+    |     |  current owner; adoptions logs     |
| PK  id            BIGINT NOT NULL |    |     |  historical adoption events)       |
| FK  owner_id      BIGINT NOT NULL |----+     +------------------------------------+
| FK  pet_id        BIGINT NOT NULL |---------------------------+
|     adopted_at    DATETIME(6) NN  |
|     notes         VARCHAR(255)    |
+-----------------------------------+