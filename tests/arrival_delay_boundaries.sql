with scenarios(scheduled, actual, expected_minutes) as (
    values (time '10:00', time '09:59', 0),
           (time '23:55', time '00:05', 10),
           (time '10:00', time '10:15', 15)
)
select *
from scenarios
where {{ arrival_delay_minutes('scheduled', 'actual') }} <> expected_minutes
