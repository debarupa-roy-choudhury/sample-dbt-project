-- Grain: one row per wallet_id.
-- is_activated: >=1 authorized txn within 30 days of created_at.
-- has_full_activation_window: day-30 is on/before last txn timestamp in extract.

with wallets as (

    select
        wallet_id,
        country,
        onboarding_method,
        marketing_channel,
        status,
        created_at
    from {{ ref('stg_wallets') }}

),

activated as (

    select distinct
        w.wallet_id
    from wallets w
    inner join {{ ref('stg_transactions') }} t
        on w.wallet_id = t.wallet_id
       and t.status = 'authorized'
       and t.created_at >= w.created_at
       and t.created_at <= w.created_at + interval '30' day

),

data_as_of as (

    select max(created_at) as max_created_at
    from {{ ref('stg_transactions') }}

)

select
    w.wallet_id,
    w.country,
    w.onboarding_method,
    w.marketing_channel,
    w.status as wallet_status,
    w.created_at,
    {{ year_month_start('w.created_at') }} as signup_year_month,
    case when a.wallet_id is not null then true else false end as is_activated,
    case
        when w.created_at + interval '30' day <= d.max_created_at then true
        else false
    end as has_full_activation_window
from wallets w
left join activated a
    on w.wallet_id = a.wallet_id
cross join data_as_of d
