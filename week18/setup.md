# Maintainer & User Installation, Run, and Safe Restore Guide

## 1. Software Versions & Prerequisites
* **Java Development Kit:** JDK 21 or newer (verified on Java 27)
* **Build Tool:** Maven Wrapper (`./mvnw` on macOS/Linux, `mvnw.cmd` on Windows)
* **Database Server:** MySQL Community Server 8.0+ (`InnoDB` storage engine, `utf8mb4` character set)
* **Application Repository:** `webdev2eli` (branch: `finals`)

---

## 2. Clean Database Installation (Maintainer)
1. Connect to MySQL as an authorized local administrator (`root@localhost`):
   ```powershell
   mysql -u root -p