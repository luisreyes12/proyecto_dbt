-- Regla de negocio: cada lista de cada día debe tener posiciones 1..N sin huecos.
-- Un hueco indica una página que falta (sync incompleto) o una deduplicación errónea.
-- El test falla si devuelve filas: cada fila es una lista/día con huecos.

select
    fecha,
    lista,
    count(*)        as peliculas,
    min(posicion)   as posicion_min,
    max(posicion)   as posicion_max
from {{ ref('obt_peliculas_ranking') }}
group by fecha, lista
having min(posicion) <> 1
    or max(posicion) <> count(*)
