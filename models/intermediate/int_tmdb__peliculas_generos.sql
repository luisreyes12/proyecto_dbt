-- Relación película ↔ género (equivalente a la tabla puente del modelo estrella).
-- Grano: un género de una película, con su orden en `genre_ids`.

with peliculas as (
    select
        pelicula_id,
        any_value(genero_ids) as genero_ids
    from {{ ref('int_tmdb__ranking_peliculas') }}
    group by pelicula_id
),

explotado as (
    select
        pelicula_id,
        genero_ids,
        unnest(generate_series(1, len(genero_ids))) as orden
    from peliculas
),

generos as (
    select * from {{ ref('tmdb_generos') }}
)

select
    e.pelicula_id,
    e.orden,
    e.genero_ids[e.orden]   as genero_id,
    g.nombre_genero
from explotado e
left join generos g
    on g.genero_id = e.genero_ids[e.orden]
