# FCDVT-287 · Exportar los cierres Y y Z de Tottus Chile (plantilla de carga)

- **Ticket:** FCDVT-287 — `[SCCFIN][F8] HU04-EXT · Exportar los cierres Y y Z en el formato de la plantilla de carga · Tottus Chile`
- **Estado:** Refining · FCDVT Sprint 4 · 2 SP · informador `ext_lcalderonn` · asignada a `ext_nruz`
- **Fuente:** `Req-FCDVT-287-exporta-yz-sfcl/FCDVT-287.doc` (export de Jira) + `image-20261116-123023.png` (maqueta)

Es el **gemelo de FCDVT-259** (que hizo lo mismo para Falabella Colombia): mismo
formulario (`Form176`), mismos filtros y mismo CSV; cambian las tablas
(`VTA_SFCL*`) y los 63 conceptos. Exporta a CSV los cierres Y y Z de un rango
de fechas, local y terminal con la estructura de la plantilla de carga, para
volver a cargarlos en `Form174` sin armar el archivo a mano.

## Criterios de aceptación (Gherkin)

1. Local 5, Terminal 0, un día con 6 terminales con Y y Z → CSV con la fila de
   títulos de la plantilla + **12 filas** (6 Y y 6 Z), identificación
   (`FECHA`…`TIPO_CARGA`) y montos en el orden de la plantilla.
2. **NRO_Y**: cada Y con su número, la Z con `NRO_Y` vacía; orden por local,
   terminal, **primero las Y y luego la Z, y por hora** (ver decisión 1).
3. El archivo exportado, sin cambios, se recarga en la carga masiva de Tottus
   sin diferencias de formato.
4. Sin cierres → «No existen cierres Y/Z para los filtros seleccionados», sin archivo.
5. Fecha Fin < Fecha Inicio → aviso, sin archivo.

Formato: una fila por cierre; fechas `DD-MM-AAAA`; montos enteros sin separador
de miles. Nombre de archivo: `carga_Y_compensa_<ddmmyyyy>_<ddmmyyyy>.csv`.

## Decisiones (30-11-2026)

1. **Orden igual que FACO** (Z primero y después las Y por número), a diferencia
   del AC que pide "primero las Y y luego la Z, por hora". La numeración de Y es
   cronológica y la recarga no depende del orden. Queda como desviación
   consciente documentada.
2. **Z armada** con la suma de las Y para el terminal-día con Y y sin Z, como FACO.
3. **Montos truncados** a entero (la plantilla solo acepta `^-?[0-9]{1,15}$`).
4. **`Cambios\` sincronizado completo** desde `FTEPROD\` al cerrar (deuda
   acumulada de FCDVT-1/FCDVT-10); `Cambios\PROD\` no se toca.
5. **Nombre de archivo de la maqueta** (`carga_Y_compensa_…`), aunque en Tottus
   no exista la compensación DI.

## Artefactos

### Base — `sql/FCDVT-287-exporta-yz-sfcl/`

| Paso | Archivo | Qué es |
|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: 461 libre, perfiles del 460, packages VALID, 74 columnas, cierres recientes |
| — | `INSTALAR.sql` | `02`+`03` con `whenever sqlerror exit failure rollback` |
| 2 | `02_pkg_f8_exporta_masiva_yz_sfcl_spec.sql` | `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (spec) |
| 3 | `03_pkg_f8_exporta_masiva_yz_sfcl_body.sql` | Cuerpo: `fn_encabezado`, `fn_lineas`, Z armada |
| 4 | `04_grants_sinonimos.sql` | Grant + sinónimo (si el exe usa otro usuario) |
| 5 | `05_pruebas.sql` | Solo lectura: encabezado, filtros, ORA-20004, formato de líneas |
| 1 | `01_menu_exporta_yz_sfcl.sql` | Permiso 461 en `VTA_SFCLMENU`/`VTA_SFCLRELPERMEN` (9, 10, 12). **Solo junto con el exe nuevo** |
| — | `99_rollback.sql` | Por partes: A quita el 461, B quita el package |
| — | `00_LEEME.md` | Índice y orden de ejecución |
| — | `pruebas/` | Sesión de prueba punta a punta (exportar + recargar + Z armada + negativos) |

Dependencia: `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado` (74 columnas) y
`PKG_F8_GRABA_MASIVA_YZ_SFCL` de `sql/FCDVT-10-carga-masiva-yz-sfcl/`, instalados y VALID.

### Exe — `FTEPROD/`

- `Form176.frm`: `mHabilitado = (FACO Or SFCL)`, mensaje de país, y
  `PaqueteExportaYZ()` que elige `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (FACO) o
  `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (SFCL). Respaldo `Form176.frm.bak_FCDVT-287`.
- `MDIForm1.frm`: permiso 461 para `(FACO Or SFCL)` y `Case "EXPYZ"` abre
  Form176 en los dos países. Respaldo `MDIForm1.frm.bak_FCDVT-287`.
- `recaudacion.vbp`: sin cambios (`Form=Form176.frm` ya está).
- `Cambios\`: `archivos\` (Form174/175/176 y MDIForm1 sincronizados con el
  fuente vivo), `diffs\` y `MANIFIESTO.md5` regenerados; `README.md` §2.3, §2.7
  y §3 actualizados.

## Diseño del package (detalle en `sql/FCDVT-287-exporta-yz-sfcl/00_LEEME.md`)

`fn_lineas(local, terminal, ini, fin, grupo)` arma el SELECT dinámicamente desde
`c_encabezado`: identificación inversa de `pr_ins_libvta`/`pr_ins_zzz`, montos
`to_char(trunc(nvl(col,0)),'FM…')`, join `z.rec_techkey(+) = l.vta_techkey`,
filtro `vta_tiporeg in ('F8','Y') and vta_estado='A'`. Una columna inexistente
→ **ORA-20006**; fechas sin dato → **ORA-20005**; fin < inicio → **ORA-20004**.

## Pendientes

- Sin VB6 en esta máquina: los `.frm` se entregan **sin compilar**; no se ejecutó DDL/DML.
- En test hay que verificar FCDVT-10 (recompilar `03`/`04` tras el `ORA-06502` de `c_encabezado`).
- El permiso 461 de SFCL se instala **junto con el exe nuevo** (con el exe
  anterior corta la carga de los permisos siguientes).
- Regresión FACO: el package de FACO (`PKG_F8_EXPORTA_MASIVA_YZ_FACO`) no se toca.

## Historial

- **30-11-2026**: análisis de la HU, decisiones, scripts `sql/FCDVT-287-exporta-yz-sfcl/`,
  `Form176.frm` y `MDIForm1.frm` para SFCL, y sincronización de `Cambios\`.
- **30-11-2026**: `MANIFIESTO_FCDVT-287.md5` (43 archivos congelados, MD5
  crudo; `docs/` = raíz del repo doc, `FTEPROD/` = `../../FTEPROD/`).
- **10-12-2026**: `Req-FCDVT-287-exporta-yz-sfcl/Homologacion_Pantalla_YZ_vs_Excel_Carga_SFCL.xlsx`,
  comparación de la pantalla (`VTA_PAINT_Z` SFCL de test del 18-11-2026,
  `sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/paint_z_sfcl.csv`) con el CSV de 74 columnas, con el
  número y la letra de columna de Excel (A a BV). Los 63 conceptos editables calzan
  uno a uno y en el mismo orden. Las 8 filas `pop_up = 1` con columna técnica (los 5
  medios de ACT. GIFT CARD, TARJETA EXT., PREPAGO MOVISTAR, CANJE DE PUNTOS) son
  títulos no editables en la pantalla y no llevan columna. Mismo formato que el de
  Chile (`Req-FCDVT-285-exporta-z-chi/`).
- **21-12-2026**: error en prod al Exportar SFCL (`ORA-20006`, `REC_MFPAY` no existe en
  `VTA_SFCLZZZ` de prod). `03_pkg_f8_exporta_masiva_yz_sfcl_body.sql`: `REC_MFPAY` sale siempre 0;
  `00_prechecks.sql` §5 la exceptúa. En FCDVT-10, `04c` deja de grabarla. Sin cambio de exe.
  Falta recompilar el body `03` (y `04c` de FCDVT-10) como dueño en prod y test.
