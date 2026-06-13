with deliveries as (
    select * from {{ ref('stg_deliveries') }}
),

matches as (
    select match_id, season from {{ ref('stg_matches') }}
),

batting as (
    select
        d.batter,
        m.season,
        count(distinct d.match_id)                                      as matches_played,
        sum(d.batsman_runs)                                             as total_runs,
        count(*)                                                        as balls_faced,
        sum(case when d.batsman_runs = 4 then 1 else 0 end)            as fours,
        sum(case when d.batsman_runs = 6 then 1 else 0 end)            as sixes,
        sum(case when d.is_wicket
                  and d.player_dismissed = d.batter then 1 else 0 end) as dismissals
    from deliveries d
    join matches m on d.match_id = m.match_id
    where d.extras_type is null
       or d.extras_type not in ('wides', 'noballs')
    group by 1, 2
)

select
    batter,
    season,
    matches_played,
    total_runs,
    balls_faced,
    fours,
    sixes,
    dismissals,
    round(total_runs / nullif(dismissals, 0), 2)          as batting_average,
    round(total_runs / nullif(balls_faced, 0) * 100, 2)   as strike_rate
from batting
order by season, total_runs desc
