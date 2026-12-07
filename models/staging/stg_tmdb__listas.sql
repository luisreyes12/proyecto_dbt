-- Une las cuatro listas de TMDb en una sola tabla.
-- Grano: una página de una lista por carga de Airbyte.
-- El array `results` se mantiene como lista JSON; se desanida en intermediate.

with popular as (
    select 'popular' as lista, page, results, _airbyte_raw_id, _airbyte_extracted_at
    from {{ source('tmdb', 'tmdb_movies_popular') }}
),

now_playing as (
    select 'now_playing' as lista, page, results, _airbyte_raw_id, _airbyte_extracted_at
    from {{ source('tmdb', 'tmdb_movies_now_playing') }}
),

trending as (
    select 'trending' as lista, page, results, _airbyte_raw_id, _airbyte_extracted_at
    from {{ source('tmdb', 'tmdb_trending') }}
),

busqueda as (
    select 'search' as lista, page, results, _airbyte_raw_id, _airbyte_extracted_at
    from {{ source('tmdb', 'tmdb_search_movies') }}
),

unidas as (
    select * from popular
    union all
    select * from now_playing
    union all
    select * from trending
    union all
    select * from busqueda
)

select
    _airbyte_raw_id                          as registro_id,
    lista,
    coalesce(page, 1)                        as pagina,
    from_json(results, '["json"]')           as resultados,
    _airbyte_extracted_at                    as extraido_at,
    cast(_airbyte_extracted_at as date)      as fecha_snapshot
from unidas
