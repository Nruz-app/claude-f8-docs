# FCDVT-27 — Cambios en VB6 (AS-BUILT)

Único archivo: `FTEPROD/Form159.frm`. Comparte archivo con FCDVT-32 (ver `Req-FCDVT-32-cambia-fecha-contable-faco/07_PLAN_FORMULARIOS_VB6.md`).

## 1. Bloques

| # | Marca | Procedimiento | Línea | Cambio |
|---|---|---|---|---|
| 1 | 01-12 | `btnActFecha_Click` | `:571-576` | Perfil 9 o -14; si no, "Acceso denegado" |
| 2 | 01-12 | `btnActFecha_Click` | `:605-609` | Columna del check según estado (21 / 19) |
| 3 | 01-12 | `btnActFecha_Click` | `:611-632` | Solo `COMPENSA`, fecha `yyyymmdd`, `cambiarFechaContableNueva`; en POR ENVIAR refresca col 10 |
| 4 | **02-12** | `btnActFecha_Click` | `:633-640` | Restaura: Chile, no `COMPENSA`, CON ERROR EN SAP → `cambiarFechaContable(Guid, operacion, yyyymmdd, paquete)` como en producción |
| 5 | 01-12 | `btnActFecha_Click` | `:670-674` | No re-buscar en POR ENVIAR |
| 6 | 01-12 | `btnEnviar_Click` | `:734-738` | `COMPENSA` + POR ENVIAR → `fechCont = obtenerFechaContable(paquete, fechCont)` |
| 7 | 01-12 | `cmbEstado_Click` | `:851-866`, `:888-903` | Visibilidad en POR ENVIAR y CON ERROR EN SAP, perfiles 9 / -14 |
| 8 | 01-12 | funciones | `:2624-2692` | `cambiarFechaContableNueva`, `obtenerFechaContable` |
| 9 | 01-12 | diseñador | `btnActFecha` | Tooltip "Actualiza Fecha Contable (POR ENVIAR o Error SAP)" |

La función de producción `cambiarFechaContable` (`:2592`) no se modificó.

## 2. Respaldos y `Cambios/`

| Archivo | md5 | Qué es |
|---|---|---|
| `docs/Cambios/PROD/Form159.frm` | `2085ea41…` | Producción |
| `FTEPROD/Form159.frm.bak_FCDVT-27_pkg` | `65dd8522…` | Intermedio 01-12 17:00 (diseño de 3 parámetros, sin tabla) |
| `FTEPROD/Form159.frm.bak_FCDVT-32` | `d6de7c53…` | FCDVT-27 del 01-12, antes de la revisión y de FCDVT-32 |
| `FTEPROD/Form159.frm` = `docs/Cambios/archivos/Form159.frm` | `56cf34a6…` | Actual |

`docs/Cambios/README.md` §2.8 documenta los dos tickets.

## Cambio del 09-12-2026: fecha dentro del mes y distinta de la venta

Marcas `xintec-nruz 09-12-2026 FCDVT-27/FCDVT-32`. Solo exe.

| Archivo | Bloque | Cambio |
|---|---|---|
| `Form177.frm` | `Form_Load`, `CmdAceptar_Click`, `FechaServidorMes` | `mSoloMes = (Form159.cmbEstado = "POR ENVIAR")`; si no, `Date - 1` sin límites como antes. En POR ENVIAR, `MinDate`/`MaxDate` = mes actual (servidor); valor por defecto dentro del rango; Aceptar revalida |
| `Form159.frm` | `btnActFecha_Click` | solo en POR ENVIAR, tras el modal llama a `validaFechaContableNueva(CDate(Txtfechacontable))`; si falla limpia la fecha y sale |
| `Form159.frm` | `validaFechaContableNueva` (nueva) | rango del mes y comparación con la col 9 de las filas que el bucle procesaría (marcadas en col 19, no `ENVIADO`; en Chile solo `COMPENSA`) |
| `recaudacion.vbp` | — | `Form=Form177.frm` |

`Form177` venía del commit del 09-12 de `docs/` (sin estar en `FTEPROD/` ni en el `.vbp`). Antes de traerlo se respaldó `FTEPROD/Form159.frm` en `Form159.frm.bak_FCDVT-27_mes`.
