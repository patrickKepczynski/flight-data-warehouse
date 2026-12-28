// Extracted from TabularProjectFlightData/TabularProjectFlightData/Model.bim
// Table: FactFlights, partition: Partition

let
    Source = #"SQL/ ;DW",
    dbo_FactFlights = Source{[Schema="dbo",Item="FactFlights"]}[Data]
in
    dbo_FactFlights
