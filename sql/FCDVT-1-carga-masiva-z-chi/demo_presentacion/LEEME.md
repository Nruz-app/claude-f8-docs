# FCDVT-1: demo para presentación — Falabella Chile (CHI), local 9001

Carga masiva de cierres **Z** de Falabella Chile pensada para **mostrar en una presentación**,
en espejo con la demo de Tottus (`../FCDVT-10-carga-masiva-yz-sfcl/demo_presentacion/`): una sola pasada (un Buscar +
un Cargar) que exhibe éxito, formas de pago mixtas y la validación en vivo, sin riesgo de ensuciar
el test.

- **Archivo:** `carga_masiva_Z_CHI_24-11-2026.csv` — local **9001**, fecha **24-11-2026**,
  3 terminales, 3 filas (una Z por terminal).
- **Formato (v2, 15-12-2026):** 93 columnas (9 de identificación + 84 conceptos del `VTA_PAINT_Z`
  CHI de producción), separador `;`, ASCII, CRLF. Mismos montos que la v1 (101 columnas, en
  `../anterior_2026-12-15/demo_presentacion/`). `carga_masiva_Z_CHI_21-11-2026.csv` (18 filas, 3 locales)
  también se pasó al formato nuevo.
  Encabezado = `PKG_F8_CARGA_MASIVA_Z.c_encabezado` (idéntico al de las demás pruebas).
- **Validación (distinta a Tottus):** la cuadratura de las 7 fórmulas de `vta_validadorzzz`
  (`diferencia = x7 − x6 − x5 − x4 − x3 − x2 − x1`). Un grupo con `diferencia ≠ 0` queda ERROR.

## Qué se ve en la demo

| Terminal | Fila Z | Buscar | Cargar |
|---|---|---|---|
| 1 | BOLETAS 600.000 = EFECTIVO 400.000 + TRANSBANK 100.000 + CHEQUE DÍA 100.000 | CARGADO — "Z cuadrada" | GRABADO — "Grabado: Z" |
| 10 | BOLETAS 200.000 = EFECTIVO 200.000 | CARGADO — "Z cuadrada" | GRABADO — "Grabado: Z" |
| 12 | BOLETAS 550.000 vs EFECTIVO 500.000 | ERROR — "Z descuadrada: diferencia -50000." | No se toca |

La fila de **ERROR no graba nada**; la demo deja solo 2 terminal-días grabados (los dos correctos)
y se puede repetir o limpiar sin problema.

### Montos (solo las columnas con valor; el resto de conceptos va en 0)

| Terminal | VTA_MONTOBOL | REC_MEFECTIVOPOS | REC_MTRANSBANK | REC_MCHKDIA | Diferencia |
|---|---|---|---|---|---|
| 1 | 600.000 | 400.000 | 100.000 | 100.000 | 0 (cuadrada) |
| 10 | 200.000 | 200.000 | — | — | 0 (cuadrada) |
| 12 | 550.000 | 500.000 | — | — | **−50.000** (descuadrada) |

## Antes de cargar

1. Confirmar en test que el **local 9001** y los **terminales 1, 10 y 12** están vigentes al
   24-11-2026 y sin `vta_termstat` en estado 1/2 de ese día (`../00_prechecks.sql` sección 9).
2. **Paso previo obligatorio en test:** `../traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql` ejecutado
   (`VTA_PAINT_Z` CHI igual a producción y packages v2).
3. `01_menu_ingreso_masivo_z.sql` ejecutado; exe con `Form174` compilado (permiso 462).

## Cómo mostrarlo

1. Botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: **2 grupos CARGADO** (T1 y T10, "Z cuadrada") y **1 grupo ERROR** (T12, "Z descuadrada:
     diferencia -50000.").
2. Clic en la fila del ERROR → `Form175` muestra el log con el motivo.
3. **Cargar** → **2 grupos GRABADO**, mensaje "Grabado: Z". El ERROR sigue ahí sin tocar la base.

## Regenerar o cambiar local / fecha / montos

`arma_demo.ps1` genera el CSV y valida 93 campos por línea y la cuadratura (grupos x1 y x7 de
producción) antes de escribirlo:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1
```

Si se cambia local/fecha, editar las variables al principio del script y confirmar que los
terminales estén vigentes. T1 y T10 cuadran (diferencia 0); T12 descuadra a propósito (−50.000).

## Limpieza

`../98_limpia_prueba.sql` con el número de carga que informó Cargar: primero `v_ejecutar = 'N'`
(solo cuenta) y después `'Y'` (borra y hace commit). Deja los dos grupos GRABADO en CARGADO.
