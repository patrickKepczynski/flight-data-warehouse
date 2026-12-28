-- Extracted from FlightData_SSIS_Project/FlightData_SSIS_Project/03_LoadToDW.dtsx

-- Execute SQL Task: Package\Create and fill dimensions in DW\Create usp_FillDimDate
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
