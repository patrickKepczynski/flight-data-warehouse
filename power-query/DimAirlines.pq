// Extracted from TabularProjectFlightData/TabularProjectFlightData/Model.bim
// Table: DimAirlines, partition: Partition

let
    Source = #"SQL/ ;DW",
    dbo_DimAirlines = Source{[Schema="dbo",Item="DimAirlines"]}[Data]
in
    dbo_DimAirlines
