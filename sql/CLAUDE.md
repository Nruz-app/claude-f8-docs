# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Complementa `../../CLAUDE.md` (sobre todo §9, que se aplica completo). Aquí solo va lo propio de `docs/sql/`.

## Ejecución

- No hay build ni tests. Los scripts los ejecuta el usuario; Claude solo hace consultas de lectura (test requiere VPN Fortinet).
- SQL*Plus, desde la carpeta del ticket y conectado como dueño de las tablas `VTA_*`: `sqlplus <usuario>@<base> @INSTALAR.sql`. En DBeaver se ejecuta cada script en orden con Alt+X.
- `INSTALAR.sql`: `set echo on`, `whenever sqlerror exit failure rollback`, los `@NN_...` en orden y al final una consulta a `user_objects` (todo `VALID`) y `user_errors`. FSCC-12948 no usa `whenever sqlerror`.
- `00_prechecks.sql` es solo lectura. En `FSCC-12901_PROC_Y/` y `PROC_YZ/` va **sin `SET` ni `PROMPT`** para que corra en DBeaver; en las demás carpetas usa `prompt`.
- Grants y sinónimos (`09_grants_sinonimos.sql` o equivalente) se ejecutan aparte; hay que reemplazar `USUARIO_APP` / `DUENIO`.

## Convenciones observadas

- Los `.sql` son ASCII puro (sin tildes: "duenio", "Instalacion"). Los índices `.md` (`README.md`, `00_LEEME.md`, `traspaso_test/LEEME.md`) sí están en UTF-8 con tildes.
- Desde v2 (FSCC-12901 PROC_Y en adelante) no se usan variables de sustitución `&`: los valores que hay que completar a mano van en un bloque `declare` marcado `-- EDITAR`. Los scripts v1 (`FSCC-12957`, `FSCC-12958`, `T1_T2`) todavía usan `&ejecucion`, `&usuario_app`.
- SQL dinámico con binds por nombre (`DBMS_SQL`) y q-quote `q'[...]'`, ambos válidos en Oracle 10.2. En PROC_Y las tablas por país se escriben con marcas `VTA_{P}...`, `{NIVEL}`, `{USD}`, etc., que `FN_R` reemplaza según `pr_config` (`07_pkg_cierre_auto_body.sql`).
- Encabezado de cada script: bloque `-- ====` con ticket, versión, número de paso, objeto, fuente si es copia y referencias al exe con línea (`Form3Y.CierraTerminal :2801`).
- Numeración de archivos: `00_prechecks`, `00b_DESINSTALAR_TODO`, `01..08` (objetos por país con sufijo `_FACO`; genéricos, uno por base, sin sufijo), `09_grants_sinonimos`, `10_pruebas`, `99_rollback`. `99_rollback.sql` se ejecuta **por partes**: 1) apagar con los parámetros tipo 1502 de `VTA_<pfx>PARAM` (`CA_ACTIVO`, `CA_DI_ACTIVO` = `'N'`), 2) revertir una ejecución, 3) desinstalar.
- Subcarpetas recurrentes:
  - `traspaso_test/`: un único `TRASPASO_TEST_*.sql` + `ROLLBACK_TEST_*.sql` + `LEEME.md` para entregar a test;
  - `poc/`, `manual/` (`M1`/`M2`/`M9`), `prueba*/`: escenarios de prueba y evidencias en Excel;
  - `ddl_actual_desarrollo/` y `anterior_<fecha>/`: línea base o versión congelada. **No se ejecutan**; sirven para comparar y para armar el rollback.

## Carpetas y vigencia (al 20-10-2026)

| Carpeta | Qué es | Estado |
|---|---|---|
| `FSCC-12957/`, `FSCC-12958/` | v1 FACO, T1 (DI) y T2 (cierre) por separado | Histórico, no tocar |
| `FSCC-12901_T1_T2/` | v1 FACO consolidada (`PKG_F8_FACO_*`) | Histórico, no tocar |
| `FSCC-12901_COMPENSA_DI/` | Modelo 19-10: DI automática al cargar sobres, sin cierre (`PKG_F8_COMPENSA_DI_CARGA`, multipaís desde el 20-10 con marcas `{P}` como PROC_Y), y borrado de la v2 | **Vigente**, probado en test (versión solo FACO); la multipaís, sin ejecutar |
| `FSCC-12901_CIERRE_DIARIO/` | Cron de cierre diario (`PKG_F8_CIERRE_DIARIO`, lo llama nhal1; simula "Cerrar Terminal" de CC), multipaís (FACO) | **Vigente**, instalado en test por el usuario el 20-10 (spec recompilada el 22-10); cron en nhal1 pendiente; requiere COMPENSA_DI multipaís |
| `FSCC-12901_PROC_Y/` | v2 multipaís, solo cierre Y (en test desde el 14-10) | Reemplazada por COMPENSA_DI |
| `FSCC-12901_PROC_YZ/` | Copia de PROC_Y con la Z apagada | Reemplazada |
| `FSCC-12901_POC/` | POC con datos reales en INTRANETDE | Referencia |
| `FSCC-12948/` | `PKG_TRANSACC_DEPO_QUEUE` + trigger (cola Prosegur) | Listo, sin ejecutar |
| `FCDVT-14/` | Carga masiva Z/Y: `00_prechecks.sql`, `01_menu_ingreso_masivo_y.sql` (permiso 460 del submenú de Y en FACO), `02`-`06` + `INSTALAR.sql` (etapa Buscar: `PKG_F8_CARGA_MASIVA_YZ_FACO` y tablas `VTA_<pfx>CARGA_YZ_*`; multipaís desde el 03-11, solo FACO habilitado, estados PENDIENTE / ERROR / CARGADO; la versión solo FACO del 30-10 queda en `anterior_2026-11-03/`; desde el 04-11, `04b`/`04c` = `PKG_F8_GRABA_MASIVA_YZ_FACO` para Cargar, con estado GRABADO; respaldos `anterior_2026-11-04/` y `anterior_2026-11-04b/`), `pruebas/` (CSV de Buscar), `pruebas_cargar/` (CSV y scripts de Cargar), `prueba_carga_y_compensa_di_s1`..`s9`, `s10_exporta` y `s11_exporta` (sesiones con la DI de FSCC-12901; la s7 agrega la recarga v1/v2, la s10, con el v1 solo, el ida y vuelta de FCDVT-259: cargar, exportar con Form176 y recargar el CSV exportado, y la s11 es la s10 con la fecha 16-12-2026), `98_limpia_prueba.sql` (solo test), `99_rollback.sql` por partes, `00_LEEME.md`, CSV de ejemplo y copias de la plantilla y su `FORMATO` | En desarrollo; `01` ejecutado en test el 20-10 (falta producción); `02`-`04` sin ejecutar |
| `FCDVT-259/` | Exportar Cierres Y y Z (Form176), solo FACO: `01` permiso 461, `02`/`03` `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (antes `FCDVT-14/04d`/`04e`, multipaís, nunca instalado), `04` grants, `05` pruebas, `99` rollback, `pruebas/` (antes `FCDVT-14/pruebas_descargar/`) | Escrito el 16-11-2026; sin ejecutar |
| `FCDVT-287/` | Exportar Cierres Y y Z de **Tottus Chile (`SFCL`)** (Form176, gemelo de FCDVT-259): `00` prechecks, `01` permiso 461 de SFCL, `02`/`03` `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (copia de `FCDVT-259` con tablas `VTA_SFCL*`, encabezado de 74 columnas de Tottus, montos truncados a entero y ORA-20006 si falta una columna), `04` grants, `05` pruebas, `99` rollback, `pruebas/` | Escrito el 30-11-2026; sin ejecutar |
| `FCDVT-10/` | Carga masiva Z/Y de Tottus Chile (`SFCL`): `PKG_F8_CARGA_MASIVA_YZ_SFCL` (Buscar) y `PKG_F8_GRABA_MASIVA_YZ_SFCL` (Cargar), mismas firmas y **mismas reglas que FACO** desde el 19-11-2026 (solo INGRESAR, 1 Z y al menos 1 Y, Z = ΣY, cerrados en Cargar); solo cambian los campos: 63 conceptos en lista fija (`c_encabezado`) y total de venta con N.DEBITO y GUIA; tablas `VTA_SFCLCARGA_YZ_DET/RES/LOG` (DET con una columna por concepto, como `VTA_FACOCARGA_YZ_DET`). La versión anterior (conceptos de `VTA_PAINT_Z`, MODIFICAR, Y1 automática y fórmula de la Z) está en `anterior_2026-11-19/`. `01` es el permiso 460 de SFCL y `07` migra un ambiente ya instalado con la DET corta + `DETM` (ya no existe). `prueba_recarga_v1_v2/`: prueba de recarga con generador de CSV (`arma_prueba.py`) desde `VTA_PAINT_Z` exportado | Escrito el 11-11-2026; DET ancha el 18-11-2026; reglas de Colombia el 19-11-2026; en test está la versión del 11-11 (falta `07` + recompilar) |
| `FCDVT-1/` | Carga masiva de cierres Z de **Falabella Chile (`CHI`)** (`Form174`, permiso 462): `PKG_F8_CARGA_MASIVA_Z` (Buscar) y `PKG_F8_GRABA_MASIVA_Z` (Cargar), tablas `VTA_CARGA_Z_DET/RES/LOG` (sin prefijo). **v2 del 15-12-2026**: 84 conceptos (93 columnas) y cuadratura del `VTA_PAINT_Z` CHI de **producción** (la v1, con el de test, está en `anterior_2026-12-15/`). `00_homologa_paint_z.sql` deja `VTA_PAINT_Z` CHI de desa/test igual a producción (corrige el error 13 de `Form19`; nunca en producción), `07_migra_det_92a84.sql` migra la DET de test, `traspaso_test/` (traspaso y rollback v2), `pruebas_cargar/` (s01 a s10), `demo_presentacion/`, `prueba_2026_*` (evidencia v1, 101 columnas). **v2.1 (16-12-2026): enfocada en producción** (producción no se modifica; `00_homologa_zzz.sql` crea en desa/test las columnas de `VTA_ZZZ` de producción que falten y las que sobran en test se ignoran; `00_prechecks` §13 a §15 para correr en producción; respaldo en `anterior_2026-12-16/`) | v1 en test desde el 23-11-2026; `00_homologa_paint_z` ejecutado en test el 16-12; resto de la v2.1 sin ejecutar |
| `FCDVT-61/` | ECOMPAY no queda en la Y de Falabella Colombia (HU-16.1, investigación): `00_LEEME.md`, `01_traza_ecompay_y.sql` (R1 a R8) y `02_veredicto_app_o_data.sql` (V1 a V3b: ¿aplicación o carga de datos?), los dos **solo lectura**, por eso no hay `00_prechecks`, `INSTALAR` ni `99_rollback`. `prueba_ecompay_s1/`: sesión de test (11-12-2026, local 5, T1 a T3), carga con `Form174` la Z y las Y con ECOMPAY −1.769.800 y se mira en `Form3`/`Form3Y`; `pe0`/`pe2` de lectura y `pe9_limpiar.sql` borra (solo test). Resultados en `resultados/<test\|prod>_<fecha>/`. Spec en `docs/specs/FCDVT-61/` (no está en disco al 14-12) | Escrito el 14-12-2026; sin ejecutar |

Antes de editar, leer `docs/README_<ticket>.md` y el `README.md` / `00_LEEME.md` de la carpeta: ahí están el orden de ejecución y lo que ya se probó.

## Copias

Un mismo script vive en varias carpetas (`PROC_Y` ↔ `PROC_YZ` ↔ `traspaso_test/` ↔ `poc/`). Al cambiar uno, actualizar todas las copias, su encabezado de fuente y la tabla del índice; si hay un hito cerca, regenerar el manifiesto MD5 (ver §9 de la raíz).
