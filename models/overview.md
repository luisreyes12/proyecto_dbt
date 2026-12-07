{% docs __overview__ %}

# Proyecto dbt — Películas (TMDb) y criptomonedas (CoinGecko)

Transforma los datos que **Airbyte** carga en **MotherDuck** (`airbyte_curso.main`) en dos tablas
listas para **Metabase**.

| Capa | Schema | Modelos |
| --- | --- | --- |
| Staging | `main_staging` | `stg_tmdb__listas`, `stg_tmdb__pelicula_detalle`, `stg_coingecko__market_chart`, `stg_coingecko__history` |
| Intermediate | `main_intermediate` | `int_tmdb__ranking_peliculas`, `int_tmdb__peliculas_generos`, `int_coingecko__precios_horarios` |
| Marts | `main_marts` | `obt_peliculas_ranking`, `obt_precio_cripto_horario` |

**Calidad de datos:** tests nativos de dbt (unique, not_null, accepted_values, relationships),
tests de `dbt_expectations` (rangos, regex, unicidad compuesta, volumen) y dos singular tests de negocio
en `tests/`.

Curso: Introducción a la Ingeniería de Datos — Maestría en IA, FP-UNA.

{% enddocs %}
