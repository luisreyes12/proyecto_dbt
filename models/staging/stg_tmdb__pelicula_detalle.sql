-- Detalle de película de TMDb, renombrado y tipado.
-- Grano: una película por carga de Airbyte.

with source as (
    select * from {{ source('tmdb', 'tmdb_movies_details') }}
)

select
    id                                              as pelicula_id,
    title                                           as titulo,
    original_title                                  as titulo_original,
    original_language                               as idioma_original,
    try_cast(nullif(release_date, '') as date)      as fecha_estreno,
    runtime                                         as duracion_min,
    budget                                          as presupuesto_usd,
    revenue                                         as recaudacion_usd,
    cast(popularity as double)                      as popularidad,
    cast(vote_average as double)                    as puntaje_promedio,
    vote_count                                      as cantidad_votos,
    adult                                           as es_adulto,
    status                                          as estado,
    imdb_id,
    genres                                          as generos_json,
    _airbyte_raw_id                                 as registro_id,
    _airbyte_extracted_at                           as extraido_at
from source
