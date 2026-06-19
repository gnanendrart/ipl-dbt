# ipl-dbt

dbt project on Snowflake transforming 16 seasons of IPL cricket data (1,095 matches, 260,920 deliveries) into analytics-ready marts.

## Stack

- **Warehouse:** Snowflake (X-SMALL, AWS us-east-1)
- **Transformation:** dbt Core 1.11 + dbt-snowflake
- **Source data:** IPL ball-by-ball dataset loaded to `IPL_DB.RAW`
- **CI:** GitHub Actions — runs `dbt test` on every pull request

## Project Structure

```
models/
├── staging/ # Views — clean, rename, cast source tables
│ ├── sources.yml
│ ├── stg_matches.sql
│ ├── stg_deliveries.sql
│ └── schema.yml
└── marts/ # Tables — analytics-ready aggregates
├── match_summary.sql
├── player_batting_stats.sql
├── team_season_performance.sql
├── venue_analysis.sql
└── schema.yml
tests/
└── assert_positive_runs.sql # Custom singular test
```

## Models

| Model | Type | Rows | Description |
|---|---|---|---|
| `stg_matches` | View | 1,095 | Cleaned match data |
| `stg_deliveries` | View | 260,920 | Cleaned ball-by-ball data |
| `match_summary` | Table | 1,095 | Match results with first/second innings scores |
| `player_batting_stats` | Table | 2,617 | Season-level batting aggregates per player |
| `team_season_performance` | Table | 146 | Win/loss record per team per season |
| `venue_analysis` | Table | 61 | Scoring environment summary per venue |

## Tests

19 tests across all models:
- `unique` and `not_null` on all primary keys
- `accepted_values` for `toss_decision` (bat/field) and `inning` (1–6, including super overs)
- `relationships` ensuring every delivery references a valid match
- Custom singular test asserting no negative `batsman_runs`

**Data quality discovery:** The dataset contains super over deliveries (innings 3–6). These are legitimate — super overs occur when a match is tied after 2 innings. Updated the inning constraint from [1,2] to [1,2,3,4,5,6] after investigating the test failure.

## Setup

### Prerequisites
- Snowflake account
- dbt Core + dbt-snowflake (`pip install dbt-core dbt-snowflake`)
- Keypair authentication configured

### profiles.yml (~/.dbt/profiles.yml)
```yaml
ipl_dbt:
target: dev
outputs:
dev:
type: snowflake
account: <your_account>
user: <your_user>
private_key_path: ~/.ssh/snowflake_key.p8
role: ACCOUNTADMIN
warehouse: DEV_WH
database: IPL_DB
schema: DBT_DEV
threads: 4
```

### Run
```bash
dbt debug # verify connection
dbt run # build all models
dbt test # run all 19 tests
```

## Documentation

dbt generates a full documentation site with an interactive lineage graph, model descriptions, column definitions, and test coverage.

```bash
dbt docs generate  # build the docs site from your project metadata
dbt docs serve     # serve at http://localhost:8080
```

Open `http://localhost:8080` in your browser. From there you can:

- **Lineage graph** — click any model to see its upstream sources and downstream dependents. Useful for understanding how `stg_deliveries` feeds into `player_batting_stats` and `match_summary`.
- **Model details** — description, compiled SQL, columns, and which tests cover each column.
- **Test coverage** — see at a glance which models have `unique`, `not_null`, `relationships`, and custom tests applied.

> Note: `dbt docs generate` must be run after `dbt run` so the manifest includes actual row counts and compiled SQL.

## CI

GitHub Actions runs `dbt compile` and `dbt test` on every pull request targeting `main`. See `.github/workflows/dbt_ci.yml`.
