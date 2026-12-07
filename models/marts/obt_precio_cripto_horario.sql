-- One Big Table de precios horarios de criptomonedas, lista para Metabase.
-- Grano: una criptomoneda por momento (UTC).

with precios as (
    select * from {{ ref('int_coingecko__precios_horarios') }}
),

monedas as (
    select
        cripto_id,
        any_value(simbolo) as simbolo,
        any_value(nombre)  as nombre
    from {{ ref('stg_coingecko__history') }}
    group by cripto_id
)

select
    p.momento,
    cast(p.momento as date)                                             as fecha,
    hour(p.momento)                                                     as hora,
    ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'][isodow(p.momento)]
                                                                        as dia_semana,
    p.cripto_id,
    coalesce(m.simbolo, '{{ var("coingecko_coin_symbol") }}')           as simbolo,
    coalesce(m.nombre, '{{ var("coingecko_coin_name") }}')              as nombre,
    p.precio_usd,
    p.market_cap_usd,
    p.volumen_usd,
    round(
        100 * (p.precio_usd / lag(p.precio_usd) over (partition by p.cripto_id order by p.momento) - 1),
        4
    )                                                                   as variacion_hora_pct,
    p.extraido_at
from precios p
left join monedas m
    on m.cripto_id = p.cripto_id
