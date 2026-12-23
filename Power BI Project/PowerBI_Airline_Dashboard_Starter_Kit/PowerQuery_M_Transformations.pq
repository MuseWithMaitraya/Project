let
    // Replace the file path below with the local path to your flights.csv
    Source = Csv.Document(File.Contents("C:\Path\To\flights.csv"),[Delimiter=",", Columns=21, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    ChangedTypes = Table.TransformColumnTypes(PromotedHeaders,{
        {"id", Int64.Type}, {"year", Int64.Type}, {"month", Int64.Type}, {"day", Int64.Type},
        {"dep_time", Int64.Type}, {"sched_dep_time", Int64.Type}, {"dep_delay", Int64.Type},
        {"arr_time", Int64.Type}, {"sched_arr_time", Int64.Type}, {"arr_delay", Int64.Type},
        {"carrier", type text}, {"flight", Int64.Type}, {"tailnum", type text},
        {"origin", type text}, {"dest", type text}, {"air_time", Int64.Type},
        {"distance", Int64.Type}, {"hour", Int64.Type}, {"minute", Int64.Type},
        {"time_hour", type datetime}, {"name", type text}
    }),
    AddFlightDate = Table.AddColumn(ChangedTypes, "Flight_Date", each #date([year], [month], [day]), type date),
    AddFlightStatus = Table.AddColumn(AddFlightDate, "Flight_Status", each
        if [dep_time] = null then "Cancelled"
        else if [arr_delay] = null then "Diverted / Incomplete"
        else if [arr_delay] <= 15 then "On-Time (<=15m)"
        else if [arr_delay] <= 60 then "Delayed (16-60m)"
        else "Severe Delay (>60m)", type text),
    AddTimeOfDay = Table.AddColumn(AddFlightStatus, "Time_of_Day", each
        if [hour] < 9 then "Early Morning (05-08)"
        else if [hour] < 12 then "Late Morning (09-11)"
        else if [hour] < 17 then "Afternoon (12-16)"
        else if [hour] < 21 then "Evening Peak (17-20)"
        else "Late Night (21-23)", type text),
    AddRoute = Table.AddColumn(AddTimeOfDay, "Route", each [origin] & " - " & [dest], type text),
    AddTimeRecovered = Table.AddColumn(AddRoute, "Time_Recovered_Min", each
        if [dep_delay] <> null and [arr_delay] <> null then [dep_delay] - [arr_delay] else null, Int64.Type)
in
    AddTimeRecovered
