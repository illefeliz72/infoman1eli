# INFOMAN1 Week 16 — Verified Database Integration

## 1. Three Meaningful Test Choices
1. **Atomic Adoption Rollback After First Write (`TC-10`):** Verifies that when `pets.status` updates to `ADOPTED` in step 1 and `adoptions` insertion fails in step 2, MySQL rolls back step 1 completely so no pet is left orphaned as `ADOPTED` without a placement record.
2. **MySQL-Level `CHECK` & `UNIQUE` Rejection (`TC-05`, `TC-06`):** Runs directly against MySQL 8 InnoDB to verify that `uk_pets_microchip` (`ERROR 1062`) and `chk_pets_status` (`ERROR 3819`) reject invalid writes even if an API client bypasses UI validation.
3. **Least-Privilege Runtime & Report Denial (`TC-11`, `TC-12`):** Executes queries from separate sessions (`pet_app_user@localhost` and `pet_report_user@localhost`) rather than `root`, confirming that runtime DDL (`CREATE TABLE`) and reporting base-table writes (`UPDATE pets`) fail with `ERROR 1142`.

## 2. Independent Report Verification Analysis
```sql
SELECT o.id, o.full_name, COUNT(a.id) AS total_adoptions
FROM owners o
LEFT JOIN adoptions a ON a.owner_id = o.id
GROUP BY o.id, o.full_name
ORDER BY o.id;