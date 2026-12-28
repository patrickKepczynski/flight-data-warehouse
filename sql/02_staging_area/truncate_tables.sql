-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/02_CleanToStagingArea.dtsx

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Truncate Airlines
TRUNCATE TABLE StagingArea.dbo.Airlines
GO

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Truncate Airports
TRUNCATE TABLE StagingArea.dbo.Airports
GO

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Truncate Flights
TRUNCATE TABLE StagingArea.dbo.Flights
GO

-- Execute SQL Task: Package\Truncate Routes
TRUNCATE TABLE StagingArea.dbo.Routes
GO
