// Extracted from TabularProjectFlightData/TabularProjectFlightData/Model.bim
// Table: DimDate, partition: Partition

let
    Source = #"SQL/ ;DW",
    dbo_DimDate = Source{[Schema="dbo",Item="DimDate"]}[Data]
in
    dbo_DimDate
