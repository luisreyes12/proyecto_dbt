-- Alinea por posición los arrays de precio, capitalización y volumen.
-- Grano: una criptomoneda por momento (horario; el último punto es el precio actual).

with market_chart as (
    select * from {{ ref('stg_coingecko__market_chart') }}
),

explotado as (
    select
        cripto_id,
        precios,
        market_caps,
        volumenes,
        extraido_at,
        unnest(generate_series(1, len(precios))) as i
    from market_chart
),

puntos as (
    select
        cripto_id,
        epoch_ms(cast(precios[i][1] as bigint))     as momento,
        precios[i][2]                               as precio_usd,
        market_caps[i][2]                           as market_cap_usd,
        volumenes[i][2]                             as volumen_usd,
        extraido_at
    from explotado
)

-- Si hay varias cargas que cubren el mismo momento, se conserva la más reciente.
select *
from puntos
qualify row_number() over (
    partition by cripto_id, momento
    order by extraido_at desc
) = 1
