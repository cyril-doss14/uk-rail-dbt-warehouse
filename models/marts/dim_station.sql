-- Every station that appears as a departure or arrival.
select row_number() over (order by station) as station_id, station
from (
    select departure_station as station from {{ ref('stg_journeys') }}
    union
    select arrival_station from {{ ref('stg_journeys') }}
)
