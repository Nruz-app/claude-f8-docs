# FCDVT-285 · Exportar los cierres Z de Falabella Chile (plantilla de carga)

- **Ticket:** FCDVT-285 — `[SCCFIN][F8] HU03-EXT · Exportar los cierres Z en el formato de la plantilla de carga · Falabella Chile`
- **Estado:** Refining · FCDVT Sprint 4 · 2 SP · informador `ext_lcalderonn` · asignada a `ext_nruz`
- **Fuente:** `Req-FCDVT-285-exporta-z-chi/FCDVT-285.doc` (export de Jira) + `image-20261116-123023.png` (maqueta)

Es el **gemelo de FCDVT-259** (Colombia/FACO) y **FCDVT-287** (Tottus/SFCL):
mismo formulario (`Form176`), mismos filtros y mismo CSV; cambian las tablas
(`VTA_*`, sin prefijo), los 84 conceptos y el package. Exporta a CSV los cierres
**Z** de un rango de fechas, local y terminal con la estructura de la plantilla
de carga masiva de **FCDVT-1**, para volver a cargarlos en `Form174` sin armar el
archivo a mano. **Falabella Chile trabaja solo con Z** (no hay Y).

## Criterios de aceptación (Gherkin)

1. Local 5, Terminal 0, un día con 6 terminales con Z → CSV con la fila de
   títulos de la plantilla + **6 filas** (una por Z), identificación
   (`FECHA`…`TIPO_CARGA`) y montos en el orden de la plantilla.
2. **Solo Z**: todas las filas `TIPO_CARGA = INGRESAR` (no hay `TIPO` ni `NRO_Y`
   en la plantilla de Chile).
3. El archivo exportado, sin cambios, se recarga en la carga masiva de Chile sin
   diferencias de formato.
4. Sin cierres → «No existen cierres Z para los filtros seleccionados», sin archivo.
5. Fecha Fin < Fecha Inicio → aviso, sin archivo.

Formato: una fila por cierre; fechas `DD-MM-AAAA`; montos enteros sin separador
de miles. Nombre de archivo: `carga_Z_compensa_<ddmmyyyy>_<ddmmyyyy>.csv`.

## Decisiones (30-11-2026)

1. **Encabezado de 93 columnas** = `PKG_F8_CARGA_MASIVA_Z.c_encabezado`
   (`FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO_CARGA`
   + 84 conceptos), **sin** columnas `TIPO` ni `NRO_Y`. El Gherkin que menciona
   "TIPO Z / NRO_Y vacía" es copy-paste del template Y/Z de FCDVT-259/287 y se
   descarta: el criterio 3 exige que el CSV se recargue, y la carga de Chile
   rechaza cualquier encabezado distinto.
2. **Solo Z**: `fn_lineas` devuelve únicamente `vta_tiporeg = 'F8'`; no hay Y ni
   "Z armada" (a diferencia de FACO/SFCL).
3. **Montos truncados** a entero (la plantilla solo acepta `^-?[0-9]{1,15}$`).
4. **Reutiliza `Form176`** con una rama CHI (mismo formulario de FCDVT-259/287):
   `mHabilitado` incluye CHI, `PaqueteExportaYZ()` devuelve
   `PKG_F8_EXPORTA_MASIVA_Z` para CHI, y los textos se adaptan a "Z".
5. **Menú**: submenú `EXPZ` en el **botón Z** (`Button16`, 4.º ítem desde el
   01-12), permiso **463** (el 462 ya lo usa `INGZMA` de FCDVT-1), tablas
   `VTA_MENU` / `VTA_RELPERMEN` sin prefijo. El 01-12 se agregó un **primer**
   ítem `INGZ` "Ingreso de Cierres Z" → `Form19`, reutilizando el permiso 16 del
   botón Z (sin permiso nuevo): `ZLV`/`INGZMA`/`EXPZ` quedaron en 2/3/4.
6. **Nombre de archivo** `carga_Z_compensa_…` (simétrico con el
   `carga_Y_compensa_…` de FACO/SFCL; en Chile tampoco existe la compensación DI).

## Artefactos

### Base — `sql/FCDVT-285-exporta-z-chi/`

| Paso | Archivo | Qué es |
|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: 463 libre, perfiles del 462, packages VALID, 93 columnas, columnas existentes, `VTA_LOCALES.vta_grupo`, Z recientes |
| — | `INSTALAR.sql` | `02`+`03` con `whenever sqlerror exit failure rollback` |
| 2 | `02_pkg_f8_exporta_masiva_z_spec.sql` | `PKG_F8_EXPORTA_MASIVA_Z` (spec) |
| 3 | `03_pkg_f8_exporta_masiva_z_body.sql` | Cuerpo: `fn_encabezado`, `fn_lineas` (solo Z) |
| 4 | `04_grants_sinonimos.sql` | Grant + sinónimo (si el exe usa otro usuario) |
| 5 | `05_pruebas.sql` | Solo lectura: encabezado, filtros, ORA-20004, formato de líneas |
| 1 | `01_menu_exporta_z.sql` | Permiso 463 en `VTA_MENU`/`VTA_RELPERMEN`. **Solo junto con el exe nuevo** |
| — | `99_rollback.sql` | Por partes: A quita el 463, B quita el package |
| — | `00_LEEME.md` | Índice y orden de ejecución |
| — | `pruebas/` | Sesión de prueba punta a punta (exportar + recargar) |

Dependencia: `PKG_F8_CARGA_MASIVA_Z.c_encabezado` (93 columnas) y
`PKG_F8_GRABA_MASIVA_Z` de `sql/FCDVT-1-carga-masiva-z-chi/`, instalados y VALID.

### Exe — `FTEPROD/`

- `Form176.frm`: `mHabilitado = (FACO Or SFCL Or CHI Or "")`, helper `EsSoloZ()`,
  `PaqueteExportaYZ()` que elige `PKG_F8_EXPORTA_MASIVA_Z` (CHI) además de
  `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (FACO) / `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (SFCL);
  conteo, mensajes, diálogo y nombre de archivo adaptados a "solo Z". Respaldo
  `Form176.frm.bak_FCDVT-285`.
- `MDIForm1.frm`: `Button16` gana `ButtonMenu4 "EXPZ"` (antes 3), rama `ElseIf
  ((CHI Or "") And numero = 463)` y `Case "EXPZ"` → Form176. Respaldo
  `MDIForm1.frm.bak_FCDVT-285`.
- `MDIForm1.frm` (01-12-2026): `Button16` gana además un **primer** `ButtonMenu`
  `INGZ` "Ingreso de Cierres Z" → `Form19` (el ingreso de cierre de terminal Z).
  `NumButtonMenus` pasa a 4 y `ZLV`/`INGZMA`/`EXPZ` se desplazan a 2/3/4. En
  `SubBuscarOpcionMenu`, rama `If (Flg_Pais$ = "CHI" Or Flg_Pais$ = "") And valor`
  dentro del `If numero = 16` del `Else` común: dropdown + `ButtonMenus(1).Visible`;
  `Case "INGZ"` abre Form19 (solo CHI) y refresca la F8. **Sin permiso ni script
  nuevo**: usa el permiso 16 del botón Z. Respaldo
  `MDIForm1.frm.bak_FCDVT-285_ingz`.
- `Form174.frm` (10-12-2026, reclamo "falta una columna"): la plantilla de
  **Exportar Excel** de Chile tiene las 93 columnas correctas (calzan una a una
  con `Req-FCDVT-285-exporta-z-chi/Homologacion_Pantalla_Z_vs_Excel_Carga_CHI.xlsx`),
  pero se armaba con la lógica de FACO (2 columnas más: `NRO_Y` y `TIPO`), así que
  los comentarios de los encabezados quedaban corridos, `HORA` (D) tenía validación
  de entero y las instrucciones hablaban de TIPO/NRO_Y. Se corrigió solo la rama
  CHI de `Command2_Click` (y `GlosaPaintZ`, `GlosaColumnaZ`, `EjemploCHI`).
  Detalle en `Req-FCDVT-285-exporta-z-chi/REVISION_COLUMNA_FALTANTE_Z_CHI.md` §6. Respaldo
  `Form174.frm.bak_FCDVT-285`.
- `recaudacion.vbp`: sin cambios (`Form=Form176.frm` ya está).
- `Cambios\`: `archivos\` (Form176 y MDIForm1 sincronizados con el fuente vivo),
  `diffs\` y `MANIFIESTO.md5` regenerados; `README.md` actualizado.

## Diseño del package (detalle en `sql/FCDVT-285-exporta-z-chi/00_LEEME.md`)

`fn_lineas(local, terminal, ini, fin, grupo)` arma el SELECT dinámicamente desde
`c_encabezado`: identificación inversa de `pr_ins_libvta`/`pr_ins_zzz`, montos
`to_char(trunc(nvl(col,0)),'FM…')`, join `z.rec_techkey(+) = l.vta_techkey`,
filtro `vta_tiporeg = 'F8' and vta_estado='A'`. Una columna inexistente →
**ORA-20006**; fechas sin dato → **ORA-20005**; fin < inicio → **ORA-20004**.

## Pendientes

- Sin VB6 en esta máquina: los `.frm` se entregan **sin compilar**; no se ejecutó DDL/DML.
- El permiso 463 de Chile se instala **junto con el exe nuevo** (con el exe
  anterior corta la carga de los permisos siguientes).
- Verificar en `00_prechecks.sql` §6 que `VTA_LOCALES` tiene `vta_grupo` (filtro
  de grupo con local 0).
- Regresión FACO/SFCL: sus packages (`PKG_F8_EXPORTA_MASIVA_YZ_FACO` /
  `_YZ_SFCL`) no se tocan.
- Confirmar en la base (R7a de `Req-FCDVT-285-exporta-z-chi/consultas_columna_faltante_Z_CHI.sql`)
  que el `fn_encabezado` **instalado** devuelve las mismas 93 columnas del script.
- Probar la plantilla corregida de `Form174` con un usuario CHI (README de
  `Cambios`, §2.4) y la de FACO/SFCL como regresión.

## Historial

- **30-11-2026**: análisis de la HU, decisiones, scripts `sql/FCDVT-285-exporta-z-chi/`,
  `Form176.frm` y `MDIForm1.frm` para CHI, y sincronización de `Cambios\`.
- **30-11-2026 (corrección)**: `Form176.LeeTerminales` normaliza
  `Flg_Pais$ = "CHI"` → `""` para leer `VTA_TERMINALES` sin prefijo (antes con
  `"CHI"` quedaba `vta_CHIterminales` y el combo de terminales caía en "0").
  Comentario del encabezado del form corregido (botón Z ▸ EXPZ, permiso 463).
- **01-12-2026**: se agrega en `MDIForm1.frm` el primer ítem `INGZ`
  "Ingreso de Cierres Z" del botón Z (abre `Form19` en Chile), reutilizando el
  permiso 16 (sin script nuevo); `ZLV`/`INGZMA`/`EXPZ` se desplazan a
  `ButtonMenus` 2/3/4. Respaldo `MDIForm1.frm.bak_FCDVT-285_ingz`. Sin SQL
  nuevo: `sql/FCDVT-285-exporta-z-chi/` no cambia (el ítem no requiere permiso).
- **10-12-2026**: reclamo "falta una columna" en la plantilla de carga de Chile.
  Encabezado = homologación del negocio (93 columnas, 0 diferencias). Se corrige
  la plantilla de Exportar Excel de `Form174` (rama CHI: glosas, HORA, enteros,
  instrucciones y ejemplo). Respaldo `Form174.frm.bak_FCDVT-285`; `Cambios\`
  sincronizado.
- **21-12-2026**: se corrigen los textos de FCDVT-285 al encabezado vigente de
  FCDVT-1 v2.2 (93 columnas = 9 identificación + 84 conceptos; antes decían 101/92):
  `00_LEEME.md`, `00_prechecks.sql`, `02_..._spec.sql`, `03_..._body.sql`,
  `05_pruebas.sql` (incluido el `decode(..., 93, 0, 1)`), `INSTALAR.sql`,
  `pruebas/LEEME.md`, `pruebas/p0_verifica_datos.sql` y este README. Sin cambios
  de lógica; `MANIFIESTO_FCDVT-285.md5` regenerado.
