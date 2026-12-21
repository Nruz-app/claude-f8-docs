# FCDVT-1: scripts de base de datos (carga masiva de cierres Z - Falabella Chile)

Requerimiento: `../../Req-FCDVT-1-carga-masiva-z-chi/README_FCDVT-1.md`. Los scripts no llevan prefijo de
esquema; se ejecutan conectado como el dueño de las tablas `VTA_*` (en test: `INTRANETTS`).

Chile (`Flg_Pais$ = "CHI"`): tablas **sin prefijo** (`VTA_CARGA_Z_*`, `VTA_LIBVTA`, `VTA_ZZZ`,
`VTA_TERMSTAT`, `VTA_ESTATUS`, `VTA_TERMINALES`) y techkey `VTA_TEC_SEC`. Solo Z (no hay Y).

> **v2 (15-12-2026): alineada con el `VTA_PAINT_Z` CHI de PRODUCCIÓN.** La v1 (23-11-2026) se armó
> con el `VTA_PAINT_Z` de test, que **no es igual al de producción** (108 filas y 92 conceptos
> editables contra 100 y 84, con otros órdenes y otras fórmulas de cuadratura). Fuente de verdad:
> `../../Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z_PROD_CHI_2026-12-15.csv` (export de producción). La v1 queda
> congelada en `anterior_2026-12-15/` (no se ejecuta; es la base del rollback de test).

> **v2.1 (16-12-2026): ENFOCADO EN PRODUCCIÓN.** Regla del usuario: producción manda y **no se modifica**;
> si producción tiene una columna que test/desa no tiene, se crea **solo en test/desa**
> (`00_homologa_zzz.sql`); las columnas que sobran en test son error de ambiente y **se ignoran**.
> `VTA_ZZZ` de producción tiene 110 columnas y la de test 119 (fuente: `../../Req-FCDVT-1-carga-masiva-z-chi/VTA_ZZZ_columnas_TEST_PROD_2026-12-16.txt`;
> ahí los nombres de producción vienen cortados: `C_X` = `REC_X`). A test no le falta ninguna; le
> sobran 9 (`REC_MPAGOGIFTCORP`, `REC_JVALDEZ`, `REC_FAZZIL`, `REC_RAPPI`, `REC_PEDIDOSYA`, `REC_SODEXO`, `REC_UBEREATS`, `REC_CORNERSHOP`, `REC_APP`), que la carga no usa. Las 95 columnas de
> `VTA_ZZZ` que usa la carga están en producción (verificado). El orden de las columnas también
> difiere, pero no afecta: todos los insert llevan lista de columnas. Lo anterior a este cambio
> está en `anterior_2026-12-16/`.

## Qué ejecutar según el ambiente

| Ambiente | Qué ejecutar |
|---|---|
| **Test** (o desarrollo) **con la v1 ya instalada** | `traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql` (deja `VTA_PAINT_Z` CHI igual a producción, crea en `VTA_ZZZ` las columnas de producción que falten —hoy ninguna—, migra la DET de 92 a 84 montos y recompila los packages). Rollback: `traspaso_test/ROLLBACK_TEST_FCDVT-1_v2.sql`. Ver `traspaso_test/LEEME.md` |
| Test / desarrollo **sin** FCDVT-1 | `00_homologa_paint_z.sql`, `00_homologa_zzz.sql`, `01_menu_ingreso_masivo_z.sql` e `INSTALAR.sql` |
| **Producción** | `00_prechecks.sql` (las secciones **11 a 15** deben dar **0 filas**), `01_menu_ingreso_masivo_z.sql` e `INSTALAR.sql`. **Nunca** `00_homologa_paint_z.sql`, `00_homologa_zzz.sql` ni `07_migra_det_92a84.sql`: producción no se modifica |

> `00_homologa_zzz.sql` se reescribió en la v2.1: la v1 agregaba `REC_APP` diciendo que existía en
> producción, y **no existe**. Ahora solo crea en desa/test las columnas de producción que falten.

## Por qué fallaba Form19 en test ("Error 13: No coinciden los tipos")

`Form19` (Ingreso de Cierres de Terminal) arma la grilla con las filas de `VTA_PAINT_Z` CHI ordenadas
por `vta_order_z` y, en la rama Chile, lee **números de fila fijos**: `GrabarTerceraZZZ` hace
`CDbl(Grid1.TextMatrix(58,1)) + CDbl(Grid1.TextMatrix(96,1))` (recaudación) y las filas 59 + 97
(reversa), y `Grid1_KeyPress` suma los totales de las filas 7, 13, 24, 43, 49, 62, 65 y 75. Con el
`VTA_PAINT_Z` de test la fila 59 es un título vacío y `CDbl("")` da el error 13. Con el de producción
todas esas filas calzan (`00_homologa_paint_z.sql` V4 y `00_prechecks.sql` §12 lo verifican). El
exe no cambia.

## Scripts

| Orden | Script | Qué hace | Estado |
|---|---|---|---|
| 0 | `00_homologa_paint_z.sql` | **Solo desa/test.** Respaldo `VTA_PAINT_Z_CHI_BK1215` y deja `VTA_PAINT_Z` CHI = producción (100 filas; `VTA_DENOM` se conserva del respaldo). Reejecutable. v2 | Sin ejecutar |
| 0 | `00_homologa_zzz.sql` | **Solo desa/test.** Crea en `VTA_ZZZ` las columnas de producción que falten (tipo del clon de test; hoy no agrega nada) e informa las que sobran, sin borrarlas. Reejecutable. v2.1 | Sin ejecutar |
| 0 | `00_prechecks.sql` | Solo lectura: conceptos CHI, columnas, secuencia, menú 462 libre, perfiles, volumen; v2: §11 `VTA_PAINT_Z` CHI = producción y §12 filas fijas de Form19; v2.1: §13 columnas que usa la carga, §14 `NOT NULL` sin default que la carga no llena, §15 columnas de `VTA_ZZZ` que no están en producción. **Correr también en producción antes de instalar** (todo en 0 filas; en test §15 lista las sobrantes) | Sin ejecutar |
| 1 | `01_menu_ingreso_masivo_z.sql` | Permiso **462** "Ingreso de cierre de terminal Z masivo" (CHILE): 1 INSERT en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil. No reejecutable (PK) | Sin cambios en v2 |
| 2 | `02_tablas_carga_z.sql` | Crea `VTA_CARGA_Z_DET` (**84 montos**, v2), `VTA_CARGA_Z_RES`, `VTA_CARGA_Z_LOG`, `IND_VTA_CARGA_Z_LOG_01` y `SEQ_VTA_CARGA_Z[_LOG]`. v2.2: `create` directos, sin PL/SQL; **no reejecutable** (si ya existen, `ORA-00955` y sigue; recrear con `99_rollback.sql` parte B) | v2.2 |
| 3 | `03_pkg_carga_masiva_z_spec.sql` | Spec de `PKG_F8_CARGA_MASIVA_Z`: `c_encabezado` (**93 col**), `fn_encabezado`, `prc_inicia`, `prc_inserta_linea`, `prc_procesa` | v2 |
| 4 | `04_pkg_carga_masiva_z_body.sql` | Body de Buscar: lectura y validaciones, **cuadratura con los 7 grupos de producción**, total de venta de 5 conceptos, MODIFICAR sin identificación | v2 |
| 4b | `04b_pkg_f8_graba_masiva_z_spec.sql` | Spec de `PKG_F8_GRABA_MASIVA_Z` (`c_estado_grabado`, `prc_graba`) | Sin cambios en v2 |
| 4c | `04c_pkg_f8_graba_masiva_z_body.sql` | Body de Cargar: INGRESAR (reemplazo) y MODIFICAR (update parcial); v2: totales de Form19 en ZZZ, recaudación como Form19, cuadratura de producción; v2.1: solo columnas de `VTA_ZZZ` de producción y montos con `nvl(…, 0)` | v2.1 |
| 5 | `05_grants_sinonimos.sql` | Solo si el exe usa usuario ≠ dueño (referencia; normalmente no se ejecuta) | Sin cambios |
| 6 | `06_pruebas.sql` | Solo lectura: últimas cargas, resumen, errores, libvta/termstat/zzz; v2: binds (sin `&`), §8 totales de ZZZ y §9 control de recaudación | v2 |
| 7 | `07_migra_det_92a84.sql` | **Solo donde ya se ejecutó `02` v1** (test/desa): `VTA_CARGA_Z_DET` +4 / −12 columnas. Reejecutable. Va antes de recompilar 04/04c | Nuevo v2 |
| 98 | `98_limpia_prueba.sql` | **Solo test.** Borra lo que grabó Cargar en los grupos GRABADO y los deja en CARGADO | Sin cambios |
| — | `INSTALAR.sql` | Ejecuta 02, 03, 04, 04b, 04c y verifica `user_objects`/`user_errors` | Nota v2 |
| 99 | `99_rollback.sql` | Por partes: A quita permiso 462; B desinstala tablas/secuencias; C drop packages; **D** (v2) borra el respaldo `VTA_PAINT_Z_CHI_BK1215` | v2 |
| — | `traspaso_test/` | `TRASPASO_TEST_FCDVT-1_v2.sql` (v2.1: paso 2 `00_homologa_zzz.sql`), `ROLLBACK_TEST_FCDVT-1_v2.sql` y `LEEME.md` | v2.1 |

Archivos de carga (CSV, formato `FORMATO_CARGA_Z_CHI.md`):

| Archivo | Qué es |
|---|---|
| `plantilla_carga_Z_CHI.csv` | Encabezado de **93 columnas** (9 identif. + 84 conceptos) y 1 fila de ejemplo (montos en 0) |
| `pruebas_cargar/` | Casos s01 a s10 y generador `arma_csv.py` (v2, 93 columnas) |
| `demo_presentacion/` | Demo de 3 terminales y `arma_demo.ps1` (v2) |
| `prueba_2026_11_23/`, `prueba_2026_11_24/`, `prueba_2026_12_01/` | Evidencia de sesiones con la v1 (**101 columnas**: no sirven con la v2) |
| `prueba_2026_12_16/` | **Sesión v2.1** (solo INGRESAR y reemplazo): T1 con los 84 conceptos de producción distintos de 0, T10 mínima, T12 descuadrada; `verifica_sesion.sql` compara columna por columna `VTA_LIBVTA`, `VTA_ZZZ`, triggers, `VTA_TARJ` y `VTA_MOVDET` 'AL' (esperado: 0 filas); generador `arma_sesion.py` |
| `prueba_2026_12_17/` | **Sesión v2.1** con datos del **16-12-2026** (local 9001): repite `prueba_2026_12_16/` con otra fecha, mismos montos y esperados; generador `arma_sesion.py --fecha 16-12-2026` |
| `Homologacion_Columnas_Z_CHI.xlsx` | Columnas de la carga contra `VTA_PAINT_Z` de producción (v2) |

## Qué cambió en la v2 (15-12-2026)

| Tema | v1 (23-11-2026) | v2 |
|---|---|---|
| `VTA_PAINT_Z` CHI | El de test (108 filas) | El de producción (100 filas) |
| Conceptos del CSV | 92 (101 columnas) | 84 (93 columnas). Agrega `REC_MTOTEMPRESA`, `REC_MTOTMISCELANEO`, `REC_PAGOKIOSCO`, `REC_REVPAGOKIOSCO`; quita `REC_MTICKETRESTAURANT`, `REC_MPAGOGIFTCORP`, `REC_MTOTPAGOBANCO`, `REC_MTOTALREVTRF`, `REC_APP`, `REC_JVALDEZ`, `REC_FAZZIL`, `REC_RAPPI`, `REC_PEDIDOSYA`, `REC_SODEXO`, `REC_UBEREATS`, `REC_CORNERSHOP` |
| Cuadratura | Grupos de test | Grupos de producción (§ "Notas") |
| `vta_totalvta` | BOLETAS + N.CREDITO + FACTURA | + N.DEBITO + GUIAS (fila 7 de Form19 = grupo 1) |
| Totales de ZZZ | No se grababan | Se graban como Form19 (`REC_MTARJ`, `REC_MTICKETRESTAURANT`, `REC_MTOTATRF`, `REC_MTOTALREVTRF`, `REC_MTELEFONIA`, `REC_MRECAUDACIONES` = `REC_MTOTRECAUDA`, `REC_MREVRECAUDACION` = `REC_MTOTREVRECAUDA`). Con `REC_MTOTATRF` y `REC_MTOTALREVTRF` el trigger calcula `REC_MGIFTPERCORP` |
| `vta_recaudacion` / `vta_revrecauda` | Suma de las recaudaciones de terceros | Como Form19: PAGO KIOSCO + TICKET REGALO NOVIOS / REV PAGO KIOSCO + REV T. REGALO NOVIOS |
| MODIFICAR en Buscar | Exigía la identificación, vacío = 0 y cuadraba solo la fila | Identificación 4 a 8 opcional, vacío = no cambia, la cuadratura la valida Cargar (`ORA-20013`) |

## Notas

- **Encabezado 93 columnas** = 9 de identificación + 84 conceptos (`vta_paint_z.vta_cmp_asoc` con
  `pop_up = 0` de CHI de producción, en orden `vta_order_z`). Los 9 "totales" (`pop_up = 3`) **no** se
  piden: los calcula la carga (como Form19) o el trigger `TRG_VTA_ZZZ_I` (`rec_mefectivo`).
- **Cuadratura** (rechazo de descuadre): las 7 fórmulas de `vta_validadorzzz`, `diferencia =
  x7 − x6 − x5 − x4 − x3 − x2 − x1` (mismo cálculo que `FuncMontoValidaZZZ` de `Módulo1.bas`). Grupos de
  producción: x1 venta (5 conceptos), x2 pagos (5), x3 recaudación de terceros y reversas
  (22), x4 dotaciones/atesoramiento (2), x5 envío de dinero (6), x6 activación gift y ECOMPAY
  (9), x7 formas de pago (23). Detalle en `FORMATO_CARGA_Z_CHI.md` §3. Un grupo descuadrado queda
  `ERROR` y no se graba (DEC-023).
- **MODIFICAR**: `TIPO_CARGA = MODIFICAR` cambia solo los montos informados (vacío = no cambia);
  la identificación se conserva (columnas 4 a 8 pueden ir vacías). Si la Z no existe o queda
  descuadrada, Cargar la rechaza sin grabar.
- **`C_MASIVA`**: `TERMSTAT.ter_cerradopor` y `LIBVTA.vta_traspasado_por`.
- **Permiso 462 solo con el exe nuevo** (el exe anterior cae al `Else` de `SubBuscarOpcionMenu` y
  revienta el índice).
- El package de Cargar usa `PKG_F8_CARGA_MASIVA_Z.c_estado_ok`, así que va después de 03/04.
- `Form174` no cambia en la v2: lee el encabezado con `fn_encabezado` y las glosas de `VTA_PAINT_Z`.
- **`fn_encabezado` faltaba en el body** (`03` la declaraba pero `04` no la definía; el body quedaba
  INVALID con `PLS-00323`). Corregido el 23-11-2026.
