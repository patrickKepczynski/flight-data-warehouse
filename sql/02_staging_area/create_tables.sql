-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/02_CleanToStagingArea.dtsx

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Create Airlines table in StagingArea
IF OBJECT_ID('StagingArea.dbo.Airlines') IS NULL


	CREATE TABLE StagingArea.dbo.Airlines (
   	 AirlineID  		   INT IDENTITY(1,1) PRIMARY KEY,
   	 IATA_CODE  	   VARCHAR(2),       			 -- IATA-kod, fast längd
    	AIRLINE       	   VARCHAR(45)         			 -- Max 28  +50 % = 42 ( avrundat till 45)
	)

-- Maxvärden enligt kontroll mot SourceSystems.dbo.Airlines den 2025-05-21
GO

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Create Airports table in StagingArea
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
GO

-- Execute SQL Task: Package\Create and fill intial tables in StagingArea\Create Flights table in StagingArea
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
GO

-- Execute SQL Task: Package\Create Routes table in StagingArea
IF OBJECT_ID('StagingArea.dbo.Routes') IS NULL

	CREATE TABLE StagingArea.dbo.Routes (
 		   RouteID           		   INT IDENTITY(1,1)  PRIMARY KEY,
  		  ORIGIN_AIRPORT      	  VARCHAR(3),
  		  DESTINATION_AIRPORT  	 VARCHAR(3)
)
GO
