# SQL inside the SSIS packages

These are the original 33 Execute SQL task statements, grouped by package and listed in XML order. The SSIS precedence constraints determine execution order. This reference includes destructive truncations and known schema conflicts.

## 01_ImportRawDataToSourceSystems

### Create db SourceSystems

```sql
IF NOT EXISTS (
    SELECT name 
    FROM sys.databases 
    WHERE name = 'SourceSystems'
)
    CREATE DATABASE SourceSystems
```

### Create Airlines table in SourceSystems

```sql
IF OBJECT_ID('SourceSystems.dbo.Airlines') IS NULL

    CREATE TABLE SourceSystems.dbo.Airlines 
(
        Dummy int
    )
```

### Create Airports table in SourceSystems

```sql
IF OBJECT_ID('SourceSystems.dbo.Airports') IS NULL

    CREATE TABLE SourceSystems.dbo.Airports
 (
        Dummy int
    )
```

### Create Flights table in SourceSystems

```sql
IF OBJECT_ID('SourceSystems.dbo.Flights') IS NULL

    CREATE TABLE SourceSystems.dbo.Flights 
(
        Dummy int
    )
```

### Truncate Airlines

```sql
TRUNCATE TABLE SourceSystems.dbo.Airlines
```

### Truncate Airports

```sql
TRUNCATE TABLE SourceSystems.dbo.Airports
```

### Truncate Flights

```sql
TRUNCATE TABLE SourceSystems.dbo.Flights
```

## 02_CleanToStagingArea

### Create Airlines table in StagingArea

```sql
IF OBJECT_ID('StagingArea.dbo.Airlines') IS NULL


	CREATE TABLE StagingArea.dbo.Airlines (
   	 AirlineID  		   INT IDENTITY(1,1) PRIMARY KEY,
   	 IATA_CODE  	   VARCHAR(2),       			 -- IATA-kod, fast längd
    	AIRLINE       	   VARCHAR(45)         			 -- Max 28  +50 % = 42 ( avrundat till 45)
	)

-- Maxvärden enligt kontroll mot SourceSystems.dbo.Airlines den 2025-05-21
```

### Create Airports table in StagingArea

```sql
IF OBJECT_ID('StagingArea.dbo.Airports') IS NULL

	CREATE TABLE StagingArea.dbo.Airports (
	   AirportID	    INT IDENTITY(1,1) PRIMARY KEY,
 	   IATA_CODE 	    VARCHAR(3),       			   -- IATA-kod, fast längd
    	   AIRPORT     	    VARCHAR(100),     			   -- Var 100 i källan, behålls då max var 78
  	   CITY          	    VARCHAR(45),      			   -- Max 30  +50 % = 45
   	   STATE      	    VARCHAR(2),   			   -- US State-kod, fast längd
    	   COUNTRY   	    VARCHAR(3),     			   -- Ex. USA, CAN – fast längd
   	   LATITUDE  	    DECIMAL(10,7),        		   -- Max: 7 i datat.  Detta är anpassat för globala koordinater (-90 till +90) med 5 decimaler. 
   	   LONGITUDE	    DECIMAL(11,7),     			   -- Max: 8 i datat.  Detta är anpassat för globala koordinater (-180 till +180) med 5 decimaler. 
	)

-- Maxvärden enligt kontroll mot SourceSystems.dbo.Airports den 2025-05-21
```

### Create Flights table in StagingArea

```sql
IF OBJECT_ID('StagingArea.dbo.Flights') IS NULL

CREATE TABLE StagingArea.dbo.Flights (
        FlightStagingID             INT IDENTITY(1,1) PRIMARY KEY,

        FLIGHTDATE                  INT,           -- "Format: YYYYMMDD (exempel: 20150112), Maxlängd: 8, Maxvärde: 99991231"
        YEAR                        SMALLINT,      -- "Maxlängd: 4, Maxvärde: 2015"
        MONTH                       TINYINT,       -- "Maxlängd: 2, Maxvärde: 9"
        DAY                         TINYINT,       -- "Maxlängd: 2, Maxvärde: 9"
        DAY_OF_WEEK                 TINYINT,       -- "Maxlängd: 1, Maxvärde: 7"
        AIRLINE_CODE                VARCHAR(2),       -- "Maxlängd: 2, Exempel: VX"
        FLIGHT_NUMBER               SMALLINT,      -- "Maxlängd: 4, Maxvärde: 999"
        ORIGIN_AIRPORT              VARCHAR(5),    -- "Maxlängd: 5, Exempel: YUM eller numeriskt 18564"
        DESTINATION_AIRPORT         VARCHAR(5),    -- "Maxlängd: 5, Exempel: YUM eller numeriskt 18564"

     	SCHEDULED_DEPARTURE  CHAR(5),   -- Format: HH:MM
     	DEPARTURE_TIME       CHAR(5),
     	SCHEDULED_ARRIVAL    CHAR(5),
     	ARRIVAL_TIME         CHAR(5),

        DEPARTURE_DELAY             SMALLINT,      -- "Maxlängd: 4, Maxvärde: 999"
        ARRIVAL_DELAY               SMALLINT,      -- "Maxlängd: 4, Maxvärde: 998"
        DISTANCE                    SMALLINT,      -- "Maxlängd: 4, Maxvärde: 999"

        CANCELLED                   BIT,           -- "0 = Ej inställd, 1 = Inställd"

        CANCELLATION_REASON         VARCHAR(1),       -- "Maxlängd: 1, Exempel: D"

        AIR_SYSTEM_DELAY            SMALLINT,      -- "Maxlängd: 4, Maxvärde: 991"
        SECURITY_DELAY              SMALLINT,       -- "Maxlängd: 3, Maxvärde: 99"
        AIRLINE_DELAY               SMALLINT,      -- "Maxlängd: 4, Maxvärde: 998"
        LATE_AIRCRAFT_DELAY         SMALLINT,      -- "Maxlängd: 4, Maxvärde: 990"
        WEATHER_DELAY               SMALLINT       -- "Maxlängd: 4, Maxvärde: 995"
    )

-- Maxvärden enligt kontroll mot SourceSystems.dbo.Flights den 2025-05-21
```

### Truncate Airlines

```sql
TRUNCATE TABLE StagingArea.dbo.Airlines
```

### Truncate Airports

```sql
TRUNCATE TABLE StagingArea.dbo.Airports
```

### Truncate Flights

```sql
TRUNCATE TABLE StagingArea.dbo.Flights
```

### Create db StagingArea

```sql
IF NOT EXISTS (
    SELECT name FROM sys.databases WHERE name = 'StagingArea'
)
    CREATE DATABASE StagingArea
```

### Create Routes table in StagingArea

```sql
IF OBJECT_ID('StagingArea.dbo.Routes') IS NULL

	CREATE TABLE StagingArea.dbo.Routes (
 		   RouteID           		   INT IDENTITY(1,1)  PRIMARY KEY,
  		  ORIGIN_AIRPORT      	  VARCHAR(3),
  		  DESTINATION_AIRPORT  	 VARCHAR(3)
)
```

### Truncate Routes

```sql
TRUNCATE TABLE StagingArea.dbo.Routes
```

## 03_LoadToDW

### Add John Doe Airline

```sql
SET IDENTITY_INSERT DW.dbo.DimAirlines ON;

INSERT INTO DW.dbo.DimAirlines (AirlineID, IATA_CODE, AIRLINE)
VALUES (0, '0X', 'Unknown Airline');

SET IDENTITY_INSERT DW.dbo.DimAirlines OFF;
```

### Add John Doe Airport

```sql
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
```

### Add John Doe Route

```sql
SET IDENTITY_INSERT DW.dbo.DimRoutes ON;

INSERT INTO DW.dbo.DimRoutes (RouteID, ORIGIN_AIRPORT, DESTINATION_AIRPORT)
VALUES (0, '0JD', '0JD');

SET IDENTITY_INSERT DW.dbo.DimRoutes OFF;
```

### Create DimAirlines table

```sql
IF OBJECT_ID('DW.dbo.DimAirlines') IS NULL

CREATE TABLE DW.dbo.DimAirlines (
    AirlineID   INT IDENTITY(1,1) PRIMARY KEY,
    IATACode    VARCHAR(2),
    Airline     VARCHAR(45)
);
```

### Create DimAirports table

```sql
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
```

### Create DimDate table

```sql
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
```

### Create DimRoutes table

```sql
IF OBJECT_ID('DW.dbo.DimRoutes') IS NULL

CREATE TABLE DW.dbo.DimRoutes (
    RouteID          INT IDENTITY(1,1) PRIMARY KEY,
    OriginAirport    VARCHAR(3),
    DestinationAirport VARCHAR(3)
);
```

### Create usp_FillDimDate

```sql
IF OBJECT_ID('usp_FillDimDate') IS NOT NULL
    DROP PROCEDURE usp_FillDimDate;


GO

CREATE PROCEDURE usp_FillDimDate
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    IF @StartDate < '1950-01-01'
    BEGIN
        SELECT 'Orimligt startdatum' AS FEL;
        RETURN;
    END;

    IF @EndDate > DATEADD(YEAR, 25, GETDATE())
    BEGIN
        SELECT 'Orimligt slutdatum' AS FEL;
        RETURN;
    END;

    DECLARE @CurrentDate DATE = @StartDate;
    SET NOCOUNT ON;

    WHILE @CurrentDate <= @EndDate
    BEGIN
        -- Svenska först
        SET LANGUAGE svenska;
        DECLARE @FullDate_SWE       VARCHAR(25) = FORMAT(@CurrentDate, 'D');
        DECLARE @DayName_SWE        VARCHAR(10) = DATENAME(WEEKDAY, @CurrentDate);
        DECLARE @DayShort_SWE       CHAR(3)     = LEFT(@DayName_SWE, 3);
        DECLARE @MonthName_SWE      VARCHAR(10) = DATENAME(MONTH, @CurrentDate);
        DECLARE @MonthShort_SWE     CHAR(3)     = LEFT(@MonthName_SWE, 3);

        -- Engelska
        SET LANGUAGE english;
        DECLARE @FullDate_EN        VARCHAR(25) = FORMAT(@CurrentDate, 'D');
        DECLARE @DayName_EN         VARCHAR(10) = DATENAME(WEEKDAY, @CurrentDate);
        DECLARE @MonthName_EN       VARCHAR(10) = DATENAME(MONTH, @CurrentDate);

        INSERT INTO DW.dbo.DimDate (
            DateKey, [Date], 
            FullDate_SWE, DayOfWeekName_SWE, DayOfWeekShort_SWE, MonthName_SWE, MonthNameShort_SWE,
            FullDate_EN, DayOfWeekName_EN, MonthName_EN,
            DayOfWeekNumber, DayNumberInMonth, DayNumberInYear,
            [Week], MonthNumber, [Year-Month],
            QuarterName, QuarterNumber, [Year-QuarterName], [Year-QuarterNumber], [Year],
            WeekDay
        )
        SELECT 
            CAST(FORMAT(@CurrentDate, 'yyyyMMdd') AS INT),
            @CurrentDate,
            @FullDate_SWE, @DayName_SWE, @DayShort_SWE, @MonthName_SWE, @MonthShort_SWE,
            @FullDate_EN, @DayName_EN, @MonthName_EN,
            DATEPART(WEEKDAY, @CurrentDate),
            DAY(@CurrentDate),
            DATEPART(DAYOFYEAR, @CurrentDate),
            DATEPART(ISO_WEEK, @CurrentDate),
            MONTH(@CurrentDate),
            FORMAT(@CurrentDate, 'yyyy-MM'),
            'Q' + CAST(DATEPART(QUARTER, @CurrentDate) AS CHAR(1)),
            DATEPART(QUARTER, @CurrentDate),
            CAST(YEAR(@CurrentDate) AS CHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, @CurrentDate) AS CHAR(1)),
            CAST(YEAR(@CurrentDate) AS CHAR(4)) + '-' + CAST(DATEPART(QUARTER, @CurrentDate) AS CHAR(1)),
            YEAR(@CurrentDate),
            CASE WHEN DATEPART(WEEKDAY, @CurrentDate) BETWEEN 2 AND 6 THEN 1 ELSE 0 END
        WHERE NOT EXISTS (
            SELECT 1 FROM DW.dbo.DimDate WHERE DateKey = CAST(FORMAT(@CurrentDate, 'yyyyMMdd') AS INT)
        );

        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
    END;

    SET NOCOUNT OFF;
END;
GO
```

### Fill DimDate

```sql
EXEC usp_FillDimDate '2015-01-01', '2015-12-31'
```

### Truncate DimAirlines

```sql
TRUNCATE TABLE DW.dbo.DimAirlines;
```

### Truncate DimAirports

```sql
TRUNCATE TABLE DW.dbo.DimAirports
```

### Truncate DimDate

```sql
TRUNCATE TABLE DW.dbo.DimRoutes
```

### Truncate DimRoutes

```sql
TRUNCATE TABLE DW.dbo.DimRoutes
```

### Update Coordinates

```sql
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
```

### Create db DW

```sql
IF NOT EXISTS (
    SELECT name FROM sys.databases WHERE name = 'DW'
)
    CREATE DATABASE DW
```

### Create FactFlights

```sql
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
```

### Truncate FactFlights

```sql
TRUNCATE TABLE DW.dbo.FactFlights
```

