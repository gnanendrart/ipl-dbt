with matches as (
    select * from {{ ref('stg_matches') }}
),

deliveries as (
    select * from {{ ref('stg_deliveries') }}
),

innings_scores as (
    select
        match_id,
        inning,
        batting_team,
        sum(total_runs)                        as runs_scored,
        sum(case when is_wicket then 1 else 0 end) as wickets_lost
    from deliveries
    group by 1, 2, 3
),

first_innings as (
    select match_id, batting_team as batting_first, runs_scored as first_innings_runs
    from innings_scores
    where inning = 1
),

second_innings as (
    select match_id, batting_team as batting_second, runs_scored as second_innings_runs
    from innings_scores
    where inning = 2
)

select
    m.match_id,
    m.season,
    m.match_date,
    m.venue,
    m.city,
    m.team1,
    m.team2,
    m.toss_winner,
    m.toss_decision,
    fi.batting_first,
    fi.first_innings_runs,
    si.batting_second,
    si.second_innings_runs,
    m.winner,
    m.result,
    m.result_margin,
    m.method,
    m.player_of_match,
    (m.toss_winner = m.winner) as toss_winner_won_match
from matches m
left join first_innings fi  on m.match_id = fi.match_id
left join second_innings si on m.match_id = si.match_id
