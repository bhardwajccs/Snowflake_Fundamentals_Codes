
-- Data Masking

-- dynamic masking operates in transit at query execution time, rather than permanently altering the data stored at rest.

-- Masking POLICY

CREATE OR REPLACE MASKING POLICY PI_MASKING 
AS (CARD String)
RETURNS STRING ->
    CASE
     WHEN CURRENT_ROLE() IN ('ACCOUNTADMIN') THEN CARD
     WHEN CURRENT_ROLE() IN ('Role1') THEN regexp_replace(card, substring(1,7), '########')
     WHEN CURRENT_ROLE() IN ('SYSADMIN') THEN '$$$$$$$$$$'
     ELSE '****Sorry, data can not be accessed ***'
    END;


-- Another POLICY

CREATE OR REPLACE MASKING POLICY PII AS (PAN String)
    RETURNS STRING ->
    CASE
     WHEN CURRENT_ROLE() IN ('ACCOUNTADMIN') THEN PAN
     WHEN CURRENT_ROLE() IN ('Role1') THEN regexp_replace(PAN, substring(1,4), '####')
     WHEN CURRENT_ROLE() IN ('SYSADMIN') THEN '$$$$$$$$$$'
     ELSE '****Sorry, data can not be accessed ***'
    END;

Select CURRENT_ROLE();


-- Use Masking Policy while Making table..

CREATE OR REPLACE TABLE CREDIT_CARD_CUSTOMER
    (
        ID Number,
        First_Name String,
        Last_Name String,
        DoB String,
        CreditCard String masking policy PI_MASKING,
        PAN String,
        Country String,
        City String
    );

    INSERT INTO CREDIT_CARD_CUSTOMER VALUES
       (1, 'Lalit', 'Kumar','09-01-1988', '3437465566', 'ABCD', 'San Jose', 'Costa Rica'),
       (2, 'Jenish', 'Kumar','09-01-1988', '3434565566', 'ABCD', 'San Jose', 'Costa Rica'),
       (3, 'Rahul', 'Kumar','09-01-1988', '3437465789', 'ABCD', 'San Jose', 'Costa Rica'),
       (4, 'Ram', 'Kumar','09-01-1988', '3437465234', 'ABCD', 'San Jose', 'Costa Rica'),
       (5, 'Lalit', 'Kumar','09-01-1988', '3437465566', 'ABCD', 'San Jose', 'Costa Rica'),
       (6, 'Lalit', 'Kumar','09-01-1988', '3437465566', 'ABCD', 'San Jose', 'Costa Rica');
       

    -- DESC Table
    -- See Policy Name column
    DESC TABLE CREDIT_CARD_CUSTOMER;


    -- If table Exists how to apply Policy

    ALTER TABLE IF EXISTS CREDIT_CARD_CUSTOMER MODIFY COLUMN CreditCard SET MASKING POLICY PI_Masking;

    -- Do for PAN

     ALTER TABLE IF EXISTS CREDIT_CARD_CUSTOMER MODIFY COLUMN PAN SET MASKING POLICY PII;


     DESC TABLE CREDIT_CARD_CUSTOMER;

        -- User1 and Role1

        GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE ROLE1;

        -- DB ACCESS
        
        GRANT USAGE ON DATABASE LALIT_DB TO ROLE Role1;
        
        -- Schema ACCESS
        
        GRANT USAGE ON SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE Role1;
        GRANT SELECT , INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE Role1;
        
        -- Grant Access on All Existing TABLES
        
        GRANT SELECT ON ALL TABLES IN SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE Role1;
        
        -- FUTURE
        
        GRANT SELECT ON FUTURE TABLES IN SCHEMA LALIT_DB.LALIT_SCHEMA TO ROLE Role1;
        
        -- Verify
        
        SHOW GRANTS TO ROLE Role1;
     
     
     -- TEST via diff Roles
     
     -- ACCOUNTADMIN

     Select * from CREDIT_CARD_CUSTOMER; -- ADMIN see all Data

     -- Role1
     Select * from CREDIT_CARD_CUSTOMER; -- Partial Masking

     -- SYSADMI9N
     
     Select * from CREDIT_CARD_CUSTOMER; -- Full Masking

     -- SYSADMIN
     -- Even if exact filter value is given in Masking is there it will not show the result
     -- Good thing of Masking
     
     Select * from CREDIT_CARD_CUSTOMER where creditcard = '3437465566'; -- No shows data

     
     -- remove UNMASK Policy
     -- ACCOUNTADMIN
     ALTER TABLE IF EXISTS CREDIT_CARD_CUSTOMER MODIFY COLUMN PAN UNSET MASKING POLICY;


     -- ADMIN
     -- GOVERANCE and Masking Plociies
     
     DROP TABLE CREDIT_CARD_CUSTOMER;

     DROP MASKING POLICY IF EXISTS PI_MASKING;
     DROP MASKING POLICY IF EXISTS PII;
