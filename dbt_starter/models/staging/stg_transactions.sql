-- Staging: typed, lightly cleaned transactions.
-- DQ decisions:
--   * Duplicate transaction_ids → keep latest created_at (dedupe).
--   * Empty decline_reason → NULL.
--   * Orphan wallet_ids are NOT dropped here; flagged later in fct_transactions.

with source as (

    select * from {{ source('raw', 'raw_transactions') }}

),

renamed as (

    select
        transaction_id,
        wallet_id,
        merchant_id,
        cast(amount_cents as integer) as amount_cents,
        amount_cents / 100.0 as amount_eur,
        currency,
        lower(trim(status)) as status,
        nullif(trim(decline_reason), '') as decline_reason,
        lower(trim(payment_method)) as payment_method,
        cast(created_at as timestamp) as created_at
    from source

),

deduped as (

    select
        transaction_id,
        wallet_id,
        merchant_id,
        amount_cents,
        amount_eur,
        currency,
        status,
        decline_reason,
        payment_method,
        created_at,
        row_number() over (partition by transaction_id order by created_at desc) as rn
    from renamed

)

select
    transaction_id,
    wallet_id,
    merchant_id,
    amount_cents,
    amount_eur,
    currency,
    status,
    decline_reason,
    payment_method,
    created_at
from deduped
where rn = 1
