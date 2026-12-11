-- Journey facts with delay minutes and the route key.
select
    j.transaction_id,
    j.journey_date,
    j.purchase_date,
    date_diff('day', j.purchase_date, j.journey_date)          as days_booked_ahead,
    d.station_id                                               as departure_station_id,
    a.station_id                                               as arrival_station_id,
    j.departure_station || ' → ' || j.arrival_station          as route,
    j.ticket_class, j.ticket_type, j.railcard, j.purchase_type, j.payment_method,
    j.price_gbp,
    j.journey_status,
    j.delay_reason,
    j.refund_requested,
    case
        when j.journey_status = 'Delayed' and j.actual_arrival_time is not null
        then ((date_diff('minute', j.scheduled_arrival_time, j.actual_arrival_time) + 1440) % 1440)
        else 0
    end                                                        as delay_minutes
from {{ ref('stg_journeys') }} j
join {{ ref('dim_station') }} d on d.station = j.departure_station
join {{ ref('dim_station') }} a on a.station = j.arrival_station
