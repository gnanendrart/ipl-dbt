-- Fails if any delivery has negative batsman_runs (data quality check)
select *
from {{ ref('stg_deliveries') }}
where batsman_runs < 0
