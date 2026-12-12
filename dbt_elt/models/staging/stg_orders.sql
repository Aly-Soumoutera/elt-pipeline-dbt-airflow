-- Nettoyage et typage des commandes brutes
select
    cast(order_id as integer)        as order_id,
    cast(order_date as date)         as order_date,
    customer_id,
    product,
    cast(amount as decimal(10, 2))   as amount,
    lower(status)                    as status
from {{ source('raw', 'orders') }}
