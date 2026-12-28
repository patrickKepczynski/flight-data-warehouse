-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Truncate DimAirlines
TRUNCATE TABLE DW.dbo.DimAirlines;
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Truncate DimAirports
TRUNCATE TABLE DW.dbo.DimAirports
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Truncate DimDate
TRUNCATE TABLE DW.dbo.DimRoutes
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Truncate DimRoutes
TRUNCATE TABLE DW.dbo.DimRoutes
GO

-- Execute SQL Task: Package\Truncate FactFlights
TRUNCATE TABLE DW.dbo.FactFlights
GO
