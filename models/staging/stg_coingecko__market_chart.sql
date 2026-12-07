-- Serie de mercado de CoinGecko. Cada array trae pares [timestamp_ms, valor].
-- Grano: una carga de Airbyte (los arrays se desanidan en intermediate).

with source as (
    select * from {{ source('coingecko', 'coingecko_market_chart') }}
)

select
    '{{ var("coingecko_coin_id") }}'                as cripto_id,
    from_json(prices, '[["double"]]')               as precios,
    from_json(market_caps, '[["double"]]')          as market_caps,
    from_json(total_volumes, '[["double"]]')        as volumenes,
    _airbyte_raw_id                                 as registro_id,
    _airbyte_extracted_at                           as extraido_at
from source
