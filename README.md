# 🏘️ Nashville Housing Data Cleaning in SQL

### Table of Contents
- [Project Overview](#project-overview)
- [Data Source](#data-source)
- [Tools](#tools)
- [Data Cleaning Steps](#data-cleaning-steps)
- [Data Analysis Snippet](#data-analysis-snippet)
- [Project Outcome](#project-outcome)

### Project Overview
---
This project focuses on cleaning and preparing raw housing data from Nashville for analysis. The primary goal was to standardize addresses, handle missing values, remove duplicate entries, and restructure the data to make it more usable for querying and visualization.

---
### Data Source
The dataset used for this project is `Nashville Housing Data for Data Cleaning.csv`, containing information on property sales, addresses, land use, and property values.

---
### Tools
- **SQL (PostgreSQL)**: Used for all data cleaning and transformation tasks.

---
### Data Cleaning Steps
The following steps were performed to clean the dataset:
1.  **Populate Missing Property Addresses**: Identified and filled null `PropertyAddress` values by matching `ParcelID`s across records.
2.  **Standardize and Split Addresses**: Broke down `PropertyAddress` and `OwnerAddress` into individual columns for street, city, and state to improve usability.
3.  **Remove Duplicate Records**: Used a Common Table Expression (CTE) with the `ROW_NUMBER()` window function to identify and delete duplicate rows.
4.  **Delete Unused Columns**: Removed redundant columns like the original address fields and `TaxDistrict` to create a cleaner final table.

---
### Data Analysis Snippet
An interesting feature of this project was the use of a CTE to efficiently remove duplicate records without creating a separate temporary table.

```sql
WITH Rownumcte AS (
    SELECT 
        uniqueid,
        ROW_NUMBER() OVER (
            PARTITION BY 
                parcelid,
                propertyaddress,
                saledate,
                legalreference
            ORDER BY
                uniqueid
        ) AS row_num
    FROM 
        public.housing_data2
)
DELETE FROM public.housing_data2
WHERE uniqueid IN (
    SELECT uniqueid FROM Rownumcte WHERE row_num > 1
);
```

---
### Project Outcome
The cleaning process resulted in a standardized, de-duplicated, and well-structured dataset. The final table is optimized for analysis, making it easier to perform tasks like market trend analysis, property value assessment, or building predictive models.
