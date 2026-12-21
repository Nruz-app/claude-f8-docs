# FCDVT-32 — Cambios en VB6 (AS-BUILT)

Archivos: `FTEPROD/Form159.frm` y `FTEPROD/Form177.frm` (modal, en el `.vbp` desde el 09-12). Sin cambios en `.frx`, `MDIForm1.frm` ni `recaudacion.vbp`. Editados a mano preservando CP1252/CRLF.

## 1. Bloques (marca `xintec-nruz 02-12-2026 FCDVT-32`)

| # | Procedimiento | Línea | Cambio |
|---|---|---|---|
| 1 | `btnActFecha_Click` | `:641-664` | Rama `If (Flg_Pais$ = "FACO")`: todas las operaciones; CON ERROR (col 21) o POR ENVIAR (col 19, no `ENVIADO`) → `cambiarFechaContableFaco`; cuenta solo si devuelve `True`; en POR ENVIAR refresca col 10 y, en `RC.`, col 4 |
| 2 | `btnEnviar_Click` | `:755-765` | FACO + POR ENVIAR + fila marcada no `ENVIADO`: `fechOverride = obtenerFechaContableFaco(paquete)`; si no es `Null`, `fechCont = fechOverride` y en `RC.` `pareo = Format(fechOverride, "yyyymmdd")`. Va **antes** de los `Format(..., "dd/MMMM/yyyy")` y de `enviarSap` |
| 3 | `cmbEstado_Click` (con operación) | `:875-883` | `ElseIf (Flg_Pais$ = "FACO")` nuevo en el `If` externo: visibilidad de `btnActFecha` y `btnEnviar.Enabled = True` |
| 4 | `cmbEstado_Click` (sin operación) | `:905-913` | Mismo criterio de visibilidad para FACO |
| 5 | `cmbOpera_Click` | `:1010-1012` | `If (estado = "CON ERROR EN SAP" And Flg_Pais$ <> "FACO")` |
| 6 | `listarAsociacion` | `:1928-1930` | `If (codOpera = 22 And ... And Flg_Pais$ <> "FACO")` |
| 7 | `Grid1_Click` | `:2087-2089` | `... (codOpera <> 22 Or Flg_Pais$ = "FACO")` |
| 8 | `Grid1_DblClick` | `:2296-2298` | Igual que 7 |
| 9 | Funciones nuevas | `:2694-2763` | `cambiarFechaContableFaco` (llama al procedimiento; error → `frmLogOraError`, `False`) y `obtenerFechaContableFaco` (devuelve `Date` o `Null`; error → `frmLogOraError` y `Null`) |

En la misma tarea, con marca `02-12-2026 FCDVT-27` (`:633-640`), se restauró el camino de producción de Chile para operaciones no `COMPENSA` en CON ERROR EN SAP. Ver `Req-FCDVT-27-cambia-fecha-contable-chi/07_PLAN_FORMULARIOS_VB6.md`.

## 2. Reglas cumplidas

- Código anterior comentado con "(antes …)" en la misma marca; marca **antes** de la sentencia, nunca entre líneas continuadas con ` _`.
- Patrón de Recordset de CLAUDE.md §4.5 y `SystemMsg` + `frmLogOraError`.
- Sin `Option Explicit`: `fechOverride` y `fechContable` son Variant implícitas; se revisaron los nombres en todos sus usos (`f8-revisor`, 02-12-2026).

## 3. Respaldos y `Cambios/`

| Archivo | md5 | Qué es |
|---|---|---|
| `docs/Cambios/PROD/Form159.frm` | `2085ea41…` | Producción (rollback) |
| `FTEPROD/Form159.frm.bak_FCDVT-27_pkg` | `65dd8522…` | Intermedio de FCDVT-27 (01-12 17:00) |
| `FTEPROD/Form159.frm.bak_FCDVT-32` | `d6de7c53…` | Solo FCDVT-27, antes de FCDVT-32 |
| `FTEPROD/Form159.frm` = `docs/Cambios/archivos/Form159.frm` | `56cf34a6…` | Actual (FCDVT-27 + FCDVT-32) |

`docs/Cambios/diffs/Form159.frm.diff` (+271 / −16 contra PROD), README §1 fila 6, §2.8 y §3, y `MANIFIESTO.md5` regenerados.

## 4. Pendientes del exe

- Subir `Gversion` (`Módulo1.bas:203`, hoy `"3.4.9"`) y `vta_ultversion` de todos los países (pendiente general del proyecto).
- Compilar `f8a.exe`.

## Cambio del 09-12-2026: fecha dentro del mes y distinta de la venta

Marcas `xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32`. Solo exe.

| Archivo | Bloque | Cambio |
|---|---|---|
| `Form177.frm` | `Form_Load`, `CmdAceptar_Click`, `FechaServidorMes` | `mSoloMes = (Form159.cmbEstado = "POR ENVIAR")`; si no, `Date - 1` sin límites como antes. En POR ENVIAR, `MinDate`/`MaxDate` = mes actual (servidor); valor por defecto dentro del rango; Aceptar revalida |
| `Form159.frm` | `btnActFecha_Click` | solo en POR ENVIAR, tras el modal llama a `validaFechaContableNueva(CDate(Txtfechacontable))`; si falla limpia la fecha y sale |
| `Form159.frm` | `validaFechaContableNueva` (nueva) | rango del mes y comparación con la col 9 de las filas que el bucle procesaría (marcadas en col 19, no `ENVIADO`; en Chile solo `COMPENSA`) |
| `recaudacion.vbp` | — | `Form=Form177.frm` |

`Form177` venía del commit del 09-12 de `docs/` (sin estar en `FTEPROD/` ni en el `.vbp`). Antes de traerlo se respaldó `FTEPROD/Form159.frm` en `Form159.frm.bak_FCDVT-27_mes`.

## Cambio del 09-12-2026 (2): fecha de venta editable en Colombia (POR ENVIAR) - **reemplazado el 11-12-2026**, ver el final

Marcas `xintec-nruz 09-12-2026 FCDVT-32`. Respaldos `FTEPROD/Form159.frm.bak_FCDVT-32_venta` y `FTEPROD/Form177.frm.bak_FCDVT-32_venta`.

| Archivo | Bloque | Cambio |
|---|---|---|
| `Form177.frm` | diseño | controles nuevos `chkContable`, `chkVenta`, `DTPfechaventa` (`Visible = False`, TabIndex 4–6); sin `.frx` |
| `Form177.frm` | `Form_Load` | si `Flg_Pais$ = "FACO"` y POR ENVIAR (`mDosFechas`): muestra las casillas y el segundo calendario (`MaxDate` = hoy servidor), oculta `Label1`, baja los botones y agranda el formulario |
| `Form177.frm` | `CmdAceptar_Click`, `CmdCancelar_Click`, `chkContable_Click`, `chkVenta_Click` | exige al menos una casilla; devuelve `Txtfechacontable` y `FechaVentaNueva` (`""` = no cambia) |
| `Form159.frm` | declaraciones | `Public FechaVentaNueva As String` |
| `Form159.frm` | `btnActFecha_Click` | limpia `FechaVentaNueva`; en FACO POR ENVIAR valida con `validaFechasFaco` y confirma con las dos fechas; graba con `cambiarFechasFaco` y refresca col 9/10/4 |
| `Form159.frm` | `btnEnviar_Click` | `obtenerFechaVentaFaco` reemplaza `fechaVen` si hay corrección |
| `Form159.frm` | funciones nuevas | `cambiarFechasFaco`, `obtenerFechaVentaFaco`, `validaFechasFaco` |

## Cambio del 11-12-2026: fecha contable y fecha de envío en la operación 22

Marcas `xintec-nruz 11-12-2026 FCDVT-32`. Respaldos `FTEPROD/Form159.frm.bak_FCDVT-32_fechaenvio` y `FTEPROD/Form177.frm.bak_FCDVT-32_fechaenvio`. Reemplaza la edición de la fecha de venta del 09-12-2026: la venta no se edita.

| Archivo | Bloque | Cambio |
|---|---|---|
| `Form177.frm` | diseño | `chkVenta`/`DTPfechaventa` pasan a `chkEnvio`/`DTPfechaenvio` (caption "Fecha Envio"); botones a `Top 1260` y cliente +540 solo con dos fechas; sin `.frx` |
| `Form177.frm` | `Form_Load`, `CmdAceptar_Click`, `CmdCancelar_Click`, `chkEnvio_Click` | `mDosFechas = (Flg_Pais$ = "FACO") And Split(Form159.cmbOpera.Text, "-")(0) = "22"`; el envío va con `MaxDate` = hoy y sin `MinDate`; devuelve `Txtfechacontable` y `FechaEnvioNueva`; Cancelar limpia las dos |
| `Form159.frm` | declaraciones | `Public FechaEnvioNueva` (antes `FechaVentaNueva`) |
| `Form159.frm` | `btnActFecha_Click` | limpia las dos fechas y calcula `codOpera` antes del modal; en la 22 valida `validaFechasFaco` con las dos; confirmación con "Fecha Contable (N_IDPAREO)" y "Fecha Envio"; en el bucle `cambiarFechasFaco(paquete, fechEnvio, fechContable)` en la 22 y `(paquete, fechContable, "")` en las demás; refresca col 10 y col 4, nunca col 9 |
| `Form159.frm` | `btnEnviar_Click` | `pareoOverride = obtenerFechaIdPareoFaco(paquete)` reemplaza `pareo` en `RC.` (`fnc_get_fecha_idpareo`); se quita `fechaVen` |
| `Form159.frm` | `cambiarFechasFaco` | llamada a `prc_cambia_fechas` (dos fechas, `NULL` = no se cambia) |
| `Form159.frm` | `obtenerFechaIdPareoFaco` | antes `obtenerFechaVentaFaco`; `fnc_get_fecha_idpareo` |
| `Form159.frm` | `validaFechasFaco` | reescrita: mes actual solo para la contable, tope hoy para el envío y comparación de la contable final con la col 9 |

**Sin compilar.** Detalle en `docs/Cambios/README.md` §2.8 y `README_FCDVT-32.md`.