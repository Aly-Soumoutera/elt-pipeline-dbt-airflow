-- Test métier : aucun CA journalier ne doit être négatif
select *
from {{ ref('fct_daily_revenue') }}
where revenue < 0
