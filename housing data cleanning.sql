select * from public.housing_data2
 
ALTER TABLE housing_data2
RENAME COLUMN splitaddress TO splitpropertyaddress 

ALTER TABLE housing_data2
RENAME COLUMN splitcity TO splitpropertycity


CREATE TABLE housing_data2 (
    UniqueID INT PRIMARY KEY,
    ParcelID VARCHAR(50) NOT NULL,
    LandUse VARCHAR(100),
    PropertyAddress VARCHAR(255),
    SaleDate DATE,
    SalePrice NUMERIC(12, 2), -- Suitable for currency, e.g., up to 9,999,999,999.99
    LegalReference VARCHAR(100),
    SoldAsVacant BOOLEAN,
    OwnerName VARCHAR(100),
    OwnerAddress VARCHAR(255),
    Acreage NUMERIC(8, 4),
    TaxDistrict VARCHAR(100),
    LandValue NUMERIC(12, 2),
    BuildingValue NUMERIC(12, 2),
    TotalValue NUMERIC(12, 2),
    YearBuilt INT,
    Bedrooms INT,
    FullBath INT,
    HalfBath INT
);

-- It's also a good idea to add indexes to columns you'll search by frequently.
CREATE INDEX idx_parcel_id ON housing_data2 (ParcelID);
CREATE INDEX idx_property_address ON housing_data2 (PropertyAddress);

select * from public.housing_data2

-- data cleaning in SQL quaries 

--- populate property address data 
select propertyaddress from public.housing_data2
where propertyaddress is null 

select a.parcelid, a.propertyaddress, b.parcelid, b.propertyaddress, COALESCE(a.propertyaddress, b.propertyaddress)
from public.housing_data2 a
join public.housing_data2 b 
  on a.parcelid = b.parcelid
  and a.uniqueid <> b.uniqueid
  where a.propertyaddress is null 

-- Update the data 
  
UPDATE public.housing_data2 AS a
SET propertyaddress = COALESCE(a.propertyaddress, b.propertyaddress)
FROM public.housing_data2 AS b
WHERE
    a.parcelid = b.parcelid
    AND a.uniqueid <> b.uniqueid
    AND a.propertyaddress IS NULL;

---- Breaking out address into individual colums (add, city, state)


select propertyaddress from public.housing_data2


SELECT
   SUBSTRING(propertyaddress, 1, STRPOS(propertyaddress, ',') - 1) AS Address, 
   SUBSTRING(propertyaddress, STRPOS(propertyaddress, ',') + 1) AS Address
FROM public.housing_data2;


ALTER TABLE housing_data2
ADD COLUMN splitaddress VARCHAR(250);

UPDATE housing_data2
SET splitaddress = SUBSTRING(propertyaddress, 1, STRPOS(propertyaddress, ',') - 1);

ALTER TABLE housing_data2
ADD COLUMN splitcity VARCHAR(250);
 
UPDATE housing_data2
SET splitcity = SUBSTRING(propertyaddress, STRPOS(propertyaddress, ',') + 1);

select * from public.housing_data2



select owneraddress from public.housing_data2

SELECT
   SPLIT_PART(owneraddress, ',', 1) AS address,
   SPLIT_PART(owneraddress, ',', 2) AS city,
   SPLIT_PART(owneraddress, ',', 3) AS state
FROM
   public.housing_data2;

ALTER TABLE housing_data2
ADD COLUMN owneraddress_split VARCHAR(250);

UPDATE housing_data2
SET owneraddress_split =  SPLIT_PART(owneraddress, ',', 1);

ALTER TABLE housing_data2
ADD COLUMN Ownercity VARCHAR(250);
 
UPDATE housing_data2
SET Ownercity =  SPLIT_PART(owneraddress, ',', 2);

ALTER TABLE housing_data2
ADD COLUMN ownerstate VARCHAR(250);

UPDATE housing_data2
SET ownerstate  = SPLIT_PART(owneraddress, ',', 3);

select * from public.housing_data2
where owneraddress is not null 


---- Remove Duplicates
WITH Rownumcte AS (
    SELECT 
        uniqueid,  -- We only need the unique identifier to perform the delete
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

---- Delect the unused colume 

select * from public.housing_data2

alter table public.housing_data2
DROP COLUMN propertyaddress,
DROP COLUMN owneraddress,
DROP COLUMN saledate,
drop column taxdistrict;