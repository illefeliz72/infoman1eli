# INFOMAN1 Week 18 — Final Examination Submission

* **Student:** HERRERIA, ELI FELIZE C.
* **INFOMAN1 Repository:** https://github.com/illefeliz72/infoman1eli
* **INFOMAN1 Final Folder:** https://github.com/illefeliz72/infoman1eli/tree/main/week18
* **WEBDEV2 App Repository (Frozen Branch):** https://github.com/illefeliz72/webdev2eli/tree/finals
* **Unlisted YouTube Video:** https://youtu.be/<PASTE_YOUR_VIDEO_LINK_HERE>

## What Is Included in `week18/`
* `release/` — Final MySQL schema (`01_schema.sql`), sample seed data (`02_seed.sql`), reporting views (`03_views.sql`), and safe account setup (`04_access_control.sql`).
* `lecture.md` — Explanation of the database design, reporting views, transactions, user permissions, and bug fix.
* `setup.md` — Step-by-step guide to install the database, run the app, and restore a backup safely.
* `test_matrix.md` — 13 tested scenarios with pass/fail results.
* `evidence/` — Saved terminal and API outputs proving everything works (`tc01`–`tc12` and `restore_report.md`).
* `readiness.md` — Final submission checklist.

## Known Limitations
* User accounts (`reader` and `manager`) are set via environment variables instead of a sign-up screen.
* `v_adoption_registry` is a read-only view; all changes happen on the base tables (`owners`, `pets`, `adoptions`).
* Deleting records from `adoptions` is blocked for the app user to keep adoption history safe.