// Extracted from TabularProjectFlightData/TabularProjectFlightData/Model.bim
// Table: DimAirports, partition: Partition

let
    Source = #"SQL/ ;DW",
    dbo_DimAirports = Source{[Schema="dbo",Item="DimAirports"]}[Data]
in
    dbo_DimAirports
