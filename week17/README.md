# Database Release Bundle — Execution Order

Run these scripts sequentially on a fresh target database (e.g., `pet_adoption_release`) using an authorized local administrator (`root@localhost`):

1. **`01_schema.sql`** — Creates the `owners`, `pets`, and `adoptions` InnoDB tables, indexes, foreign keys, and `CHECK` constraints.
2. **`02_seed.sql`** — Inserts deterministic fictional baseline records (3 owners, 4 pets, 1 historical adoption).
3. **`03_views.sql`** — Creates `v_available_pets` and `v_adoption_registry` (`SQL SECURITY DEFINER`).
4. **`04_access_control.sql`** *(Sanitized Template)* — Copy outside Git, substitute `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>`, and execute to provision `pet_app_user@localhost` and `pet_report_user@localhost`.