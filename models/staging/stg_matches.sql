with source as (
    select * from {{ source('raw', 'matches') }}
),

renamed as (
    select
        ID              as match_id,
        SEASON          as season,
        CITY            as city,
        DATE            as match_date,
        MATCH_TYPE      as match_type,
        PLAYER_OF_MATCH as player_of_match,
        VENUE           as venue,
        TEAM1           as team1,
        TEAM2           as team2,
        TOSS_WINNER     as toss_winner,
        TOSS_DECISION   as toss_decision,
        WINNER          as winner,
        RESULT          as result,
        RESULT_MARGIN   as result_margin,
        TARGET_RUNS     as target_runs,
        TARGET_OVERS    as target_overs,
        SUPER_OVER      as super_over,
        METHOD          as method,
        UMPIRE1         as umpire1,
        UMPIRE2         as umpire2
    from source
)

select * from renamed
-- ci test
