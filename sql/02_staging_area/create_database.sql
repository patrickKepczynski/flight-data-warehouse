-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/02_CleanToStagingArea.dtsx

-- Execute SQL Task: Package\Create db StagingArea
IF NOT EXISTS (
    SELECT name FROM sys.databases WHERE name = 'StagingArea'
)
    CREATE DATABASE StagingArea
GO
