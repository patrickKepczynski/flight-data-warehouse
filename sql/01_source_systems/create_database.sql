-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/01_ImportRawDataToSourceSystems.dtsx

-- Execute SQL Task: Package\Create db SourceSystems
IF NOT EXISTS (
    SELECT name 
    FROM sys.databases 
    WHERE name = 'SourceSystems'
)
    CREATE DATABASE SourceSystems
GO
