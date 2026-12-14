# FCDVT-32 — Alcance y reglas de negocio

Fuentes: `FCDVT-32.doc` (Jira, actualizado el 04-12-2026), capturas del ticket y respuestas del usuario del 02-12-2026, del 09-12-2026 y del 11-12-2026.

---

## 1. Alcance

**Dentro:**
- Falabella Colombia (`Flg_Pais$ = "FACO"`), pantalla Envío Contable (`Form159`).
- **Todas las operaciones** del combo de Colombia (22-Recaudaciones y las compensaciones 1, 3, 8, 601, 650…671, 99).
- Estado **POR ENVIAR** (antes del primer envío). Desde el 14-12-2026 (D-11), **CON ERROR EN SAP queda fuera**: funciona como en producción.
- ~~Reenvío a SAP de los registros con error de la operación 22 (HU-09.3)~~: revocado el 14-12-2026 (D-11).

**Fuera:**
- Otros países (Chile es FCDVT-27; Tottus, Perú y el resto no cambian).
- Registros ya enviados (`ENVIADO A SAP`, `CON EXITO EN SAP`): no se pueden cambiar.
- Validación de período contable cerrado (aparece en el BPMN; ver §5, D-05).
- Log de auditoría del cambio.
- Modificar `PKG_FACO_F8_INT_SAP` (es del equipo SAP; no está versionado aquí).

## 2. Criterios de aceptación (Jira)

| # | Escenario | Cómo se cumple |
|---|---|---|
| CA-1 | Registros POR ENVIAR → el usuario actualiza la fecha → quedan con la nueva fecha antes del envío | Override por paquete en `VTA_FACOCAMBIO_FECHA_CONTABLE`, aplicado en `btnEnviar_Click` |
| CA-2 | Registros ya enviados → no se permite actualizar | El botón solo se muestra en POR ENVIAR (desde el 14-12-2026, D-11; antes también CON ERROR EN SAP); el bucle excluye `ENVIADO` |
| CA-4 | Al actualizar la fecha (**solo POR ENVIAR**) → la fecha contable dentro del mes actual, hasta fin de mes, y distinta de la fecha de venta | `Form177` limita el calendario de la fecha contable al mes actual (fecha del servidor); `validaFechasFaco` revisa el rango y que ninguna fila a actualizar tenga "Fech Ven." (`D_FECHA_VENTA`) igual a la contable final; si alguna coincide no se actualiza ninguna. En la 22 la fecha de envío es independiente: ayer por defecto y tope hoy (11-12-2026) |
| CA-3 | ~~Registros CON ERROR EN SAP → cambia la fecha y los reenvía~~ | **Revocado el 14-12-2026 (D-11)**: CON ERROR EN SAP funciona como en producción |

## 3. Reglas de negocio (las que usa la implementación)

| ID | Regla | Origen |
|---|---|---|
| R-01 | Solo los perfiles ADM (9) y CTRCAJACENTRAL (-14) ven y usan "Actualiza Fecha" | Igual que FCDVT-27 (decisión del 01-12 para Chile, extendida) |
| R-02 | Solo se procesan las filas **marcadas** (check en col 19 en POR ENVIAR; CON ERROR EN SAP queda como producción desde el 14-12-2026) | Igual que `btnEnviar_Click` |
| R-03 | La fecha contable elegida en el modal (`Form177` desde el 09-12; antes `FrmFechaContable`) se aplica a todas las filas marcadas; desde el 11-12-2026, en la operación 22, la fecha de envío tiene su propio calendario | AS-IS del modal |
| R-04 | Operación 22 (`RC.`): se cambian "Fech Con." (`N_IDPAREO`, `yyyymmdd`) **y** "Fech Envío" (`D_FECHA_CONTABLE`) | Decisión del usuario D-01 |
| R-05 | Demás operaciones: se cambia "Fech Con." (`D_FECHA_CONTABLE`); su `N_IDPAREO` es 0 y no es fecha | Decisión D-01 + clon |
| R-06 | La corrección es por **paquete** (`a_numero_paquete`) | Clave estable (ver `02` §3) |
| R-07 | En POR ENVIAR no se vuelve a buscar después de actualizar (perdería la vista de la corrección) | Igual que FCDVT-27 |
| R-08 | Solo en POR ENVIAR: la fecha contable nueva debe estar dentro del mes actual (día 1 a fin de mes, fecha del servidor). La fecha de envío de la 22 no tiene límite de mes, solo tope hoy | Jira 04-12-2026; 11-12-2026 |
| R-09 | Solo en POR ENVIAR: la fecha contable final debe ser distinta de la fecha de venta ("Fech Ven.", `D_FECHA_VENTA`) de cada fila que se va a actualizar; si una coincide no se actualiza ninguna. La fecha de envío no se compara | Jira 04-12-2026 |
| R-10 | Colombia, solo POR ENVIAR: en la **operación 22** se editan por separado la **fecha contable** (col 4 "Fech Con." = `N_IDPAREO`) y la **fecha de envío** (col 10 "Fech Envío." = `D_FECHA_CONTABLE`), cada una con su casilla; se puede cambiar una sola. La fecha de venta **no se edita**. En las demás operaciones hay un solo calendario (fecha contable → col 10) | Usuario, 11-12-2026 (reemplaza R-10 del 09-12) |

## 4. La ambigüedad del Jira y cómo se resolvió

- La HU-09.2 dice "cambiar la **fecha de venta** del envío", pero la captura resalta la columna **"Fech Envío"** y la historia habla de la fecha con que SAP contabiliza.
- En la grilla de la operación 22 hay dos fechas candidatas: "Fech Con." (col 4 = `N_IDPAREO`, fecha del depósito) y "Fech Envío" (col 10 = `D_FECHA_CONTABLE` = `SYSDATE`). "Fech Ven." (`D_FECHA_VENTA`) es la venta y no es lo que SAP contabiliza.
- Se le preguntó al usuario (02-12-2026). Respuesta: **"para Falabella debe utilizar la fecha contable y para Colombia debe usar la fecha contable y la fecha de envío"**.
- Verificación posterior en el clon (`02` §4): SAP toma la fecha contable de la 22 desde `N_IDPAREO`, y la de las compensaciones desde `D_FECHA_CONTABLE`. Cambiar las dos en la 22 es lo que garantiza que SAP reciba la fecha nueva.

## 5. Decisiones

| ID | Decisión | Estado | Quién / cuándo |
|---|---|---|---|
| D-01 | Fechas: Colombia cambia fecha contable y fecha de envío (R-04, R-05) | Cerrada | Usuario, 02-12-2026 |
| D-02 | Operaciones: **todas** las de Colombia (no solo la 22) | Cerrada | Usuario, 02-12-2026 |
| D-03 | Reenvío de la 22 CON ERROR EN SAP: **habilitarlo** - **revocada el 14-12-2026 por D-11** | Revocada | Usuario, 02-12-2026 |
| D-04 | Perfiles: los mismos de Chile (9 y -14) | **Supuesto** (no se preguntó) | Diseño, 02-12-2026 |
| D-05 | Validación de período cerrado (BPMN) | **Abierta**: no implementada, igual que HU-08.3 de Chile | Pendiente negocio |
| D-06 | Objetos de base propios de FACO (no reutilizar los de Chile) | Cerrada | Diseño (patrón por país), 02-12-2026 |
| D-07 | Si falla la lectura del override al enviar: **mostrar el error** (Chile lo oculta). Desde el 09-12-2026 (revisión), además **no se envía esa fila** y se avisa al final (antes se enviaba con la fecha de la grilla) | Cerrada | Diseño, 02-12-2026; revisión 09-12-2026 |
| D-08 | R-08/R-09: mes actual = día 1 a fin de mes (servidor); una coincidencia bloquea el lote; validación solo en el exe. **Solo POR ENVIAR**: CON ERROR EN SAP sigue como siempre | Cerrada (usuario) | 09-12-2026 |
| D-09 | Colombia edita también la **fecha de venta** ("Fech Ven.") en POR ENVIAR: dos calendarios con casilla; mes actual solo para la contable; venta hasta hoy; contable final ≠ venta final por fila; en la 22 se suma a lo anterior; CON ERROR EN SAP sin cambios - **reemplazada el 11-12-2026 por D-10** | Cerrada (usuario) | 09-12-2026 |
| D-11 | El cambio de fecha (FCDVT-32 y FCDVT-27) aplica **solo en POR ENVIAR**. `CON ERROR EN SAP` funciona como en producción en Colombia (sin botón, la 22 bloqueada) y en Chile (botón para todos, `FrmFechaContable`, `PKG_FR_F8_INT_SAP`). Revoca D-03 y la parte CON ERROR de D-02 y de CA-3 | Cerrada (usuario) | 14-12-2026 |
| D-10 | Se descarta editar la fecha de venta. En la operación 22 se editan la **fecha contable** (`N_IDPAREO`) y la **fecha de envío** (`D_FECHA_CONTABLE`) con dos calendarios independientes; el mes actual aplica solo a la contable y el tope a hoy solo al envío; la contable final ≠ fecha de venta por fila; CON ERROR EN SAP sin cambios | Cerrada (usuario) | 11-12-2026 |
