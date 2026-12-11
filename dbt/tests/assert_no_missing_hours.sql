with bounds as (
  select date_trunc('hour', max(created_at)) as max_h
  from {{ source('silver', 'silver_events') }}
),
expected as (
  select explode(sequence(
    max_h - interval 72 hours,
    max_h - interval 1 hour,
    interval 1 hour
  )) as h
  from bounds
),
actual as (
  select distinct date_trunc('hour', created_at) as h
  from {{ source('silver', 'silver_events') }}
  cross join bounds
  where created_at >= max_h - interval 72 hours
    and created_at <  max_h
)
select e.h
from expected e
left join actual a on e.h = a.h
where a.h is null