select
    coalesce(delay_reason, 'Not given') as delay_reason,
    journey_status,
    count(*) as journeys,
    round(avg(delay_minutes), 1) as avg_delay_min,
    round(avg(case when refund_requested then 1 else 0 end), 4) as refund_rate
from {{ ref('fct_journeys') }}
where journey_status <> 'On Time'
group by 1, 2
