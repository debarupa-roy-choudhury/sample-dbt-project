-- Part 2 Q3: September risk signal — giftcard concentration by month.
-- Grain: one row per activity_month.
-- See also rpt_september_giftcard_wallets for the Risk review queue.

with giftcard as (

    select
        activity_month,
        wallet_id,
        status,
        amount_eur,
        net_revenue_eur
    from {{ ref('fct_transactions') }}
    where merchant_segment = 'giftcard'

),

monthly as (

    select
        activity_month,
        count(*) as giftcard_tx,
        sum(case when status = 'authorized' then 1 else 0 end) as authorized_tx,
        count(distinct case when status = 'authorized' then wallet_id end) as authorizing_wallets,
        round(sum(net_revenue_eur), 2) as giftcard_net_revenue_eur
    from giftcard
    group by activity_month

),

wallet_month as (

    select
        activity_month,
        wallet_id,
        sum(case when status = 'authorized' then 1 else 0 end) as authorized_tx,
        round(
            sum(case when status = 'authorized' then amount_eur else 0 end),
            2
        ) as authorized_eur
    from giftcard
    group by
        activity_month,
        wallet_id

),

ranked_wallets as (

    select
        activity_month,
        wallet_id,
        authorized_tx,
        authorized_eur,
        row_number() over (
            partition by activity_month
            order by authorized_eur desc
        ) as wallet_rank
    from wallet_month
    where authorized_tx > 0

),

concentration as (

    select
        activity_month,
        round(
            100.0 * sum(
                case when wallet_rank <= 5 then authorized_eur else 0 end
            ) / nullif(sum(authorized_eur), 0),
            1
        ) as top5_wallets_share_of_auth_pct,
        sum(case when authorized_tx >= 10 then 1 else 0 end) as wallets_with_ge_10_auth_tx
    from ranked_wallets
    group by activity_month

),

total_net as (

    select
        activity_month,
        round(sum(net_revenue_eur), 2) as total_net_revenue_eur
    from {{ ref('fct_transactions') }}
    group by activity_month

)

select
    m.activity_month,
    m.giftcard_tx,
    m.authorized_tx,
    m.authorizing_wallets,
    m.giftcard_net_revenue_eur,
    t.total_net_revenue_eur,
    round(
        100.0 * m.giftcard_net_revenue_eur / nullif(t.total_net_revenue_eur, 0),
        1
    ) as giftcard_share_of_net_pct,
    c.top5_wallets_share_of_auth_pct,
    c.wallets_with_ge_10_auth_tx
from monthly m
left join concentration c
    on m.activity_month = c.activity_month
left join total_net t
    on m.activity_month = t.activity_month
order by m.activity_month
