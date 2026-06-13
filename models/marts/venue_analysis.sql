with deliveries as (
    select * from {{ ref('stg_deliveries') }}
),

matches as (
    select match_id, venue, city from {{ ref('stg_matches') }}
),

innings_at_venue as (
    select
        m.venue,
        m.city,
        d.match_id,
        d.inning,
        sum(d.total_runs)                          as runs,
        count(*)                                   as balls,
        sum(case when d.is_wicket then 1 else 0 end) as wickets
    from deliveries d
    join matches m on d.match_id = m.match_id
    group by 1, 2, 3, 4
)

select
    venue,
    city,
    count(distinct match_id)        as matches_hosted,
    round(avg(runs), 1)             as avg_innings_score,
    max(runs)                       as highest_innings_score,
    min(runs)                       as lowest_innings_score,
    round(avg(wickets), 1)          as avg_wickets_per_innings
from innings_at_venue
group by 1, 2
order by matches_hosted desc
