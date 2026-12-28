-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/01_ImportRawDataToSourceSystems.dtsx

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Create Airlines table in SourceSystems
IF OBJECT_ID('SourceSystems.dbo.Airlines') IS NULL

    CREATE TABLE SourceSystems.dbo.Airlines 
(
        Dummy int
    )
GO

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Create Airports table in SourceSystems
IF OBJECT_ID('SourceSystems.dbo.Airports') IS NULL

    CREATE TABLE SourceSystems.dbo.Airports
 (
        Dummy int
    )
GO

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Create Flights table in SourceSystems
IF OBJECT_ID('SourceSystems.dbo.Flights') IS NULL

    CREATE TABLE SourceSystems.dbo.Flights 
(
        Dummy int
    )
GO
