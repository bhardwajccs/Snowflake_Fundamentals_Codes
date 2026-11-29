/*

ZERO COPY CLONING

Backups of DB, Tables for TESTING or diff needs.
Traditional DB we make backups and once used then we drop those Backups
But in SF it’s very smooth no need of Dropping.
SF Cloning is without any storage cost


When we store data in SF micro partitions created at Storage layer.
   SF keeps Metadata (holding info about micro partitions) in Cloud Service layer. So, queries like Count, Max are answered from Metadata layer.
      If we clone tables SF doesn’t clone the Micro partitions but rather make diff Metadata copy referring to original micro partitions. So,SAVE storage cost in Clones.


*/

-- Clone DB
-- Not clones Internal Stages and External Tables.
-- If we clone DB / Tables SF charges No Storage Cost.

Create or replace database Fin_Clone
    CLONE LALIT_DB;

-- Clone Table

CREATE or replace TABLE Fin_Clone CLONE Fin;

Select * from Fin_Clone;

-- To See storage cost in 'Active Bytes col' = 0;

Select * from INFORMATION_SCHEMA.table_storage_metrics where table_catalog = 'LALIT_DB';

-- How you identify is table is Clone or Not
    
-- If ID != CLONE_GROUP_ID    -- Then YES Clone.

Select * from INFORMATION_SCHEMA.table_storage_metrics where table_catalog = 'LALIT_DB';


-- NOTE_1

-- New DML in Clone Table -- then SF will charge as for that new data new Micro- Partitions will be created.


-- NOTE_2

-- If we make any DML changes in Parent copy does it impacts in Clone copy -- NOOOOO

-- So these are two indpendent copies means changes on any table Not imapcts other -- CLONE is SNAPSHOT Copy

-- If we DROP Original table -- Still Clone is there.

-- Delete from PARENT

TRUNCATE Table Fin;

-- UNDROP TABLE Courses;

DROP TABLE Fin;

-- Child -- No Change

Select * from FIN_CLONE;

Undrop table Fin;

-- NOTE_3

-- If Base Table was using in Analytics -- Reports will Fail.
-- Noe we have created Clone of that Table.
-- But we can't ask PBI guy to use this Cloned table now.

-- Solution

-- time Travel + Copy Clone

Select * from Fin; -- PBI Used

DROP Table Fin;

Create table Fin_Cloned_PBI 
Clone Fin BEFORE (STATEMENT => '01c8ba01-020a-24ff-0013-6fbe0003da1e'); 

-- Finally SWAP on PRODUCTION Side

Alter table Fin
    SWAP WITH Fin_Cloned_PBI;

Select * from Fin; -- PBI Guy still gets data indirectly by cloned copy.

