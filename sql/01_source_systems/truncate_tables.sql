-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/01_ImportRawDataToSourceSystems.dtsx

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Truncate Airlines
TRUNCATE TABLE SourceSystems.dbo.Airlines
GO

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Truncate Airports
TRUNCATE TABLE SourceSystems.dbo.Airports
GO

-- Execute SQL Task: Package\Loading Raw Data into SourceSystems\Truncate Flights
TRUNCATE TABLE SourceSystems.dbo.Flights
GO
