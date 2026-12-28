-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Fill DimDate
EXEC usp_FillDimDate '2015-01-01', '2015-12-31'
GO
