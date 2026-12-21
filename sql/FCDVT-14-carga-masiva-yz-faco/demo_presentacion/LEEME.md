# FCDVT-14: demo para presentación — Falabella Colombia (FACO), local 5

Carga masiva de cierres **Y/Z** de Falabella Colombia pensada para **mostrar en una presentación**,
en espejo con las demos de Tottus (`../FCDVT-10-carga-masiva-yz-sfcl/demo_presentacion/`) y Falabella Chile
(`../FCDVT-1-carga-masiva-z-chi/demo_presentacion/`): una sola pasada (un Buscar + un Cargar) que exhibe éxito,
numeración automática, formas de pago mixtas y la validación en vivo, sin riesgo de ensuciar el test.

- **Archivo:** `carga_masiva_YZ_FACO_24-11-2026.csv` — local **5**, fecha **24-11-2026**,
  3 terminales, 10 filas de datos (una Z y sus Y por terminal).
- **Formato:** 56 columnas (11 de identificación + 45 conceptos), separador `;`, ASCII, CRLF.
  Encabezado = `PKG_F8_CARGA_MASIVA_YZ.c_encabezado` (idéntico al de `carga_Y_compensa_v1.csv`).
- **Validación:** total de la Z (BOLETAS + N.CREDITO + FACTURA) = suma de los totales de las Y.
  Solo INGRESAR, 1 Z + al menos 1 Y, numeración automática de Y.

## Qué se ve en la demo

| Terminal | Contenido | Buscar | Cargar |
|---|---|---|---|
| 1 | Z + 4 Y (efectivo + tarjeta crédito + cheque día), `NRO_Y` vacío | CARGADO | GRABADO — "Grabado: Z + 4 Y (numeros 1 a 4)" |
| 2 | Z + 2 Y (solo efectivo) | CARGADO | GRABADO — "Grabado: Z + 2 Y (numeros 1 a 2)" |
| 3 | Z descuadrada (550.000 vs 500.000) | ERROR — "Total Z (550000) distinto de la suma de las Y (500000)" | No se toca |

La fila de **ERROR no graba nada**; la demo deja solo 2 terminal-días grabados y se puede repetir
o limpiar sin problema.

### Montos (solo las columnas con valor; el resto de conceptos va en 0)

**T1 — numeración automática + pagos mixtos** (`REC_MEFECTIVO`, `REC_MTARJ`, `REC_MCHKDIA`):

| Fila | TIPO | HORA | BOLETAS | EFECTIVO | TARJETA | CHEQUE DÍA |
|---|---|---|---|---|---|---|
| Z | Z | 21:00 | 600.000 | 400.000 | 100.000 | 100.000 |
| Y1 | Y | 10:15 | 120.000 | 120.000 | — | — |
| Y2 | Y | 12:30 | 180.000 | 80.000 | 100.000 | — |
| Y3 | Y | 15:45 | 95.000 | 95.000 | — | — |
| Y4 | Y | 18:20 | 205.000 | 105.000 | — | 100.000 |

**T2 — simple:**

| Fila | TIPO | HORA | BOLETAS | EFECTIVO |
|---|---|---|---|---|
| Z | Z | 21:00 | 200.000 | 200.000 |
| Y1 | Y | 11:00 | 90.000 | 90.000 |
| Y2 | Y | 16:00 | 110.000 | 110.000 |

**T3 — error deliberado:**

| Fila | TIPO | HORA | BOLETAS | EFECTIVO |
|---|---|---|---|---|
| Z | Z | 21:00 | 550.000 | 550.000 |
| Y1 | Y | 14:00 | 500.000 | 500.000 |

## Antes de cargar

1. Confirmar en test que el **local 5** y los **terminales 1, 2 y 3** están vigentes al 24-11-2026
   y sin `vta_FACOtermstat`/`vta_FACOtermstaty` en estado 1/2 de ese día (`../00_prechecks.sql`).
2. `INSTALAR.sql` y `01_menu_ingreso_masivo_y.sql` ejecutados; exe nuevo compilado (permiso 460).

## Cómo mostrarlo

1. Botón **Y** ▸ "Ingreso del YYY Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: **2 grupos CARGADO** (T1 con 4 Y, T2 con 2 Y) y **1 grupo ERROR** (T3), con el mensaje
     de la Z descuadrada.
2. Clic en la fila del ERROR → `Form175` muestra el log con el motivo.
3. **Cargar** → **2 grupos GRABADO**, mensajes "Grabado: Z + 4 Y (numeros 1 a 4)" y
   "Grabado: Z + 2 Y (numeros 1 a 2)". El ERROR sigue ahí sin tocar la base.

## Regenerar o cambiar local / fecha / montos

`arma_demo.ps1` genera el CSV y valida 56 campos por línea y la cuadratura (Z = ΣY) antes de
escribirlo:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1
```

Si se cambia local/fecha, editar las variables al principio del script y confirmar que los
terminales estén vigentes. T1 y T2 cuadran; T3 descuadra a propósito.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga que informó Cargar: primero `v_ejecutar = 'N'`
(solo cuenta) y después `'S'` (borra y hace commit). Deja los dos grupos GRABADO en CARGADO.
