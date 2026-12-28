# Flight Data Warehouse

**End-to-end data warehousing and analytical modelling for airline performance, using SQL Server, SSIS, SSAS Tabular and DAX.**

[![SQL Server](https://img.shields.io/badge/SQL%20Server-Data%20Warehouse-CC2927)](https://learn.microsoft.com/en-us/sql/sql-server/)
[![SSIS](https://img.shields.io/badge/SSIS-ETL-0078D4)](https://learn.microsoft.com/en-us/sql/integration-services/sql-server-integration-services)
[![T-SQL](https://img.shields.io/badge/T--SQL-Data%20Engineering-24577B)](https://learn.microsoft.com/en-us/sql/t-sql/language-reference)
[![SSAS Tabular](https://img.shields.io/badge/SSAS-Tabular%20Model-117865)](https://learn.microsoft.com/en-us/analysis-services/tabular-models/tabular-models-ssas)
[![Power Query](https://img.shields.io/badge/Power%20Query-M-F2C811)](https://learn.microsoft.com/en-us/powerquery-m/)
[![DAX](https://img.shields.io/badge/DAX-Analytics-D97706)](https://learn.microsoft.com/en-us/dax/)

> [!IMPORTANT]
> **Project status — completed educational project (2025).** The screenshots show the original populated SSAS model. The archived Visual Studio solutions, ETL packages and semantic model are preserved for technical review. The original databases and CSV files are not included. The archived code has been reviewed statically but not re-executed; see [Reproducing the project](#reproducing-the-project) for known deployment issues.

[SQL code](sql/) | [Power Query M](power-query/) | [DAX measures](docs/measures.dax) | [SSAS model](TabularProjectFlightData/TabularProjectFlightData/Model.bim) | [Svenska](#svenska)

## Overview

I built a dimensional data warehouse to analyse flight delays across airlines, routes and airports in 2015. The project takes three CSV datasets through a multi-stage ETL pipeline, resolves dimension keys in SQL Server and exposes the results through an SSAS Tabular semantic model.

| Metric | Recorded project evidence |
| --- | ---: |
| Flight records in the original SSAS model | **5,819,079** |
| SQL Server database layers | 3 |
| SSIS packages | 4 |
| Data flow tasks | 11 |
| Execute SQL tasks | 33 |
| Dimensional model | 1 fact table, 4 dimensions |
| Model relationships | 5 (4 active, 1 inactive) |
| DAX measures / hierarchies | 5 / 2 |

*The flight count comes from the original SSAS data-view screenshot; the remaining counts describe the archived implementation.*

## Tech stack

| Area | Technologies |
| --- | --- |
| Data integration | SQL Server Integration Services (SSIS), flat-file sources, OLE DB |
| Data engineering | SQL Server 2022 project target, T-SQL, staged full-refresh ETL |
| Data modelling | Dimensional warehouse, SSAS Tabular (compatibility level 1500) |
| Semantic layer | Power Query M, DAX, relationships and hierarchies |
| Development tools | Visual Studio, SQL Server Data Tools (SSDT) |

## Features

- **Orchestrated ETL:** a parent SSIS package runs three child packages in sequence, separating raw ingestion, staging and dimensional loading.
- **Dataset preparation:** type conversion, date-key generation, time formatting, airport-code validation and handling of missing delay values.
- **Dimensional modelling:** separate date, airline, airport and route dimensions connected to flight transactions; distinct origin–destination combinations define routes.
- **Key resolution:** lookups map business identifiers to warehouse keys, with an unknown-member fallback for unmatched values.
- **Semantic modelling:** a shared airport dimension represents both origin and destination roles through active and inactive relationships.
- **Analytical measures:** five DAX measures for flight delays and punctuality, with date and airport hierarchies for analysis.

## Architecture

The SSIS orchestrator controls the order of the three ETL stages. Data moves through three SQL Server databases before being imported into the in-memory Tabular model.

```mermaid
flowchart TD
    CSV["CSV files: flights, airlines and airports"]
    O["00 Orchestrator"]
    I["01 Import raw data"]
    S["02 Clean and stage"]
    L["03 Load data warehouse"]
    CSV --> I
    O -.-> I
    O -.-> S
    O -.-> L
    I --> SRC["SourceSystems database"]
    SRC --> S
    S --> STG["StagingArea database"]
    STG --> L
    subgraph DW["DW database"]
        D["Date, airline, airport and route dimensions"]
        F["FactFlights"]
        D -->|Key lookups| F
    end
    L --> D
    L --> F
    D --> M["SSAS Tabular"]
    F --> M
    M --> A["DAX measures and hierarchies"]
```

*Solid arrows show data flow or dimension-key dependencies; dotted arrows indicate package orchestration. SSAS imports the warehouse tables through Power Query M.*

### ETL implementation

| Package | Responsibility | Data flows / SQL tasks |
| --- | --- | ---: |
| [00 Orchestrator](FlightData_SSIS_Project/FlightData_SSIS_Project/00_Orchestrator.dtsx) | Executes the three ETL packages in order. | 0 / 0 |
| [01 ImportRawDataToSourceSystems](FlightData_SSIS_Project/FlightData_SSIS_Project/01_ImportRawDataToSourceSystems.dtsx) | Loads the three flat files into SQL Server using OLE DB fast load. | 3 / 7 |
| [02 CleanToStagingArea](FlightData_SSIS_Project/FlightData_SSIS_Project/02_CleanToStagingArea.dtsx) | Standardises date and time fields, prepares flight attributes and creates distinct origin–destination pairs. | 4 / 9 |
| [03 LoadToDW](FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx) | Loads the dimensions, generates a Swedish and English calendar, resolves dimension keys and writes flight facts. | 4 / 17 |
| **Total** | | **11 / 33** |

The T-SQL from all 33 Execute SQL tasks, plus the lookup queries in the data flow, is extracted into [`sql/`](sql/) for reading directly on GitHub. The [SQL index](docs/sql-tasks.md) links each task to its file. The original Swedish code comments are retained.

### SSIS implementation

The original SSIS implementation separates ingestion, cleansing and warehouse loading into individually orchestrated packages. The screenshots below show the package designer, with the original Swedish annotations retained, in ETL execution order.

> [!NOTE]
> The package-designer screenshots show the current design-time view of the archived packages and do not document a new execution. The [historical execution evidence](#03--data-warehouse-loading) is from the original 2025 project run.

<details>
<summary>ETL orchestration and raw data ingestion</summary>

**00 — Orchestration**

![SSIS orchestrator linking the three packages](docs/screenshots/ssis-orchestrator.webp)

The master package runs ingestion, staging and warehouse loading in sequence.

**01 — Raw ingestion**

![Raw ingestion control flow for airports, airlines and flights](docs/screenshots/ssis-raw-import.webp)

The package creates source tables, truncates the previous contents and loads the three flat-file sources. The raw import screenshot shows validation icons because the original connections or input files are unavailable locally.

</details>

#### 02 — Transformation and staging

![SSIS Fill Flights data flow showing sorting, date and time formatting, IATA code validation and staging](docs/screenshots/ssis-fill-flights.webp)

The data flow sorts flight records, prepares date keys and time fields, handles invalid or missing airline and airport codes, validates cancellation reasons, converts column types and normalises missing delay values before loading the staging area.

<details>
<summary>Staging package control flow</summary>

![Staging package control flow, including route generation](docs/screenshots/ssis-staging.webp)

</details>

#### 03 — Data warehouse loading

![Data warehouse loading control flow showing the airport, airline, route and date dimensions and the flight fact table](docs/screenshots/ssis-load-warehouse.webp)

The package creates and loads dimensions before the flight fact table, adds unknown dimension members and corrects missing airport coordinates. The original implementation uses a truncate-and-reload approach.

<details>
<summary>Historical execution evidence (2025)</summary>

![Historical successful SSIS execution showing more than 5.8 million processed flight records](docs/screenshots/ssis-historical-execution.webp)

Captured during the original project execution; the current design-time screenshots do not document a new run.

</details>

### SSAS Tabular semantic model

![Original SSAS Tabular model showing FactFlights and four dimensions](docs/screenshots/model.png)

*Original model diagram. FactFlights shares DimAirports with an active origin-airport relationship and an inactive destination-airport relationship (dotted line).*

| Table | Role |
| --- | --- |
| FactFlights | Flight-level observations, flight delay values and dimensional keys |
| DimDate | Calendar attributes and a year, quarter, Swedish month and weekday hierarchy |
| DimAirlines | Airline identifiers and names |
| DimAirports | Airport attributes and a country, state, city and airport hierarchy |
| DimRoutes | Distinct origin–destination pairs |

## Model output and engineering decisions

![Original SSAS data view with flight records, DAX editor and total model row count](docs/screenshots/fact-flights.png)

*Historical model output showing 5,819,079 flight rows and the original punctuality calculation.*

The staging logic expects three-character airport codes. Five-digit identifiers are replaced with `0JD`; unmatched lookup values use warehouse key `0`. This retains affected flights in the overall totals, but loses their airport and route detail. A reference mapping from numeric airport identifiers to airport codes would preserve that information.

### DAX measures

| Measure | Interpretation |
| --- | --- |
| MaxArrivalDelayHours | Largest stored arrival delay, converted from minutes to hours |
| AvgArrivalDelayMinutes | Mean stored arrival delay, without an explicit cancellation filter |
| DelayedFlightsCount | Non-cancelled flights with a positive stored arrival delay |
| OnTimeFlightsCount | Non-cancelled flights with exactly zero minutes of stored arrival delay |
| FlightsOnTimePercentage | Exact-zero count divided by all non-cancelled flights, multiplied by 100 |

[View the original DAX definitions](docs/measures.dax).

<details>
<summary>Interpreting the original 2.47% punctuality figure</summary>

This figure is not a standard on-time performance KPI. The original measure excludes early arrivals from its numerator, while the staging pipeline replaces missing delay values with zero, which can count unknown results as exactly on time. For operational reporting, I would preserve missing values, distinguish early arrivals from delays and agree on a punctuality threshold before comparing airlines.

</details>

## Project structure

```text
flight-data-warehouse/
├── README.md
├── LICENSE
├── .gitattributes
├── .gitignore
├── FlightData_SSIS_Project/
│   ├── FlightData_SSIS_Project.sln
│   └── FlightData_SSIS_Project/
│       ├── 00_Orchestrator.dtsx
│       ├── 01_ImportRawDataToSourceSystems.dtsx
│       ├── 02_CleanToStagingArea.dtsx
│       ├── 03_LoadToDW.dtsx
│       ├── FlightData_SSIS_Project.database
│       ├── FlightData_SSIS_Project.dtproj
│       └── Project.params
├── TabularProjectFlightData/
│   ├── TabularProjectFlightData.sln
│   └── TabularProjectFlightData/
│       ├── Model.bim
│       ├── Model.bim.layout
│       └── TabularProjectFlightData.smproj
├── sql/                          # T-SQL extracted from the SSIS packages
│   ├── 01_source_systems/
│   ├── 02_staging_area/
│   └── 03_data_warehouse/
├── power-query/                  # M partitions extracted from Model.bim
│   ├── DimAirlines.pq
│   ├── DimAirports.pq
│   ├── DimDate.pq
│   ├── DimRoutes.pq
│   └── FactFlights.pq
└── docs/
    ├── sql-tasks.md
    ├── measures.dax
    ├── tech-stack.svg
    └── screenshots/
        ├── model.png
        ├── fact-flights.png
        ├── ssis-orchestrator.webp
        ├── ssis-raw-import.webp
        ├── ssis-fill-flights.webp
        ├── ssis-staging.webp
        ├── ssis-load-warehouse.webp
        └── ssis-historical-execution.webp
```

### Extracted source code

The files in `sql/` and `power-query/`, and [`docs/measures.dax`](docs/measures.dax), are copies for convenient inspection. The SSIS packages and `Model.bim` remain the original source: the project does not read the extracted files, so changes to them have no effect on it.

Each file names its source package or model, and SQL blocks also name the SSIS task or lookup component. SQL is grouped by purpose, not execution order, which is set by the SSIS precedence constraints. `GO` separators were added between blocks. The lookup files contain the base queries; SSIS adds the key filters from its parameterised lookup settings. The scripts include destructive `TRUNCATE` statements and the known issues listed under [Reproducing the project](#reproducing-the-project).

### Explore the implementation

- [SSIS solution](FlightData_SSIS_Project/FlightData_SSIS_Project.sln): orchestration, ETL packages and project configuration.
- [SSAS solution](TabularProjectFlightData/TabularProjectFlightData.sln): semantic model, table partitions, measures and model layout.
- [Model.bim](TabularProjectFlightData/TabularProjectFlightData/Model.bim): original Tabular model definition, including five Power Query partitions.

## Reproducing the project

The project is provided as a historical portfolio example, rather than a turnkey deployment. To recreate it, use a compatible Visual Studio environment with SSIS and Analysis Services project support, SQL Server, an SSAS Tabular instance and the original flights, airlines and airports CSV files.

> [!WARNING]
> The ETL uses full refreshes and contains destructive TRUNCATE statements. Use a disposable SQL Server environment. The following known issues must be addressed before a clean deployment.

1. Configure the CSV paths for `airlines.csv`, `airports.csv` and `flights.csv`, and review the local Windows authentication and connection settings.
2. Supply complete source table schemas: the initial source creation statements contain only a `Dummy int` column, but the data flows expect the full CSV schema.
3. Align dimension DDL with the data flows and model; for example, the DDL uses `IATACode` where lookups expect `IATA_CODE`. Routes also require `ORIGIN_AIRPORT` and `DESTINATION_AIRPORT`.
4. Correct the task named `Truncate DimDate`, which actually targets `DimRoutes` and can erase data loaded in a parallel branch.
5. Validate dimension and fact row counts, unknown keys and delay values before processing the Tabular model.

## Lessons learned

This project illustrates why data quality and semantic definitions matter as much as the final analytical model. The next steps would be complete reproducible source schemas, consistent key mappings, explicit treatment of missing delay data and automated validation between ETL stages.

**Author:** Patrick Kepczynski | Educational project, 2025.

---

## Svenska

**Datalager för analys av flygförseningar med SQL Server, SSIS, SSAS Tabular och DAX.**

> [!IMPORTANT]
> **Projektstatus:** Avslutat utbildningsprojekt från 2025. Skärmbilderna visar den ursprungliga, laddade SSAS-modellen. Källfiler och databaser ingår inte. Arkiverad kod har granskats statiskt, men inte körts om.

### Översikt

Jag byggde ett datalager för analys av flygförseningar under 2015. Tre CSV-filer bearbetas i SQL Server genom inläsning, staging och dimensionell modellering. SSAS Tabular används för analys med DAX-mått och hierarkier.

| Nyckeltal | Ursprunglig implementation |
| --- | ---: |
| Flygposter i SSAS-modellen | **5 819 079** |
| Databaslager | 3 |
| SSIS-paket | 4 |
| Data Flow Tasks / Execute SQL Tasks | 11 / 33 |
| Faktatabeller / dimensioner | 1 / 4 |
| DAX-mått / hierarkier | 5 / 2 |

### Funktioner

- Orkestrerad ETL med separata paket för rådata, staging och datalager.
- Databearbetning, validering av flygplatskoder, datumhantering och generering av rutter.
- Dimensionell modell för datum, flygbolag, flygplatser och rutter.
- Uppslagning av dimensionsnycklar med ett okänt värde som reserv vid utebliven matchning.
- SSAS Tabular med fem DAX-mått samt datum- och flygplatshierarkier.

### SSIS-implementation

Skärmbilderna visar paketdesignern i exekveringsordning: orkestrering, råinläsning, transformering och staging samt laddning till datalagret. Dataflödet för att fylla flygdata visas i sin helhet; övriga skärmbilder ligger i fällbara avsnitt. Se [SSIS-implementation](#ssis-implementation).

Skärmbilderna från designern visar den arkiverade utformningen och dokumenterar ingen ny körning. Den historiska körningen från 2025, med över 5,8 miljoner behandlade flygposter, visas separat under [Historical execution evidence](#03--data-warehouse-loading).

### Arkitektur och resultat

Se [arkitektur och ETL-paket](#architecture), [SSAS-modellen](#ssas-tabular-semantic-model) och [ursprungligt modellresultat](#model-output-and-engineering-decisions). [SQL-koden](sql/), [Power Query M-koden](power-query/) och [DAX-måtten](docs/measures.dax) går att läsa direkt på GitHub. Filerna är utdrag för enklare granskning; SSIS-paketen och `Model.bim` är originalkällan.

En viktig lärdom gäller punktlighet: det ursprungliga måttet räknar bara flyg med exakt noll minuters registrerad försening, samtidigt som vissa saknade värden ersätts med noll. Det påverkar tolkningen av måttet. Se [kända avgränsningar och åtgärder före ny installation](#reproducing-the-project).

**Patrick Kepczynski** | Utbildningsprojekt, 2025.
