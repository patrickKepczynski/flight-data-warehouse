// Extracted from TabularProjectFlightData/TabularProjectFlightData/Model.bim
// Table: DimRoutes, partition: Partition

let
    Source = #"SQL/ ;DW",
    dbo_DimRoutes = Source{[Schema="dbo",Item="DimRoutes"]}[Data]
in
    dbo_DimRoutes
