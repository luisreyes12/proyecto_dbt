-- Regla de negocio: el precio no debería variar más de 20 % entre un dato y el siguiente.
-- Un salto así suele ser un error de carga (arrays desalineados, unidades mezcladas)
-- y no un movimiento real de mercado. Cada fila devuelta es un salto a investigar.

select
    cripto_id,
    momento,
    precio_usd,
    variacion_hora_pct
from {{ ref('obt_precio_cripto_horario') }}
where abs(variacion_hora_pct) > 20
