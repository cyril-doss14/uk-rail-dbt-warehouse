select
    journey_date,
    count(*) as journeys,
    round(sum(price_gbp), 2) as revenue_gbp,
    round(avg(case when journey_status = 'On Time' then 1 else 0 end), 4) as on_time_rate
from {{ ref('fct_journeys') }}
group by journey_date
