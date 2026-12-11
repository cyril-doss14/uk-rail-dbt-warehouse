-- One row per ticket, cleaned and typed.
with raw as (
    select * from read_csv_auto('{{ var("raw_path") }}', header = true)
)
select
    "Transaction ID"                         as transaction_id,
    cast("Date of Purchase" as date)         as purchase_date,
    "Purchase Type"                          as purchase_type,
    "Payment Method"                         as payment_method,
    coalesce(nullif("Railcard", 'None'), 'No railcard') as railcard,
    "Ticket Class"                           as ticket_class,
    "Ticket Type"                            as ticket_type,
    cast("Price" as double)                  as price_gbp,
    trim("Departure Station")                as departure_station,
    trim("Arrival Destination")              as arrival_station,
    cast("Date of Journey" as date)          as journey_date,
    cast("Departure Time" as time)           as departure_time,
    cast("Arrival Time" as time)             as scheduled_arrival_time,
    cast("Actual Arrival Time" as time)      as actual_arrival_time,
    "Journey Status"                         as journey_status,
    nullif("Reason for Delay", '')           as delay_reason,
    "Refund Request" = 'Yes'                 as refund_requested
from raw
