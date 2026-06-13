with matches as (
    select * from {{ ref('stg_matches') }}
),

-- Unpivot: each match contributes one row per team
team_matches as (
    select season, team1 as team, match_id, winner from matches
    union all
    select season, team2 as team, match_id, winner from matches
)

select
    team,
    season,
    count(distinct match_id)                                                 as matches_played,
    count(distinct case when winner = team then match_id end)                as wins,
    count(distinct case when winner != team
                         and winner is not null then match_id end)           as losses,
    count(distinct case when winner is null then match_id end)               as no_results,
    round(
        count(distinct case when winner = team then match_id end)
        / nullif(count(distinct match_id), 0) * 100, 1
    )                                                                        as win_pct
from team_matches
group by 1, 2
order by season, wins desc
