/*
-- TIME TRAVEL

SF Storage layer is on S3 / BLOB / GCS
When we store data there.
When we load data in S3 SF AUTO. makes chunks called Micro-Partitions to store data.
Each Micro-Partitions has uncompressed size = 50 – 500 MB0 and final size of 16 MB
Micro-Partitions are Immutable means if we update any data SF table SF retains original partitions and makes new partitions for new data
Original Partition is kept for x days (depending on Retention Period of that table).
When Retention Period expires (1- 90 days) data go into Fail Safe zone (Only for permanent tables) where it stays for 7 more days. 
For Temp / Transient table = 0 Days.
Retention Period can be disabled but Not Fail Safe.
We can change Retention Period limit as well.
By DEFAULT Tables have Parent’s (Schema) Retention Period – 1 day.


-- FAIL SAFE
-- Once Time Travel Period is Over >> Data enter into Fail Safe for 7 days -- Only for Permanent Tables
-- Non- Configuarble
-- Only SNOWFLAKE Team can Recover


*/

Select * from FIN;

SHOW TABLES; -- DEFAULT "retention_time" = 1 day

ALTER TABLE FIN SET DATA_RETENTION_TIME_IN_DAYS = 10; -- Changed 

-- Since every SCHAME has DEFAULT " Retention_Time = 1 " Days so tables alswo take it as 1 day by DEAFULT.
-- It follwos Parent Strategy if not specified.

SHOW SCHEMAS;  -- 1 day

ALTER SCHEMA LALIT_SCHEMA SET DATA_RETENTION_TIME_IN_DAYS = 80;

SHOW SCHEMAS;

-- AUTOMATICALLY all Tables in SCHEMA will also get DEAFULT = 15 Days

SHOW TABLES;

Select * from FIN;

-- PROBLEM_1

-- Accidently DROP Schema

DROP SCHEMA LALIT_SCHEMA;

-- Solution

UNDROP SCHEMA LALIT_SCHEMA; -- Restored Back due to Retention_Time Period -- TIME TRAVEL.

SHOW TABLES IN SCHEMA LALIT_DB.LALIT_SCHEMA;

SELECT CURRENT_ROLE();

-- Still if you can't see Tables after Restoring Schema

GRANT USAGE ON DATABASE LALIT_DB TO ROLE ACCOUNTADMIN;

GRANT USAGE ON SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE ACCOUNTADMIN;

GRANT SELECT ON ALL TABLES IN SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE ACCOUNTADMIN;

SELECT * FROM Fin;



-- PROBLEM_2

-- Accidental DML Operation done.

UPDATE Fin SET UNITSSOLD = 0; 

SELECT UNITSSOLD FROM Fin;


-- Solutions

-- 3 Ways to Access Historical data in TIME TRAVEL.

-- Solution_1 

-- At Specific Time / Day

Select * from Fin;

Select * from FIN AT (timestamp => '2026-11-28 19:49:00'::TIMESTAMP_NTZ);-- Works now

-- way_2

-- To Query 5/10 Minute back data

Select * from FIN AT (OFFSET => -603); -- Take Time in Seconds


-- Way_3

-- Based on Query_ID -- BEST

-- Find the Query_ID -- Query Profile

Select * from FIN BEFORE (statement => '01c8b9af-020a-1c3d-0013-6fbe0002af02'); -- See Original data


-- Note :- Analytics Team downstream may have been using that Data

-- Take help of "Zero Copy Clone" so that his work in Not impacted.


-- No of Bytes allocated -- INFO

-- Columns
    -- Active_Bytes
    -- Time_Travel_Bytes

Select * from SNOWFLAKE.ACCOUNT_USAGE.TABLE_STORAGE_METRICS
