-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Create DimAirlines table
IF OBJECT_ID('DW.dbo.DimAirlines') IS NULL

CREATE TABLE DW.dbo.DimAirlines (
    AirlineID   INT IDENTITY(1,1) PRIMARY KEY,
    IATACode    VARCHAR(2),
    Airline     VARCHAR(45)
);
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Create DimAirports table
IF OBJECT_ID('DW.dbo.DimAirports') IS NULL

CREATE TABLE DW.dbo.DimAirports (
    AirportID    INT IDENTITY(1,1) PRIMARY KEY,
    IATACode     VARCHAR(3),            
    Airport      VARCHAR(100),           
    City         VARCHAR(45),           
    State        VARCHAR(2),         
    Country      VARCHAR(3),          
    Latitude     DECIMAL(10,7),           
    Longitude    DECIMAL(11,7)           
);
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Create DimDate table
IF OBJECT_ID('DW.dbo.DimDate') IS NULL

CREATE TABLE DW.dbo.DimDate (
    DateKey               INT PRIMARY KEY,          -- YYYYMMDD-format
    [Date]                DATE,

    -- Svenska namn
    FullDate_SWE          VARCHAR(25),              -- "tisdag 6 januari 2015"
    DayOfWeekName_SWE     VARCHAR(10),              -- "tisdag"
    DayOfWeekShort_SWE    CHAR(3),                  -- "tis"
    MonthName_SWE         VARCHAR(10),              -- "januari"
    MonthNameShort_SWE    CHAR(3),                  -- "jan"

    -- Engelska namn
    FullDate_EN           VARCHAR(25),              -- "Tuesday, January 6, 2015"
    DayOfWeekName_EN      VARCHAR(10),              -- "Tuesday"
    MonthName_EN          VARCHAR(10),              -- "January"

    DayOfWeekNumber       TINYINT,                  -- 1-7
    DayNumberInMonth      TINYINT,                  -- 1-31
    DayNumberInYear       SMALLINT,                 -- 1-366
    [Week]                TINYINT,                  -- 1-53
    MonthNumber           TINYINT,                  -- 1-12
    [Year-Month]          CHAR(7),                  -- "2015-01"
    QuarterName           CHAR(2),                  -- "Q1"
    QuarterNumber         TINYINT,                  -- 1-4
    [Year-QuarterName]    CHAR(7),                  -- "2015-Q1"
    [Year-QuarterNumber]  CHAR(6),                  -- "2015-1"
    [Year]                SMALLINT,                 -- 2015
    WeekDay               BIT                       -- 1 = vardag, 0 = helg
)
GO

-- Execute SQL Task: Package\Create and fill dimensions in DW\Create DimRoutes table
IF OBJECT_ID('DW.dbo.DimRoutes') IS NULL

CREATE TABLE DW.dbo.DimRoutes (
    RouteID          INT IDENTITY(1,1) PRIMARY KEY,
    OriginAirport    VARCHAR(3),
    DestinationAirport VARCHAR(3)
);
GO

-- Execute SQL Task: Package\Create FactFlights

IF OBJECT_ID('DW.dbo.FactFlights') IS NULL

CREATE TABLE DW.dbo.FactFlights (
        FactFlightID             INT IDENTITY(1,1) PRIMARY KEY,

        FlightDate               INT,           -- Format: YYYYMMDD (exempel: 20150112), Maxlängd: 8, Maxvärde: 99991231
--Tar endast med FlightDate som FK till DimDate. År, månad och veckodag hämtas från dimensionstabellen vid analys.

        AirlineID                TINYINT,       -- FK till DimAirlines
        OriginAirportID          SMALLINT,      -- FK till DimAirports
        DestinationAirportID     SMALLINT,      -- FK till DimAirports
        RouteID                  INT,           -- FK till DimRoutes

        AirlineCode              VARCHAR(2),    -- Maxlängd: 2, Exempel: VX
        FlightNumber             SMALLINT,      -- Maxlängd: 4, Maxvärde: 999
        FlightIdentifier	       VARCHAR(6),	-- Enligt IATA-standard ( AirlineCode+FlightNumber)
        OriginAirport            VARCHAR(5),    -- Maxlängd: 5, Exempel: YUM eller numeriskt 18564
        DestinationAirport       VARCHAR(5),    -- Maxlängd: 5, Exempel: YUM eller numeriskt 18564
        ScheduledDeparture       CHAR(5),       -- Format: HH:MM
        DepartureTime            CHAR(5),
        ScheduledArrival         CHAR(5),
        ArrivalTime              CHAR(5),

        DepartureDelay           SMALLINT,      -- Maxlängd: 4, Maxvärde: 999
        ArrivalDelay             SMALLINT,      -- Maxlängd: 4, Maxvärde: 998
        Distance                 SMALLINT,      -- Maxlängd: 4, Maxvärde: 999

        Cancelled                BIT,           -- 0 = Ej inställd, 1 = Inställd

        CancellationReason       VARCHAR(1),    -- Maxlängd: 1, Exempel: D

        AirSystemDelay           SMALLINT,      -- Maxlängd: 4, Maxvärde: 991
        SecurityDelay            SMALLINT,      -- Maxlängd: 3, Maxvärde: 99
        AirlineDelay             SMALLINT,      -- Maxlängd: 4, Maxvärde: 998
        LateAircraftDelay        SMALLINT,      -- Maxlängd: 4, Maxvärde: 990
        WeatherDelay             SMALLINT       -- Maxlängd: 4, Maxvärde: 995
    )

-- Maxvärden enligt kontroll mot SourceSystems.dbo.Flights den 2025-05-21
GO
