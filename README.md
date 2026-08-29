# World Layoffs Data Cleaning (PostgreSQL)

## Overview

This repository contains a **Data Cleaning and Preprocessing project** executed in PostgreSQL using global company layoffs data (2020–2023) from [Kaggle](https://www.kaggle.com/datasets/swaptr/layoffs-2022). 

The raw dataset suffered from duplicates, unstandardized naming conventions, missing values, and incorrect column types. This script demonstrates how to transform raw data into an organized, validated, and production-ready staging layer for Exploratory Data Analysis (EDA).


## SQL Skills Applied

- **Staging Architecture:** Preserving raw source data with isolation tables (`LIKE ... INCLUDING ALL`).
- **Deduplication:** Removing exact duplicate records via Window Functions (`ROW_NUMBER() OVER PARTITION BY`) and PostgreSQL's native `ctid`.
- **Data Standardization:** Cleaning text formatting (`TRIM()`), unifying industry synonyms (`IN`), and fixing country naming artifacts.
- **Self-JOIN Updates:** Populating missing categorical values by cross-referencing valid company entries.
- **Type Casting:** Converting string formatted dates (`MM/DD/YYYY`) into native PostgreSQL `DATE` types.
- **Data Quality Filtering:** Dropping uninformative observations with dual NULLs in core metrics (`total_laid_off` & `percentage_laid_off`).


## Key Analysis & Preprocessing Findings

- **Duplicate Elimination:** Identified and purged exact duplicate rows across all combined parameters.
- **Missing Industry Imputation:** Successfully restored missing `industry` entries for major tech companies like Airbnb using existing historical records.
- **Category Unification:** Consolidated multiple entity variations (e.g., merging `Crypto Currency` and `CryptoCurrency` into `Crypto`).
- **Data Validation:** Filtered out incomplete observations lacking both `total_laid_off` and `percentage_laid_off` metrics.

