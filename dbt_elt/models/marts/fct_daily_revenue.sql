-- Chiffre d'affaires quotidien (commandes finalisées uniquement)
select
    order_date,
    count(*)                    as nb_orders,
    count(distinct customer_id) as nb_customers,
    sum(amount)                 as revenue
from {{ ref('stg_orders') }}
where status = 'completed'
group by order_date
