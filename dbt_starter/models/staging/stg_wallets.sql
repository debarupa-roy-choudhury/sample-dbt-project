-- Staging: typed, lightly cleaned wallets.
-- DQ decisions:
--   * Duplicate wallet_ids → keep latest created_at.
--   * Empty member_id / marketing_channel → NULL (flagged, not dropped).
--   * ~466 wallets have no member_id in the extract — retained for analysis.

with source as (

    select * from {{ source('raw', 'raw_wallets') }}

),

renamed as (

    select
        wallet_id,
        nullif(trim(member_id), '') as member_id,
        upper(trim(country)) as country,
        lower(trim(onboarding_method)) as onboarding_method,
        nullif(lower(trim(marketing_channel)), '') as marketing_channel,
        lower(trim(status)) as status,
        cast(created_at as timestamp) as created_at
    from source

),

deduped as (

    select
        wallet_id,
        member_id,
        country,
        onboarding_method,
        marketing_channel,
        status,
        created_at,
        row_number() over (partition by wallet_id order by created_at desc) as rn
    from renamed

)

select
    wallet_id,
    member_id,
    country,
    onboarding_method,
    marketing_channel,
    status,
    created_at,
    member_id is not null as has_member_id
from deduped
where rn = 1
