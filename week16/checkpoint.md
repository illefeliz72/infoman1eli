# INFOMAN1 Week 16 — Feature-Complete Checkpoint

## 1. Repository, Branch & Environment
* **WEBDEV2 Application Repository:** `webdev2eli` (branch: `week16` / `week17`, root path: `/`)
* **INFOMAN1 Deliverables Path:** `week16/` (`lecture.md`, `test_matrix.md`, `verification.sql`, `defects.md`, `checkpoint.md`, `evidence/`)
* **Database Engine & Account:** MySQL 8.x (InnoDB, `utf8mb4`), runtime user `pet_app_user@localhost` (`ddl-auto=validate`), reporting user `pet_report_user@localhost`.

---

## 2. Feature-Complete Acceptance Checklist
- [x] Required CRUD (`owners`, `pets`), reporting views (`v_available_pets`, `v_adoption_registry`), transactions (`adoptions`), and least-privilege accounts work together end-to-end.
- [x] Thirteen reproducible tests (`TC-01` through `TC-13`) cover positive and negative cases on MySQL.
- [x] Expected report counts (`LEFT JOIN` + `COUNT(a.id)`) verified by hand against deterministic seed data.
- [x] Failure-path rollback verified on MySQL after a real first write (`TC-10`).
- [x] Defect fixes and regression checks documented with retest evidence (`defects.md`).

---

## 3. Remaining Known Limitations
* Reporting views (`v_adoption_registry`) are read-only join views; all mutations target base tables (`pets`, `owners`, `adoptions`).
* Deleting historical records in `adoptions` is intentionally disallowed for `pet_app_user` to preserve audit history.