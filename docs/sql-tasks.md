# SQL inside the SSIS packages

An index of the original 33 Execute SQL task statements and the data flow lookup queries, extracted into [`sql/`](../sql/). Files are grouped by package and purpose. The SSIS precedence constraints determine execution order, not the order listed here. Original Swedish code comments are retained.

> [!WARNING]
> The scripts include destructive `TRUNCATE` statements and known schema conflicts. See [known limitations](#known-limitations).

[00_Orchestrator](../FlightData_SSIS_Project/FlightData_SSIS_Project/00_Orchestrator.dtsx) runs the three packages below and contains no SQL.

## 01_ImportRawDataToSourceSystems

[Source package](../FlightData_SSIS_Project/FlightData_SSIS_Project/01_ImportRawDataToSourceSystems.dtsx) | 7 SQL tasks

| File | Tasks |
| --- | --- |
| [create_database.sql](../sql/01_source_systems/create_database.sql) | Create db SourceSystems |
| [create_tables.sql](../sql/01_source_systems/create_tables.sql) | Create Airlines, Airports and Flights tables in SourceSystems |
| [truncate_tables.sql](../sql/01_source_systems/truncate_tables.sql) | Truncate Airlines, Airports and Flights |

## 02_CleanToStagingArea

[Source package](../FlightData_SSIS_Project/FlightData_SSIS_Project/02_CleanToStagingArea.dtsx) | 9 SQL tasks

| File | Tasks |
| --- | --- |
| [create_database.sql](../sql/02_staging_area/create_database.sql) | Create db StagingArea |
| [create_tables.sql](../sql/02_staging_area/create_tables.sql) | Create Airlines, Airports, Flights and Routes tables in StagingArea |
| [truncate_tables.sql](../sql/02_staging_area/truncate_tables.sql) | Truncate Airlines, Airports, Flights and Routes |

## 03_LoadToDW

[Source package](../FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx) | 17 SQL tasks, 4 lookup components

| File | Tasks |
| --- | --- |
| [create_database.sql](../sql/03_data_warehouse/create_database.sql) | Create db DW |
| [create_tables.sql](../sql/03_data_warehouse/create_tables.sql) | Create DimAirlines, DimAirports, DimDate, DimRoutes and FactFlights tables |
| [usp_FillDimDate.sql](../sql/03_data_warehouse/usp_FillDimDate.sql) | Create usp_FillDimDate, the Swedish and English calendar procedure |
| [fill_dim_date.sql](../sql/03_data_warehouse/fill_dim_date.sql) | Fill DimDate for 2015 |
| [truncate_tables.sql](../sql/03_data_warehouse/truncate_tables.sql) | Truncate DimAirlines, DimAirports, DimDate, DimRoutes and FactFlights |
| [unknown_members.sql](../sql/03_data_warehouse/unknown_members.sql) | Add John Doe (unknown member) Airline, Airport and Route |
| [update_coordinates.sql](../sql/03_data_warehouse/update_coordinates.sql) | Update Coordinates for ECP, PBG and UST |
| [dimension_lookups.sql](../sql/03_data_warehouse/dimension_lookups.sql) | Lookup Airline, Origin Airport, Destination Airport and Routes (data flow base queries) |

## Known limitations

- The initial source creation statements contain only a `Dummy int` column, but the data flows expect the full CSV schema.
- Dimension DDL does not fully match the data flows and model; for example, it uses `IATACode` where lookups expect `IATA_CODE`. Routes also require `ORIGIN_AIRPORT` and `DESTINATION_AIRPORT`.
- The task named `Truncate DimDate` actually targets `DimRoutes` and can erase data loaded in a parallel branch.

See [Reproducing the project](../README.md#reproducing-the-project) for the full list of deployment issues.
