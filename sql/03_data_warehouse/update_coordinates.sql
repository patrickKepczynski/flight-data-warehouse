-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Update Coordinates
-- Uppdaterar ECP
UPDATE DW.dbo.DimAirports
SET LATITUDE = 30.3548514, LONGITUDE = -85.7995134
WHERE IATA_CODE = 'ECP';

-- Uppdaterar PBG
UPDATE DW.dbo.DimAirports
SET LATITUDE = 44.6575354, LONGITUDE = -73.4669606
WHERE IATA_CODE = 'PBG';

-- Uppdaterar UST
UPDATE DW.dbo.DimAirports
SET LATITUDE = 29.9543855, LONGITUDE = -81.3428911
WHERE IATA_CODE = 'UST';
GO
