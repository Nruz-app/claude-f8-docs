# FCDVT-27 — Alcance y reglas de negocio

Fuentes: `FCDVT-27.doc` (Jira, actualizado el 04-12-2026), capturas y decisiones del usuario (01-12-2026, 02-12-2026 y 09-12-2026).

---

## 1. Alcance

**Dentro:**
- Falabella Chile (`Flg_Pais$ = ""`), pantalla Envío Contable (`Form159`).
- **Compensaciones** (`a_operacion = 'COMPENSA'`), estados **POR ENVIAR** y **CON ERROR EN SAP**.
- Restricción a perfiles autorizados (HU-08.2).

**Fuera (por decisión):**
- HU-08.3 período contable cerrado: el período cerrado no está definido con negocio.
- HU-08.4 auditoría: se acordó no crear log.
- Recaudación (`REC.`) en POR ENVIAR. En CON ERROR EN SAP se mantiene el comportamiento de producción (ver D-08).
- Otros países (Colombia es FCDVT-32).

## 2. Criterios de aceptación (Jira)

| # | Escenario | Cómo se cumple |
|---|---|---|
| CA-1 | Compensaciones POR ENVIAR seleccionadas → actualizar y confirmar → quedan con la nueva fecha y se informa la cantidad | Override por paquete en `VTA_CAMBIO_FECHA_CONTABLE`, aviso "Se actualizaron N Registros" |
| CA-2 | Registros ENVIADO → no se permite | El botón solo aparece en POR ENVIAR y CON ERROR EN SAP; el bucle excluye `ENVIADO` |
| CA-3 | Fecha de un período cerrado → se rechaza | **No implementado** (D-04) |
| CA-5 | Al actualizar la fecha (**solo POR ENVIAR**) → solo una fecha dentro del mes actual, hasta fin de mes, y distinta de la fecha de venta | `Form177` limita el calendario al mes actual (fecha del servidor); `validaFechaContableNueva` revisa el rango y que ninguna fila a actualizar tenga "Fech Ven." (`D_FECHA_VENTA`) igual a la fecha elegida; si alguna coincide no se actualiza ninguna (09-12-2026) |
| CA-4 | Registros con fecha actualizada → se envían → SAP recibe la fecha actualizada | `btnEnviar_Click` reemplaza la fecha con el override antes de `PRC_INS_SAP_ENVIADOS`; SAP lee `D_FECHA_CONTABLE` (`02` §4) |

## 3. Reglas

| ID | Regla |
|---|---|
| R-01 | Perfiles `PERFIL_USER_ADM` (9) y `PERFIL_USER_CTRCAJACENTRAL` (-14): ven el botón y pueden usarlo; el resto recibe "Acceso denegado" |
| R-02 | Solo filas **marcadas** (col 19 en POR ENVIAR, col 21 en CON ERROR) |
| R-03 | Solo `operacion = "COMPENSA"` para el package nuevo |
| R-04 | La corrección es por paquete (`a_numero_paquete`) |
| R-05 | En POR ENVIAR no se re-busca después de actualizar |
| R-06 | En CON ERROR EN SAP, las operaciones no `COMPENSA` siguen el camino de producción (`PRC_UPDATE_F8_FECHA_CONTABLE`) |
| R-07 | Solo en POR ENVIAR: la fecha nueva debe estar dentro del mes actual: del día 1 al último día del mes, según la fecha del servidor (09-12-2026) |
| R-08 | Solo en POR ENVIAR: la fecha nueva debe ser distinta de la fecha de venta ("Fech Ven.", `D_FECHA_VENTA`) de **cada** fila que se va a actualizar; si una coincide se avisa con los paquetes y no se actualiza ninguna (09-12-2026) |

## 4. Decisiones

| ID | Decisión | Estado | Cuándo |
|---|---|---|---|
| D-01 | Estados POR ENVIAR + CON ERROR EN SAP | Cerrada | 01-12 |
| D-02 | Solo filas marcadas (la HU-08.1 dice "todo el envío filtrado") | Cerrada | 01-12 |
| D-03 | Perfiles 9 y -14 en duro | Cerrada | 01-12 |
| D-04 | HU-08.3 período cerrado: no se implementa | Cerrada (pendiente de negocio) | 01-12 |
| D-05 | HU-08.4 auditoría: no se crea log | Cerrada | 01-12 |
| D-06 | Solo compensaciones | Cerrada | 01-12 |
| D-07 | Package y tabla nuevos; no tocar `PKG_FR_F8_INT_SAP` | Cerrada | 01-12 |
| D-08 | Restaurar operaciones no `COMPENSA` en CON ERROR EN SAP como en producción | Cerrada | 02-12 |
| D-10 | R-07/R-08: "mes actual" = día 1 a fin de mes (fecha del servidor); si una fila coincide con su fecha de venta se bloquea todo el lote; se valida solo en el exe (los packages no reciben la fecha de venta). **Solo POR ENVIAR**: CON ERROR EN SAP sigue como siempre (usuario, 09-12) | Cerrada | 09-12 |
| D-09 | No corregir el error oculto de `obtenerFechaContable` ni el contador que suma aunque falle | Cerrada | 02-12 |
