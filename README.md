# Job Tracker Database System

## Overview
A relational database application designed to manage the full lifecycle of Clients, Jobs, and Orders. Built using **Oracle APEX** for the frontend interface and **PL/SQL** for backend logic, this system ensures data integrity through automated constraints and triggers.

## Technical Highlights
* **3NF Schema Architecture:** Designed a normalized schema handling relationships between `CLIENT`, `JOB`, `ORDER_HEADER`, `ORDER_LINE` and `EXPENSE_CODE`  entities.
* **Automated Business Logic:** Implemented custom **PL/SQL Triggers** (e.g., `trig_check_client_status` and `trig_update_order_totals`) to prevent data entry errors and enforce status constraints, such as checking creation of jobs for inactive clients or modifying orders on closed jobs. Triggers also provided the logic to keep header information up to date with detail information.
* **Test Cases** Covered basic testing, working with temporary tables to test edge cases.
* **Oracle APEX Interface:** Developed a user-friendly frontend (App ID: 12334) allowing non-technical users to interact with the database securely.

## Repository Structure
* **`/database/schema/database_install.sql`**: Contains the DDL (Data Definition Language) for creating tables and the DML (Data Manipulation Language) for triggers and constraints.
* **`/database/exports/job_tracker_apex_export.sql`**: The full Oracle APEX application export file, ready for import into an Oracle Workspace.
* **`/system_documentation.pdf`**: Documentation of the process, as well as explanations of the code and use cases.

## Technologies Used
* **Database:** Oracle Database (SQL, PL/SQL)
* **Frontend:** Oracle APEX
* **Tools:** SQL Developer, Git

<img width="554" height="354" alt="image" src="https://github.com/user-attachments/assets/96067583-8cff-46fd-9d31-7e3d038cbe7f" />
