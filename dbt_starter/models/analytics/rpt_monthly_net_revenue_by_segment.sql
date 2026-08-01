-- Part 2 Q1: monthly net revenue by merchant segment.
-- Grain: one row per (activity_month, merchant_segment).

select
    activity_month,
    coalesce(merchant_segment, 'unknown') as merchant_segment,
    count(*) as transaction_count,
    sum(case when status = 'authorized' then 1 else 0 end) as authorized_count,
    sum(case when status = 'refunded' then 1 else 0 end) as refunded_count,
    sum(case when status = 'reversed' then 1 else 0 end) as reversed_count,
    sum(case when status = 'declined' then 1 else 0 end) as declined_count,
    round(sum(net_revenue_eur), 2) as net_revenue_eur,
    round(sum(case when status = 'authorized' then amount_eur else 0 end), 2) as authorized_eur,
    round(sum(case when status = 'refunded' then amount_eur else 0 end), 2) as refunded_eur,
    round(sum(case when status = 'reversed' then amount_eur else 0 end), 2) as reversed_eur
from {{ ref('fct_transactions') }}
group by
    activity_month,
    coalesce(merchant_segment, 'unknown')
order by
    activity_month,
    merchant_segment
