# FCDVT-1: sesión de prueba 17-12-2026 — v2.1 con las columnas de producción (solo INGRESAR)

Repite la sesión de `../prueba_2026_12_16/` con fecha de datos **16-12-2026**: mismos montos, mismos
pasos y mismos esperados; solo cambia la fecha.

Sesión para confirmar en **test** que la carga masiva de cierres Z de Falabella Chile (`Form174`,
packages `PKG_F8_CARGA_MASIVA_Z` y `PKG_F8_GRABA_MASIVA_Z` **v2.1**) graba bien **cada una de las 84
columnas de producción** y que no depende de nada que solo exista en test, para pasarla a producción
sin sorpresas.

Por decisión del usuario se prueba **solo INGRESAR**. El flujo normal es borrar todo y volver a
cargar, así que se prueba también el **reemplazo** de una Z ya cargada. MODIFICAR no entra en esta
sesión.

## Qué demuestra

| Riesgo en producción | Cómo lo cubre la sesión |
|---|---|
| Que un package use una columna de `VTA_ZZZ` que producción no tiene (`ORA-00904`) | **A4**: el código instalado en test no nombra ninguna de las 9 columnas que solo existen en test. Además, todas las columnas que compara la sesión están en el `VTA_ZZZ` de producción (revisado sin conexión) |
| Que una columna se grabe en otra o no se grabe | T1 trae los **84 conceptos distintos de 0 y distintos entre sí**: la columna *n* del CSV vale `n×1000 + n`. **B3/B4** comparan columna por columna (esperado: 0 filas) |
| Totales de Form19, total de venta y recaudación | **B3/B4**: los 9 totales de `VTA_ZZZ`, `vta_totalvta` (5 conceptos) y `vta_recaudacion`/`vta_revrecauda` como Form19 |
| Montos vacíos o columnas `NOT NULL` | T10 trae solo dos montos y el resto vacío: **B6** comprueba que todo quede en 0 (no en nulo) |
| Cuadratura con los 7 grupos de producción | T12 descuadra en −7 a propósito: Buscar lo rechaza y no se graba nada (**B1/B8**) |
| Lo que hacen los triggers de `VTA_ZZZ` | **B5/B7**: `REC_MEFECTIVO`, `REC_MGIFTPERCORP`, `REC_MRETIROTRANSCMP`, `REC_MTRASPASOTDECMP`, `REC_SUMRECTERCEROLINIO`, `VTA_TARJ` (TRANSBANK y 3CSI) y `VTA_MOVDET` 'AL' (`REC_MTOTALPESO`) |
| Reemplazo (borrar y volver a cargar) | Carga 2: **C2 a C4** comprueban que queda una sola Z con los montos nuevos, sin ZZZ huérfana, y con `VTA_TARJ`, `VTA_MOVDET` 'AL' y `TERMSTAT` sin duplicar |
| Que la pantalla lea lo cargado | Revisión en **Form19**: muestra la Z con los mismos montos, sin error 13 |

Antes de armar la sesión se simularon los packages sin conexión con estos mismos montos: Buscar
(`fn_diferencia_det`) y Cargar (`pr_ins_libvta`, `pr_ins_zzz`, `fn_diferencia_z`) dan exactamente
los valores que espera `verifica_sesion.sql`.

## Datos

- **Fecha:** 16-12-2026 (tiene que ser anterior a hoy: `fn_fecha`). **Local:** 9001.
  **Terminales:** 1, 10 y 12 (vigentes en la sesión del 01-12; el bloque A lo confirma).
- **Formato:** 93 columnas (9 de identificación + 84 conceptos de producción), separador `;`, ASCII y
  CRLF. El encabezado es el de `../pruebas_cargar/encabezado.txt` (= `c_encabezado`).
- **Montos:** la columna *n* vale `n×1000 + n` en la carga 1 (`VTA_MONTOBOL`, col. 10, vale 10.010) y
  `n×1000 + 500 + n` en la carga 2. La excepción es `REC_MEFECTIVOPOS` (col. 15), que es el monto
  de ajuste que deja la Z cuadrada: 1.611.610 en la carga 1 y 1.625.110 en la carga 2.

| Carga | Archivo | Terminal | Caso | Buscar | Cargar |
|---|---|---|---|---|---|
| 1 | `carga1_ingresar_16-12-2026.csv` | T1 | Z completa: 84 conceptos, total de venta 60.060 | CARGADO "Z cuadrada" | GRABADO "Grabado: Z" |
| 1 | ″ | T10 | Z mínima: `VTA_MONTOBOL` = `REC_MEFECTIVOPOS` = 300.000, el resto vacío | CARGADO "Z cuadrada" | GRABADO "Grabado: Z" |
| 1 | ″ | T12 | Igual a T1 con +7 en `VTA_MONTOBOL` | ERROR "Z descuadrada: diferencia -7." | No se toca |
| 2 | `carga2_reemplazo_16-12-2026.csv` | T1 | Reemplazo: otros montos (total 62.560) y otra identificación (21:30, secuencia y boleta 7212) | CARGADO "Z cuadrada" | GRABADO "Grabado: Z" (reemplaza la Z de la carga 1) |

## Antes de empezar

1. En test, `../traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql` ejecutado completo (v2.1: `VTA_PAINT_Z`
   CHI = producción, `00_homologa_zzz`, DET de 84 montos y packages v2.1 en `VALID`).
2. Exe compilado con `Form174`, `Form175` y `MDIForm1` de FCDVT-1, y un usuario de Chile con el
   permiso 462 (`../01_menu_ingreso_masivo_z.sql`).

## Pasos

1. Abrir `verifica_sesion.sql` y revisar el bloque `-- EDITAR` (fecha 16-12-2026, local 9001).
   Correr el **bloque A** (solo lectura):
   - A1 `OK`, A2 todo `VALID`, A3 `OK: … v2.1`, **A4 sin filas**, A5 `OK`, A6 100 / 84 / 9;
   - A7 con 3 terminales; A8 y A9 sin filas; A10 sin filas la primera vez.
   - Si algo falla, no seguir: revisar el traspaso.
2. F8 con el usuario de Chile ▸ botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar**
   `carga1_ingresar_16-12-2026.csv`. Grilla: T1 y T10 CARGADO, T12 ERROR "Z descuadrada:
   diferencia -7.".
3. **Cargar**: T1 y T10 GRABADO. Anotar el número de carga y ponerlo en `:v_carga1`.
4. Correr el **bloque B**. Todas las consultas "esperado: 0 filas" tienen que salir vacías. B2, B9
   y B10 son informativas: B9 muestra las 9 columnas que solo existen en test, con su valor por
   defecto, porque la carga no las escribe.
5. **Revisión en Form19** (Ingreso de Cierres de Terminal): local 9001, terminal 1, fecha
   16-12-2026; hora, secuencia, boleta, vendedor y contador con cualquier valor (Form19 solo pide que
   no estén vacíos). La grilla debe mostrar la Z cargada, sin "Error 13", con estos valores. **No
   presionar Grabar:** cerrar la pantalla sin grabar.

   | Glosa en pantalla | Columna | Origen | Carga 1 | Carga 2 |
   |---|---|---|---|---|
   | BOLETAS | `VTA_MONTOBOL` | col. 10 | 10.010 | 10.510 |
   | GUIAS FACTURABLES | `REC_MTOTALGUIA` | col. 14 | 14.014 | 14.514 |
   | TOTALES | `VTA_TOTALVTA` | total | 60.060 | 62.560 |
   | EFECTIVO P.O.S | `REC_MEFECTIVOPOS` | col. 15 | 1.611.610 | 1.625.110 |
   | TRANSBANK | `REC_MTRANSBANK` | col. 18 | 18.018 | 18.518 |
   | TOTAL TARJETAS | `REC_MTARJ` | total | 37.037 | 38.037 |
   | TELEFONIA | `REC_MTELEFONIA` | total | 254.254 | 256.254 |
   | RECAUDACION | `REC_MRECAUDACIONES` | total | 715.715 | 721.215 |
   | AJUSTE LEY 20956 | `REC_MTOTALPESO` | col. 92 | 92.092 | 92.592 |
   | FPAY | `REC_FPAY` | col. 93 | 93.093 | 93.593 |
   | VALIDACION ZZZ | `REC_MDIFERENCIAZ` | cuadratura | 0 | 0 |

6. **Buscar** `carga2_reemplazo_16-12-2026.csv` ▸ CARGADO ▸ **Cargar** ▸ GRABADO. Poner el número en
   `:v_carga2`.
7. Correr el **bloque C**: todas las consultas en 0 filas. Opcional: repetir el paso 5 y comprobar
   la columna "Carga 2".
8. Guardar la salida de los bloques A, B y C como evidencia (por ejemplo en `resultados/`).

## Si una consulta muestra filas

Cada fila es una diferencia: `columna`, `esperado` y `real`. `(sin fila o nulo)` significa que no se
grabó.

- **B1 con "No se grabo …":** Cargar falló. El mensaje trae el error de Oracle (por ejemplo
  `ORA-01400` si una columna `NOT NULL` quedara sin valor).
- **B4 o B6:** la columna que aparece es la que se grabó mal. El monto real dice de qué columna del
  CSV vino (`n×1000 + n`).
- **B5 o B7:** son los triggers de test. En producción los triggers pueden ser distintos; no son
  parte de la carga.

## Producción

En producción no se corre esta sesión: no se carga nada de prueba. Antes de instalar se corre solo
`../00_prechecks.sql` (solo lectura), con las secciones 11 a 15 en 0 filas, y después
`../01_menu_ingreso_masivo_z.sql` e `../INSTALAR.sql`.

## Limpieza (solo test)

`../98_limpia_prueba.sql`, primero con la **carga 2** y después con la **carga 1**: primero
`v_ejecutar = 'N'` (solo cuenta) y después `'Y'`. Borra `VTA_ZZZ`, `VTA_LIBVTA` y `VTA_TERMSTAT` de
los grupos grabados. No borra `VTA_TARJ` ni `VTA_MOVDET` 'AL', que los escriben los triggers (igual
que con Form19). Si se repite la sesión, los triggers los actualizan con los montos nuevos (A10 los
muestra).

## Regenerar (otra fecha u otro local)

```
py -3 arma_sesion.py
py -3 arma_sesion.py --fecha 14-12-2026 --local 9001
```

Arma los dos CSV y `verifica_sesion.sql`, valida que T1 y T10 cuadren y que T12 dé −7, y calcula los
esperados (totales y recaudación según las filas de Form19, y los triggers de test). Lee
`../pruebas_cargar/encabezado.txt` y `../pruebas_cargar/paint_z_chi.csv`. Si se cambia la fecha,
también cambia en el bloque `EDITAR` del SQL generado.

## Archivos

| Archivo | Qué es |
|---|---|
| `carga1_ingresar_16-12-2026.csv` | Carga 1: T1 completa, T10 mínima, T12 descuadrada |
| `carga2_reemplazo_16-12-2026.csv` | Carga 2: reemplazo de T1 |
| `verifica_sesion.sql` | Bloques A (antes), B (carga 1) y C (carga 2). Solo lectura, generado |
| `arma_sesion.py` | Generador y validador de los CSV y del SQL |
