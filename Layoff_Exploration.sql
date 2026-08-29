
-- SQL Project - Data Cleaning (PostgreSQL version)
-- https://www.kaggle.com/datasets/swaptr/layoffs-2022
-- Assume que a tabela "layoffs" ja existe e ja esta populada (schema public)

SELECT *
FROM layoffs;

CREATE TABLE layoffs_staging
(LIKE layoffs INCLUDING ALL);

INSERT INTO layoffs_staging
SELECT * FROM layoffs;


-- 1. Remove Duplicates

SELECT *
FROM layoffs_staging;

SELECT company, industry, total_laid_off, "date",
    ROW_NUMBER() OVER (
        PARTITION BY company, industry, total_laid_off, "date"
    ) AS row_num
FROM layoffs_staging;


SELECT *
FROM (
    SELECT company, industry, total_laid_off, "date",
        ROW_NUMBER() OVER (
            PARTITION BY company, industry, total_laid_off, "date"
        ) AS row_num
    FROM layoffs_staging
) duplicates
WHERE row_num > 1;

SELECT *
FROM layoffs_staging
WHERE company = 'Oda';

SELECT *
FROM (
    SELECT company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions,
        ROW_NUMBER() OVER (
            PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
) duplicates
WHERE row_num > 1;

WITH duplicates_cte AS (
    SELECT ctid,
        ROW_NUMBER() OVER (
            PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
)
DELETE FROM layoffs_staging
WHERE ctid IN (
    SELECT ctid FROM duplicates_cte WHERE row_num > 1
);

CREATE TABLE layoffs_staging2 (
    company text,
    location text,
    industry text,
    total_laid_off int,
    percentage_laid_off text,
    "date" text,
    stage text,
    country text,
    funds_raised_millions int,
    row_num int
);

INSERT INTO layoffs_staging2
    (company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions, row_num)
SELECT company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, "date", stage, country, funds_raised_millions
    ) AS row_num
FROM layoffs_staging;

DELETE FROM layoffs_staging2
WHERE row_num >= 2;


-- 2. Standardize Data

SELECT *
FROM layoffs_staging2;

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Bally%';

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'airbnb%';

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

UPDATE layoffs_staging2 AS t1
SET industry = t2.industry
FROM layoffs_staging2 AS t2
WHERE t1.company = t2.company
  AND t1.industry IS NULL
  AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = ''
ORDER BY industry;

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

SELECT *
FROM layoffs_staging2;

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY country;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY country;

SELECT *
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET "date" = TO_DATE("date", 'MM/DD/YYYY')::text;

ALTER TABLE layoffs_staging2
    ALTER COLUMN "date" TYPE DATE USING "date"::date;

SELECT *
FROM layoffs_staging2;


-- 3. Look at Null Values

-- nulls in total_laid_off, percentage_laid_off, and funds_raised_millions are left as is


-- 4. Remove columns and rows not needed

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL;

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

DELETE FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2;

ALTER TABLE layoffs_staging2
    DROP COLUMN row_num;

SELECT *
FROM layoffs_staging2;

