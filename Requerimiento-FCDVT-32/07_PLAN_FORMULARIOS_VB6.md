# FCDVT-32 — Cambios en VB6 (AS-BUILT)

Único archivo: `FTEPROD/Form159.frm` (en el `.vbp`, `VB_Name = Form159`). Sin cambios en `.frx`, `FrmFechaContable.frm`, `MDIForm1.frm` ni `recaudacion.vbp`. Editado con `f8.py editar --ticket FCDVT-32` (CP1252/CRLF verificado con `f8.py check`).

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

En la misma tarea, con marca `02-12-2026 FCDVT-27` (`:633-640`), se restauró el camino de producción de Chile para operaciones no `COMPENSA` en CON ERROR EN SAP. Ver `Requerimiento-FCDVT-27/07_PLAN_FORMULARIOS_VB6.md`.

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

## Cambio del 09-12-2026 (2): fecha de venta editable en Colombia (POR ENVIAR)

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
