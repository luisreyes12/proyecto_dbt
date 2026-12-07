-- One Big Table de rankings de películas, lista para Metabase.
-- Grano: una película en una lista por día.

with ranking as (
    select * from {{ ref('int_tmdb__ranking_peliculas') }}
),

generos as (
    select
        pelicula_id,
        list(nombre_genero order by orden) filter (where nombre_genero is not null) as generos
    from {{ ref('int_tmdb__peliculas_generos') }}
    group by pelicula_id
)

select
    r.fecha_snapshot                                        as fecha,
    year(r.fecha_snapshot)                                  as anio,
    month(r.fecha_snapshot)                                 as mes,
    ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'][isodow(r.fecha_snapshot)]
                                                            as dia_semana,
    r.lista,
    r.posicion,
    r.pelicula_id,
    r.titulo,
    r.titulo_original,
    r.idioma_original,
    r.fecha_estreno,
    year(r.fecha_estreno)                                   as anio_estreno,
    r.es_adulto,
    g.generos[1]                                            as genero_1,
    g.generos[2]                                            as genero_2,
    g.generos[3]                                            as genero_3,
    coalesce(len(g.generos), 0)                             as cantidad_generos,
    r.popularidad,
    r.puntaje_promedio,
    r.cantidad_votos,
    r.extraido_at
from ranking r
left join generos g
    on g.pelicula_id = r.pelicula_id
