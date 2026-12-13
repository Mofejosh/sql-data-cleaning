-- DATA CLEANING

-- Firstly, I'll check the original table with this code;
SELECT * 
FROM world_layoffs.layoffs;


                -- now with data cleaning we usually follow a few steps
                -- 1. check for duplicates and remove any
                -- 2. standardize data and fix errors
                -- 3. Look at null values and see what 
                -- 4. remove any columns and rows that are not necessary - few ways

-- first thing I want to do is before diving into the data cleaning process is to create a staging table. This is the one I will work in and clean the data. I want a table with the raw data in case something happens
-- create the staging table with this code;
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

-- check the empty staging table with this code;
SELECT *
FROM world_layoffs.layoffs_staging
;

-- now I insert every data from the original table into the staging table;
INSERT world_layoffs.layoffs_staging 
SELECT * 
FROM world_layoffs.layoffs;

-- I'll check the table I've created and I'll see that the initially empty table now has the raw data from the original table;
SELECT *
FROM world_layoffs.layoffs_staging
;

-- Now I'll clean the data
            -- 1. Remove Duplicates

-- First I'll check for duplicates, due to the fact that there is no row  number it is gonna be hard to check for duplicates so I'm gonna use a different route to remove duplicates
-- I do this by identifying the duplicates, by the no of times they apper in each rows, partitioning each column, I can use a subquery or cte for this but here I'm using a cte;

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, 
industry, total_laid_off,percentage_laid_off,`date`, stage, 
country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- I'll just look at casper to confirm
SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'casper'
;

-- it looks like these are all legitimate entries and shouldn't be deleted. I need to really look at every single row to be accurate the next step would be to delete duplicate, but I cannot delete all duplicate directly in mysql if we run this code it wouldn't work
WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, 
industry, total_laid_off,percentage_laid_off,`date`, stage, 
country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_staging
)
DELETE 
FROM duplicate_cte
WHERE row_num > 1;

-- what I should do instead, one solution which I think is a good one. Is to create a new table and add an extra row numbers in. Then delete where row numbers are over 2, then delete that column

CREATE TABLE `layoffs_staging2` (
  `company` varchar(255) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `industry` varchar(255) DEFAULT NULL,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` decimal(5,2) DEFAULT NULL,
  `date` date DEFAULT NULL,
  `stage` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Now I'll check the new empty table created
SELECT *
FROM world_layoffs.layoffs_staging2
;

-- then now insert the info from the initial staging table into the new staging table, with the new staging table having an extra row
INSERT INTO world_layoffs.layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (
PARTITION BY company, location, 
industry, total_laid_off,percentage_laid_off,`date`, stage, 
country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_staging;

-- Now I'll check the new table created
SELECT *
FROM world_layoffs.layoffs_staging2
;

-- Now I'll check the duplicates I want to delete, then delete
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE row_num >1;

DELETE
FROM world_layoffs.layoffs_staging2
WHERE row_num >1;


--           2. Standardize Data


-- check issues in the data and fixing it, I'll check each columns

-- in this data for example there are white spaces at the begining of the data in the company column, so I can easily just trim out the white spaces
-- first check the distinct company column and I'll see the white spaces(menas checking for data without duplicates present)
SELECT DISTINCT(company)
FROM world_layoffs.layoffs_staging2;

-- then I'll trim the white spaces
SELECT DISTINCT(TRIM(company))
FROM world_layoffs.layoffs_staging2;

-- then update the new table
UPDATE world_layoffs.layoffs_staging2
SET company = TRIM(company);

-- lookin at the industry column there are also some issues that needs fixing
-- first I'll look to fix the issues with the industry crypto, I want everything associated with cryptocurrency to be named crypto
-- first I'll call for everything associated with it 
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry LIKE 'Crypto%';

-- then update the data in this column and check the distinct data now
UPDATE world_layoffs.layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT(industry)
FROM world_layoffs.layoffs_staging2;

-- looking at distinct columns of location, country, date for any issues
SELECT DISTINCT(location)
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

-- for countries I'll remove the dot at the back united states
SELECT DISTINCT(country)
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE country LIKE 'United States%'
ORDER BY 1;

SELECT DISTINCT(country), TRIM(TRAILING '.' FROM country)
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

UPDATE world_layoffs.layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- for date I'll change it to an actual data column not text 
SELECT `date`
FROM world_layoffs.layoffs_staging2;

SELECT `date`,
`date` '%m/%d/%y'
FROM world_layoffs.layoffs_staging2;

UPDATE world_layoffs.layoffs_staging2
SET `date` = `date`
;

ALTER TABLE world_layoffs.layoffs_staging2
MODIFY COLUMN `date` DATE;

            -- 3. Look at Null and blank Values

-- the null values in total_laid_off, percentage_laid_off, and funds_raised_millions all look normal. I don't think I want to change that
-- I like having them null because it makes it easier for calculations during the EDA phase
-- so there isn't anything I want to change with the null values
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL
;

-- for industry there are some nulls and blanks
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL
OR industry = ''
;

-- it looks like airbnb is a travel, but this one just isn't populated.
-- I'm sure it's the same for the others. What we can do is
-- I'll write a query that if there is another row with the same company name, it will update it to the non-null industry values
-- makes it easy so if there were thousands I wouldn't have to manually check them all
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'airbnb%';

SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- I'll check for the nulls and blanks
SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;


-- I should set the blanks to nulls since those are typically easier to work with
UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- now I need to populate those nulls with the other table if possible

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- I need to check for the nulls and blanks again and I'll see that there's none
SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- I can check everything to check for nulls, it seems like only Bally's has a null
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL
OR industry = ''
;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';
            
            -- 4. remove any columns and rows that need to be removed

-- when deleting data it is important to be sure they should be deleted
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- I'll delete Useless data I can't really use
DELETE
 FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;
  
-- CHECking the table at whole I most likely do not need the row_number column, so I should alter table
SELECT * 
FROM world_layoffs.layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- cleaning data is not a straightforward thing, I just need to be as precise as possible



















