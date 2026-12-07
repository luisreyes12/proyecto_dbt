# Proyecto dbt — Películas (TMDb) y criptomonedas (CoinGecko)

Transformación de los datos que Airbyte carga en MotherDuck (`airbyte_curso.main`).
Curso: Introducción a la Ingeniería de Datos — Maestría en IA, FP-UNA.

## Linaje

```
Airbyte → airbyte_curso.main (raw)
  ├─ tmdb_movies_popular / now_playing / trending / search_movies
  │     → stg_tmdb__listas → int_tmdb__ranking_peliculas ─┬─→ obt_peliculas_ranking
  │                           seed tmdb_generos → int_tmdb__peliculas_generos ─┘
  ├─ tmdb_movies_details → stg_tmdb__pelicula_detalle
  ├─ coingecko_market_chart → stg_coingecko__market_chart → int_coingecko__precios_horarios ─┬─→ obt_precio_cripto_horario
  └─ coingecko_history → stg_coingecko__history ──────────────────────────────────────────────┘
```

| Capa | Schema en MotherDuck | Materialización |
| --- | --- | --- |
| staging | `main_staging` | view |
| intermediate | `main_intermediate` | view |
| marts | `main_marts` | table |
| seeds | `main_seeds` | table |

## Cómo ejecutarlo (Windows PowerShell)

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt

$env:MOTHERDUCK_TOKEN = "tu_token"   # no se guarda en el repositorio

dbt debug            # valida conexión
dbt build            # seeds + modelos
dbt docs generate
dbt docs serve       # abre el catálogo y el DAG en el navegador
```

`profiles.yml` está en la raíz del proyecto y lee el token desde la variable de entorno `MOTHERDUCK_TOKEN`.

## Calidad de datos (Tarea 6)

Paquete: `metaplane/dbt_expectations` 0.10.10 (`packages.yml`, instalar con `dbt deps`).

| Tipo | Cantidad | Ejemplos |
| --- | --- | --- |
| Generic nativos | 25 | `unique` y `not_null` en claves, `accepted_values` en `lista` y `dia_semana`, `relationships` de géneros contra el seed (severity: warn) |
| dbt_expectations | 11 | rangos (`puntaje_promedio` 0–10, `hora` 0–23, `precio_usd` > 0), regex ISO 639-1 en `idioma_original`, unicidad compuesta, volumen mínimo de filas |
| Singular de negocio | 2 | `assert_ranking_posiciones_sin_huecos`, `assert_precio_cripto_sin_saltos_extremos` |

```powershell
dbt deps
dbt build                               # modelos + tests en orden del DAG
dbt test --select test_type:singular    # solo los tests de negocio
```

## Notas de diseño

- Las listas de TMDb se cargan en Airbyte con **Full Refresh | Append**: cada día queda una foto del ranking. Si hay varios syncs en un mismo día, se usa el último.
- `/trending/all/day` incluye series y personas; solo se conservan películas.
- El conector de TMDb no trae el catálogo de géneros: se carga desde el seed `tmdb_generos`.
- `market_chart` no incluye el id de la moneda: se toma de la variable `coingecko_coin_id` en `dbt_project.yml`.
- El stream `movies_top_rated` del conector TMDb 1.1.65 tiene un esquema inválido y se excluyó en Airbyte.

## DAG

![DAG del proyecto](docs/dag.png)
