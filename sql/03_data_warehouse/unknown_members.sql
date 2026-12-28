-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Add John Doe Airline
SET IDENTITY_INSERT DW.dbo.DimAirlines ON;

INSERT INTO DW.dbo.DimAirlines (AirlineID, IATA_CODE, AIRLINE)
VALUES (0, '0X', 'Unknown Airline');

SET IDENTITY_INSERT DW.dbo.DimAirlines OFF;
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Add John Doe Airport
-- Lägger till John Doe Airport i DW för alla okända flygplatser i från FactFlights

-- Aktivera manuell insert på identity-kolumnen
SET IDENTITY_INSERT DW.dbo.DimAirports ON;

INSERT INTO DW.dbo.DimAirports (
    AirportID, IATA_CODE, AIRPORT, CITY, STATE, COUNTRY, LATITUDE, LONGITUDE
)
VALUES (
    0, '0JD', 'Unknown Airport', 'Unknown City', 'XX', 'N/A', 0, 0
);

-- Stäng av manuella inserts
SET IDENTITY_INSERT DW.dbo.DimAirports OFF;
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Add John Doe Route
SET IDENTITY_INSERT DW.dbo.DimRoutes ON;

INSERT INTO DW.dbo.DimRoutes (RouteID, ORIGIN_AIRPORT, DESTINATION_AIRPORT)
VALUES (0, '0JD', '0JD');

SET IDENTITY_INSERT DW.dbo.DimRoutes OFF;
GO
