-- Staging: typed, lightly cleaned merchants.
-- DQ decisions:
--   * Duplicate merchant_ids → keep latest onboarded_at.
--   * Segment / name mismatches exist in raw (e.g. gift-like names outside
--     giftcard segment) — flagged in analysis, not rewritten here.

with source as (

    select * from {{ source('raw', 'raw_merchants') }}

),

renamed as (

    select
        merchant_id,
        trim(merchant_name) as merchant_name,
        mcc,
        lower(trim(segment)) as segment,
        upper(trim(country)) as country,
        cast(onboarded_at as timestamp) as onboarded_at
    from source

),

deduped as (

    select
        merchant_id,
        merchant_name,
        mcc,
        segment,
        country,
        onboarded_at,
        row_number() over (partition by merchant_id order by onboarded_at desc) as rn
    from renamed

)

select
    merchant_id,
    merchant_name,
    mcc,
    segment,
    country,
    onboarded_at
from deduped
where rn = 1
