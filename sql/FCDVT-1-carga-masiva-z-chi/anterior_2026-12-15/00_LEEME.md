# FCDVT-1: scripts de base de datos (carga masiva de cierres Z - Falabella Chile)

Requerimiento: `../Req-FCDVT-1-carga-masiva-z-chi/README_FCDVT-1.md`. Los scripts no llevan prefijo de
esquema; se ejecutan conectado como el dueño de las tablas `VTA_*` (en test: `INTRANETTS`).

Chile (`Flg_Pais$ = "CHI"`): tablas **sin prefijo** (`VTA_CARGA_Z_*`, `VTA_LIBVTA`, `VTA_ZZZ`,
`VTA_TERMSTAT`, `VTA_ESTATUS`, `VTA_TERMINALES`) y techkey `VTA_TEC_SEC`. Solo Z (no hay Y).

> **PASO PREVIO (obligatorio en desarrollo/test; NUNCA en producción):** ejecutar
> `00_homologa_paint_z.sql` para corregir el concepto duplicado de `VTA_PAINT_Z` CHI
> (homologa con producción: elimina 'REV PAGO KIOSCO' y 'ECOMPAY').
>
> Además, en **desarrollo** (el clon `INTRANETDE` está desactualizado): ejecutar
> `00_homologa_zzz.sql` para agregar la columna `REC_APP` a `VTA_ZZZ`. La columna existe
> en producción/test (`INTRANETTS.VTA_ZZZ`, `NUMBER(15,2)`), falta en el clon de desarrollo
> y sin ella `PKG_F8_GRABA_MASIVA_Z` no compila (`ORA-00904 "REC_APP"`).

| Orden | Script | Qué hace | Estado |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: conceptos CHI, columnas, secuencia, menú 462 libre, perfiles con permiso 15, volumen | Sin ejecutar |
| 1 | `01_menu_ingreso_masivo_z.sql` | Permiso **462** "Ingreso de cierre de terminal Z masivo" (CHILE): 1 INSERT en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil. No reejecutable (PK) | Sin ejecutar |
| 2 | `02_tablas_carga_z.sql` | Crea `VTA_CARGA_Z_DET` (92 montos), `VTA_CARGA_Z_RES`, `VTA_CARGA_Z_LOG` y `SEQ_VTA_CARGA_Z[_LOG]`. Solo crea lo que no existe | Sin ejecutar |
| 3 | `03_pkg_carga_masiva_z_spec.sql` | Spec de `PKG_F8_CARGA_MASIVA_Z`: `c_encabezado` (101 col), `fn_encabezado`, `prc_inicia`, `prc_inserta_linea`, `prc_procesa` | Sin ejecutar |
| 4 | `04_pkg_carga_masiva_z_body.sql` | Body de Buscar: validaciones de lectura/validación, **cuadratura 7 fórmulas**, resumen | Sin ejecutar |
| 4b | `04b_pkg_f8_graba_masiva_z_spec.sql` | Spec de `PKG_F8_GRABA_MASIVA_Z` (`c_estado_grabado`, `prc_graba`) | Sin ejecutar |
| 4c | `04c_pkg_f8_graba_masiva_z_body.sql` | Body de Cargar: INGRESAR (reemplazo) y MODIFICAR (update parcial), `C_MASIVA`, cuadratura, `vta_strecauda` | Sin ejecutar |
| 5 | `05_grants_sinonimos.sql` | Solo si el exe usa usuario ≠ dueño (referencia; normalmente no se ejecuta) | Sin ejecutar |
| 6 | `06_pruebas.sql` | Solo lectura: últimas cargas, resumen, errores y qué grabó Cargar en libvta/zzz/termstat | Sin ejecutar |
| 98 | `98_limpia_prueba.sql` | **Solo test.** Borra lo que grabó Cargar en los grupos GRABADO y los deja en CARGADO | Sin ejecutar |
| — | `INSTALAR.sql` | Ejecuta 02, 03, 04, 04b, 04c y verifica `user_objects`/`user_errors` | Sin ejecutar |
| 99 | `99_rollback.sql` | Por partes: A quita permiso 462; B desinstala tablas/secuencias; C drop packages | Sin ejecutar |

Archivos de carga (CSV, formato `FORMATO_CARGA_Z_CHI.md`):

| Archivo | Qué es |
|---|---|
| `plantilla_carga_Z_CHI.csv` | Encabezado de **101 columnas** (9 identif + 92 conceptos) y 1 fila de ejemplo (montos en 0) |

## Notas

- **Encabezado 101 columnas** = 9 de identificación + 92 conceptos (`vta_paint_z.vta_cmp_asoc` con
  `pop_up = 0` de CHI, en orden `vta_order_z`). Los 9 "totales" (`pop_up = 3`) **no** se piden: los
  calcula la carga o el trigger `TRG_VTA_ZZZ_I` (p. ej. `rec_mefectivo`).
- **Cuadratura** (rechazo de descuadre): las 7 fórmulas de `vta_validadorzzz`, `diferencia =
  x7 − x6 − x5 − x4 − x3 − x2 − x1` (mismo cálculo que `FuncMontoValidaZZZ` de `Módulo1.bas`).
  Un grupo descuadrado queda `ERROR` y no se graba (DEC-023).
- **MODIFICAR**: `TIPO_CARGA = MODIFICAR` cambia solo los montos informados (vacío = no cambia);
  la identificación se conserva. Si la Z no existe o queda descuadrada, se rechaza.
- **`C_MASIVA`**: `TERMSTAT.ter_cerradopor` y `LIBVTA.vta_traspasado_por`.
- **Permiso 462 solo con el exe nuevo** (el exe anterior cae al `Else` de `SubBuscarOpcionMenu` y
  revienta el índice).
- El package de Cargar usa `PKG_F8_CARGA_MASIVA_Z.c_estado_ok`, así que va después de 03/04.
- **`fn_encabezado` faltaba en el body** (`03` la declaraba pero `04` no la definía; el body quedaba
  INVALID con `PLS-00323`). Corregido el 23-11-2026: `fn_encabezado` agregada justo antes de
  `prc_inicia` (llama `pr_config` y devuelve `c_encabezado`, 101 columnas). Verificado en desarrollo:
  body VALID y `fn_encabezado('CHI')` responde 101 campos.
