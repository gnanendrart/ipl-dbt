with source as (
    select * from {{ source('raw', 'deliveries') }}
),

renamed as (
    select
        MATCH_ID         as match_id,
        INNING           as inning,
        BATTING_TEAM     as batting_team,
        BOWLING_TEAM     as bowling_team,
        OVER             as over_number,
        BALL             as ball_number,
        BATTER           as batter,
        BOWLER           as bowler,
        NON_STRIKER      as non_striker,
        BATSMAN_RUNS     as batsman_runs,
        EXTRA_RUNS       as extra_runs,
        TOTAL_RUNS       as total_runs,
        EXTRAS_TYPE      as extras_type,
        IS_WICKET::boolean as is_wicket,
        PLAYER_DISMISSED as player_dismissed,
        DISMISSAL_KIND   as dismissal_kind,
        FIELDER          as fielder
    from source
)

select * from renamed
