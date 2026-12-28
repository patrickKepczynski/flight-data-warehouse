-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create db DW
IF NOT EXISTS (
    SELECT name FROM sys.databases WHERE name = 'DW'
)
    CREATE DATABASE DW
GO
