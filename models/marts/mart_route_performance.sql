-- Reliability and revenue by route: the table behind the dashboard's main page.
select
    route,
    count(*)                                                        as journeys,
    round(avg(case when journey_status = 'On Time' then 1 else 0 end), 4) as on_time_rate,
    round(avg(case when journey_status = 'Cancelled' then 1 else 0 end), 4) as cancel_rate,
    round(avg(case when journey_status = 'Delayed' then delay_minutes end), 1) as avg_delay_when_late_min,
    round(sum(price_gbp), 2)                                        as revenue_gbp,
    round(sum(case when refund_requested then price_gbp else 0 end), 2) as refund_exposure_gbp
from {{ ref('fct_journeys') }}
group by route
