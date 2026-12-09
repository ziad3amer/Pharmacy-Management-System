# Pharmacy Management System

## Project Overview
The Pharmacy Management System is a database project designed to manage the main operations of a pharmacy using PostgreSQL.

The system organizes pharmacy data and supports medicine management, inventory tracking, purchases, sales, suppliers, employees, and customers.

## Objectives
- Manage medicines and their categories.
- Store supplier, employee, and customer information.
- Record purchase and sales transactions.
- Track medicine batches and expiry dates.
- Monitor available stock quantities.
- Generate reports about inventory and sales.

## Database Tables
The database consists of the following tables:

1. `categories` – Stores medicine categories.
2. `medicines` – Stores medicine information.
3. `suppliers` – Stores supplier details.
4. `employees` – Stores employee information.
5. `customers` – Stores customer information.
6. `purchases` – Records purchase transactions.
7. `purchase_items` – Stores details of purchased medicines and batches.
8. `medicine_batches` – Tracks remaining quantities for each batch.
9. `sales` – Records sales transactions.
10. `sale_items` – Stores details of sold medicines.

## Technologies Used
- PostgreSQL
- pgAdmin 4
- SQL

## Main Features
- Medicine and category management.
- Supplier and employee management.
- Purchase and sales records.
- Inventory and batch tracking.
- Medicine expiry date monitoring.
- Automatic stock updates through database triggers.
- Views for inventory and sales summaries.
- SQL queries for generating reports.

## Database Setup
1. Install PostgreSQL.
2. Open pgAdmin 4.
3. Create a database named `pharmacy_management_system`.
4. Open the Query Tool.
5. Execute the SQL script provided in this repository.

## Project Files
- `Pharmacy_Management_System.sql` – Contains the database creation script, tables, relationships, triggers, views, and queries.

## Project Status
Database implementation completed as a university project.

## Author
Ziad Amer
