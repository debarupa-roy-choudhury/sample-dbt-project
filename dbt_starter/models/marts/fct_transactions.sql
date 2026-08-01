-- Grain: one row per transaction_id (payment attempt).
-- net_revenue_eur: authorized = +amount, refunded/reversed = -amount, declined = 0.
-- Orphan wallets are kept and flagged, not dropped.

with transactions as (

    select
        transaction_id,
        wallet_id,
        merchant_id,
        amount_eur,
        status,
        decline_reason,
        payment_method,
        created_at
    from {{ ref('stg_transactions') }}

),

merchants as (

    select
        merchant_id,
        merchant_name,
        segment
    from {{ ref('stg_merchants') }}

),

wallets as (

    select wallet_id
    from {{ ref('stg_wallets') }}

)

select
    t.transaction_id,
    t.wallet_id,
    t.merchant_id,
    t.amount_eur,
    t.status,
    t.decline_reason,
    t.payment_method,
    t.created_at,
    {{ year_month_start('t.created_at') }} as activity_month,
    case
        when t.status = 'authorized' then t.amount_eur
        when t.status in ('refunded', 'reversed') then -1 * t.amount_eur
        when t.status = 'declined' then 0
        else null
    end as net_revenue_eur,
    m.merchant_name,
    m.segment as merchant_segment,
    case when w.wallet_id is null then true else false end as is_orphan_wallet
from transactions t
left join merchants m
    on t.merchant_id = m.merchant_id
left join wallets w
    on t.wallet_id = w.wallet_id
