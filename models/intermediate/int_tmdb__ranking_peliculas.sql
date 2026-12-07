-- Desanida el array `results` de las listas de TMDb.
-- Grano: una película en una lista por día (fecha_snapshot).

with listas as (
    select * from {{ ref('stg_tmdb__listas') }}
),

-- Si hubo más de un sync el mismo día, se conserva la última carga de cada página.
ultima_carga as (
    select *
    from listas
    qualify row_number() over (
        partition by lista, fecha_snapshot, pagina
        order by extraido_at desc
    ) = 1
),

explotadas as (
    select
        lista,
        fecha_snapshot,
        pagina,
        extraido_at,
        resultados,
        unnest(generate_series(1, len(resultados))) as idx
    from ultima_carga
),

peliculas as (
    select
        lista,
        fecha_snapshot,
        pagina,
        idx,
        extraido_at,
        resultados[idx] as r
    from explotadas
)

select
    fecha_snapshot,
    lista,
    row_number() over (
        partition by lista, fecha_snapshot
        order by pagina, idx
    )                                                                       as posicion,
    cast(r ->> 'id' as bigint)                                              as pelicula_id,
    r ->> 'title'                                                           as titulo,
    r ->> 'original_title'                                                  as titulo_original,
    r ->> 'original_language'                                               as idioma_original,
    try_cast(nullif(r ->> 'release_date', '') as date)                      as fecha_estreno,
    cast(r ->> 'popularity' as double)                                      as popularidad,
    cast(r ->> 'vote_average' as double)                                    as puntaje_promedio,
    cast(r ->> 'vote_count' as bigint)                                      as cantidad_votos,
    cast(r ->> 'adult' as boolean)                                          as es_adulto,
    from_json(r -> 'genre_ids', '["bigint"]')                               as genero_ids,
    extraido_at
from peliculas
-- /trending/all/day también trae series y personas: solo se conservan películas.
where coalesce(r ->> 'media_type', 'movie') = 'movie'
