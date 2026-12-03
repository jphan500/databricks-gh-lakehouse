with hours as (
  select distinct date_trunc('hour', created_at) as h
  from {{ source('silver', 'silver_events') }}
  where created_at >= current_timestamp() - interval 3 days
    and created_at < current_timestamp() - interval 3 hours
),
expected as (
  select explode(sequence(
    date_trunc('hour', current_timestamp() - interval 3 days),
    date_trunc('hour', current_timestamp() - interval 3 hours),
    interval 1 hour)) as h
)
select e.h from expected e left join hours x on e.h = x.h where x.h is null