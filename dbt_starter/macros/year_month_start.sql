{% macro year_month_start(ts_expr) -%}
cast(
    cast(cast(extract(year from {{ ts_expr }}) as integer) as varchar) || '-' ||
    case
        when cast(extract(month from {{ ts_expr }}) as integer) < 10
        then '0' || cast(cast(extract(month from {{ ts_expr }}) as integer) as varchar)
        else cast(cast(extract(month from {{ ts_expr }}) as integer) as varchar)
    end || '-01'
    as date
)
{%- endmacro %}
