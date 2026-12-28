-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Lookup: Package\Fill FactFlights\Lookup Airline
select * from [dbo].[DimAirlines]
GO

-- Lookup: Package\Fill FactFlights\Lookup Destination Airport
-- Lookup: Package\Fill FactFlights\Lookup Origin Airport
select * from [dbo].[DimAirports]
GO

-- Lookup: Package\Fill FactFlights\Lookup Routes
select * from [dbo].[DimRoutes]
GO
