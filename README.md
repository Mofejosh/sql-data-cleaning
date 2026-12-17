# SQL Data Cleaning Project – World Layoffs Dataset

## Project Overview

This project focuses on cleaning and preparing a real-world layoffs dataset using **MySQL**. The goal was to improve data quality, address inconsistencies, identify duplicate records, and prepare the dataset for further analysis.

The project demonstrates practical SQL data-cleaning techniques and the importance of preparing reliable data before performing exploratory data analysis.

## Objectives

- Identify and investigate duplicate records.
- Standardise inconsistent text values.
- Handle missing and blank values appropriately.
- Clean company, industry, and country fields.
- Prepare the dataset for further analysis.

## Tools & Technologies

- **MySQL**
- SQL
- MySQL Workbench (if used)

## Data Cleaning Process

### 1. Data Exploration and Staging
- Inspected the original layoffs dataset.
- Created staging tables to preserve the original data.
- Copied the raw records into staging tables before making changes.

### 2. Duplicate Identification and Removal
- Used Common Table Expressions (CTEs) to investigate duplicate records.
- Applied the `ROW_NUMBER()` window function to identify repeated records.
- Created a row-numbered staging table to support duplicate removal.

### 3. Data Standardisation
- Used `TRIM()` to remove unwanted whitespace from company names.
- Standardised industry values by grouping cryptocurrency-related entries under a consistent category.
- Cleaned inconsistent country values, including trailing punctuation.

### 4. Handling Missing Values
- Investigated NULL and blank values across relevant columns.
- Converted blank industry values into NULL.
- Used a self-join to populate missing industry values where another record for the same company contained an industry value.
- Retained missing layoff figures where the values were unavailable rather than assuming or inventing data.

### 5. Removing Unnecessary Records
- Investigated records with missing layoff information.
- Removed records where both total layoffs and percentage laid off were unavailable.

## SQL Skills Demonstrated

| SQL Concept | Application |
|---|---|
| `SELECT` | Data exploration |
| `CREATE TABLE` | Creating staging tables |
| `INSERT INTO` | Copying records |
| CTEs | Organising data-cleaning queries |
| `ROW_NUMBER()` | Identifying duplicate records |
| `UPDATE` | Standardising and correcting values |
| `TRIM()` | Removing unwanted whitespace |
| `JOIN` | Matching records to fill missing values |
| `DELETE` | Removing duplicate and unnecessary records |
| `ALTER TABLE` | Modifying table structure |

## Key Learning Outcomes

Through this project, I developed practical experience in:

- Preparing raw datasets for analysis.
- Identifying data-quality issues before analysis.
- Using SQL window functions and CTEs.
- Handling missing data without making unsupported assumptions.
- Applying joins and update statements to improve data consistency.
- Understanding the importance of preserving raw data during cleaning.

## Repository Contents

- `DATA CLEANING CODE.sql` – SQL queries used throughout the data-cleaning process.

## How to Use This Project

1. Set up a MySQL database.
2. Import the layoffs dataset into a schema named `world_layoffs`, with the original table named `layoffs`.
3. Open `DATA CLEANING CODE.sql` in MySQL Workbench or another compatible MySQL client.
4. Review and execute the queries in sequence.

**Note:** The original dataset is not included in this repository. The SQL script expects the source table to be available in your MySQL environment.


