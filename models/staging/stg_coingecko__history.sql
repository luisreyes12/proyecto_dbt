-- Snapshot diario de CoinGecko con métricas extraídas de `market_data`.
-- Grano: un día consultado por carga. El conector no conserva la fecha del día
-- consultado, así que solo se dispone de la fecha de extracción.

with source as (
    select * from {{ source('coingecko', 'coingecko_history') }}
)

select
    id                                                        as cripto_id,
    symbol                                                    as simbolo,
    name                                                      as nombre,
    cast(market_data -> 'current_price' ->> 'usd' as double)  as precio_usd,
    cast(market_data -> 'market_cap' ->> 'usd' as double)     as market_cap_usd,
    cast(market_data -> 'total_volume' ->> 'usd' as double)   as volumen_usd,
    _airbyte_raw_id                                           as registro_id,
    _airbyte_extracted_at                                     as extraido_at
from source
