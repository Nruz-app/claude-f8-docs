# FCDVT-32 · HU-09 · Cambiar fecha contable previo al envío (Falabella CO)

Historia: contabilidad de tesorería de Falabella Colombia quiere **corregir la fecha de los registros antes de enviarlos a SAP**, para que SAP no rechace en el cierre de mes lo que se envía el día 2 con fecha del mes anterior.

- Ticket padre: `FSCC-13183` ([SCCFIN] Mejoras Legado F8 y Control de Ventas). Gemelo de **FCDVT-27** (HU-08, Chile): misma pantalla y mismo mecanismo, con las diferencias de Colombia.
- Subtareas: FCDVT-33 (HU-09.1 habilitar el cambio de fecha para Colombia), FCDVT-34 (HU-09.2 cambiar la fecha del envío), FCDVT-35 (HU-09.3 reenviar a SAP los registros con error de Colombia). FCDVT-36 está marcada "ELIMINAR".
- Pantalla: Envío Contable (`Form159`), con el modal `FrmFechaContable`. Fuente: `Requerimiento-FCDVT-32/FCDVT-32.doc` y capturas (operación 22-Recaudaciones, POR ENVIAR, columna "Fech Envío").

Análisis completo (alcance, AS-IS con líneas, diseño, pruebas, riesgos, handoff y consultas de verificación): `Requerimiento-FCDVT-32/` (README + 01…11).

## Estado (02-12-2026)

- Exe: `FTEPROD/Form159.frm` implementado, **sin compilar**. Replicado en `Cambios/` (§2.8).
- Base: `sql/FCDVT-32/` escrito y con `sql-lint` sin errores, **sin ejecutar**: tabla `VTA_FACOCAMBIO_FECHA_CONTABLE` y package `PKG_F8_CAMBIA_FEC_CONT_FACO`.
- No se implementa la validación de período cerrado que aparece en el BPMN (igual que HU-08.3 en Chile).

## Decisiones (usuario, 02-12-2026)

| Punto | Decisión |
|---|---|
| Fechas | Chile: fecha contable. **Colombia: fecha contable y fecha de envío**. En la operación 22 (`RC.`): "Fech Con." = `N_IDPAREO` (`yyyymmdd`) y "Fech Envío" = `D_FECHA_CONTABLE`, las dos con la fecha elegida. En las demás operaciones, "Fech Con." = `D_FECHA_CONTABLE` (su `N_IDPAREO` es 0 y no es una fecha) |
| Operaciones | **Todas** las de Colombia |
| Estados | `POR ENVIAR` y `CON ERROR EN SAP` |
| Reenvío (HU-09.3) | Se habilita marcar y reenviar la operación 22 en `CON ERROR EN SAP` (antes bloqueado solo para la 22) |
| Perfiles | Los mismos de Chile: `PERFIL_USER_ADM` (9) y `PERFIL_USER_CTRCAJACENTRAL` (-14); desde el 03-12-2026 también `PERFIL_USER_DIEZ` (10) |
| Objetos de base | Propios de FACO (patrón por país); no se reutilizan los de FCDVT-27 |
| Fecha de venta (09-12-2026, captura actualizada) | **Colombia, solo POR ENVIAR**: además de "Fech Con." se edita **"Fech Ven."** (`D_FECHA_VENTA`). Modal con dos calendarios y una casilla por fecha (se puede cambiar una o las dos). Mes actual solo para la contable; venta hasta hoy; la contable final distinta de la venta final de cada fila. En la 22 se agrega la venta y se mantiene lo anterior ("Fech Con." + "Fech Envío"). CON ERROR EN SAP y Chile sin cambios |
| Fecha permitida | Dentro del mes actual (día 1 a fin de mes, fecha del servidor) y distinta de la fecha de venta de cada fila a actualizar; si una coincide no se actualiza ninguna. **Solo POR ENVIAR**; CON ERROR EN SAP sigue como siempre (09-12-2026, Jira 04-12) |

## Por qué así (verificado en el clon, `PKG_FACO_F8_INT_SAP` desa)

- `PRC_INS_SEL_DOC_CONTAB7` arma la grilla en `VTA_ENVIOCONTAB_FACO`, que es temporal (`FNC_BORRA_BUSQUEDA`). En la 22, `D_FECHA_CONTABLE = SYSDATE` y `N_IDPAREO = fecha del depósito`. En las compensaciones, `D_FECHA_CONTABLE` = fecha del movimiento. `A_ID_GUID` es `sys_guid()`.
- Los paquetes son estables: `REC-<fvta>-<fdep>-<sobre>-<local>-<BP>` (22) y `COM-<tipomov>-<fecha>-<local>…`. Por eso la corrección de POR ENVIAR se guarda por paquete y `Form159` la aplica al enviar (`PRC_INS_SAP_ENVIADOS` recibe la fecha y el idpareo corregidos).
- `CON ERROR EN SAP` sale de `SAP_ENVIADOS_FACO`: se actualiza ahí. El reenvío ya existía (`PRC_UPDATE_F8` → `POR ENVIAR A SAP`), pero el exe lo bloqueaba para la 22 en cuatro lugares: `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick`.
- El package se llama `PKG_F8_CAMBIA_FEC_CONT_FACO` porque `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` pasa de 30 caracteres (Oracle 10.2).

## Cambios en el exe

`FTEPROD/Form159.frm`, marcas `xintec-nruz 02-12-2026 FCDVT-32` (detalle en `Cambios/README.md` §2.8):

| Bloque | Dónde | Cambio |
|---|---|---|
| Visibilidad | `cmbEstado_Click` | Rama `ElseIf FACO` nueva (con operación) y bloque FACO en la rama sin operación |
| Actualizar | `btnActFecha_Click` | Rama FACO, todas las operaciones; cuenta solo los éxitos; en POR ENVIAR refresca col 10 y, en `RC.`, col 4 |
| Override al enviar | `btnEnviar_Click` | Solo filas marcadas que se envían; reemplaza `fechCont` y, en `RC.`, `pareo` |
| Reenvío de la 22 | `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click`, `Grid1_DblClick` | En FACO no se bloquea la 22 en CON ERROR EN SAP |
| Fecha permitida (09-12-2026, solo POR ENVIAR) | `Form177` (modal) y `btnActFecha_Click` → `validaFechaContableNueva` | en POR ENVIAR el calendario solo deja el mes actual (servidor); antes de confirmar, si alguna fila a actualizar tiene "Fech Ven." (`D_FECHA_VENTA`) igual a la fecha elegida avisa con los paquetes y no actualiza ninguna |
| Fecha de venta (09-12-2026, Colombia POR ENVIAR) | `Form177` (casillas `chkContable`/`chkVenta`, calendario `DTPfechaventa`), `Form159` (`FechaVentaNueva`, `validaFechasFaco`, `cambiarFechasFaco`, `obtenerFechaVentaFaco`, `btnEnviar_Click`) | Se elige contable y/o venta; se graba por paquete con `prc_cambia_fechas`; al enviar, la venta corregida reemplaza `fechaVen` |
| Funciones nuevas | `cambiarFechaContableFaco`, `obtenerFechaContableFaco` | Llaman al package FACO; la segunda **muestra** el error si falla (no lo oculta, a diferencia de Chile) |

En la misma tarea se restauró en Chile el comportamiento de producción para las operaciones que no son `COMPENSA` en `CON ERROR EN SAP` (ver `README_FCDVT-27.md`).

**Respaldos:** el original de producción es `Cambios/PROD/Form159.frm` (md5 `2085ea41…`). `FTEPROD/Form159.frm.bak_FCDVT-32` (md5 `d6de7c53…`) es el estado con solo FCDVT-27, antes de este cambio.

## Base de datos

`sql/FCDVT-32/` (índice en `00_LEEME.md`): `00_prechecks` → `INSTALAR.sql` (01 tabla, 02 spec, 03 body) → `04_grants_sinonimos` aparte (grant como dueño y **sinónimo** como DBA para el usuario del exe, en test `UINTRANETTS`; sin el sinónimo el exe falla con PLS-00201) → `05_pruebas`. Rollback por partes en `99_rollback.sql`. Es independiente de `sql/FCDVT-27/`, pero el exe necesita los dos paquetes.

## Qué probar (test, después de instalar y compilar)

1. Colombia, perfil ADM, operación 22, `POR ENVIAR`: marcar filas, "Actualiza Fecha" → avisa la cantidad y la grilla muestra la fecha nueva en "Fech Con." y "Fech Envío". Enviar → `05_pruebas.sql` Q4 con `OK = S`.
2. Colombia, una compensación (p. ej. 8-Diferencia no Imputable), `POR ENVIAR`: solo cambia "Fech Con." (`D_FECHA_CONTABLE`).
3. Colombia, operación 22, `CON ERROR EN SAP` (Q5 da candidatos): se pueden marcar filas, "Actualiza Fecha" cambia `SAP_ENVIADOS_FACO`, Enviar habilitado → el registro pasa a `POR ENVIAR A SAP` con la fecha nueva.
4. Un perfil sin permiso no ve el botón. Perú y Tottus siguen igual (la 22 en CON ERROR sigue bloqueada en Perú).
5. Chile: repetir lo de FCDVT-27 y la regresión restaurada.

## Límites

- La corrección es **por paquete**: todas las filas del paquete que se envíen toman la fecha corregida.
- Volver a `Buscar` en POR ENVIAR muestra la fecha recalculada aunque el override siga guardado y se aplique al enviar. "Actualiza Fecha" no re-busca en POR ENVIAR.
- La tabla de overrides no se limpia sola (Q3/Q4 de `05_pruebas.sql` sirven para purgar a mano).
- En la 22, el `N_IDPAREO` corregido no cambia el número de paquete (que incluye la fecha del depósito original). La exclusión de lo ya enviado es por paquete, así que no se duplica.
- En CON ERROR EN SAP, "Actualiza Fecha" vuelve a buscar con el filtro de la pantalla. Con tipo de fecha "Fecha Contable", la 22 se filtra por `N_IDPAREO`: si la fecha nueva queda fuera del rango, la fila desaparece de la grilla y sigue CON ERROR EN SAP hasta reenviarla (hay que ampliar el rango para verla y pulsar Enviar).
- Si el registro ya no está CON ERROR EN SAP al actualizar (otro usuario lo reenvió), el package da ORA-20001 y no se cuenta como actualizado.
- La 22 se reconoce en `SAP_ENVIADOS_FACO` por `a_operacion` `RC.`/`REC.` o movimiento `ECH`.
- Sin validación de período cerrado ni log de auditoría.

## Historial

- 02-12-2026: análisis (revisión de FCDVT-27, clon de `PKG_FACO_F8_INT_SAP`), decisiones del usuario, implementación en `Form159.frm`, scripts `sql/FCDVT-32/` y sincronización de `Cambios/`.
- 02-12-2026 (2): revisión con `f8-revisor`. Se agregan el sinónimo del usuario del exe en `04` (y su `DROP` en `99`), también en FCDVT-27; `REC.`/`ECH` para reconocer la 22; ORA-20001 si el `UPDATE` de CON ERROR EN SAP no encuentra el registro; y se documenta el límite del filtro al re-buscar.
- 03-12-2026: se autoriza también el perfil `PERFIL_USER_DIEZ` (10) en `Form159` (visibilidad en `cmbEstado_Click` y guard de `btnActFecha_Click`), en Colombia y en Chile. Sin cambios en la base. Detalle en `Cambios/README.md` §2.8.
- 03-12-2026 (2): `btnBuscar_Click` llama a `cmbEstado_Click` al terminar la búsqueda y recalcula la visibilidad de `btnActFecha` (antes solo cambiaba al tocar el combo Estado). Aplica a Chile y a Colombia. Sin cambios en la base.
- 09-12-2026: criterio nuevo de Jira (04-12): la fecha debe estar **dentro del mes actual** (día 1 a fin de mes, fecha del servidor) y ser **distinta de la fecha de venta** de cada fila a actualizar; si una coincide no se actualiza ninguna. Se trajo a `FTEPROD/` la versión de `Cambios/archivos/` del commit del 09-12 (perfil DIEZ y modal **`Form177`**, que no estaba en `FTEPROD/` ni en el `.vbp`), respaldando la anterior en `FTEPROD/Form159.frm.bak_FCDVT-27_mes`. Cambios: `Form177` (rango del calendario), `Form159.validaFechaContableNueva` y `Form=Form177.frm` en el `.vbp`. Sin cambios en la base. Detalle en `Cambios/README.md` §2.8.
- 09-12-2026 (2): por aclaración del usuario, la regla de fecha (mes actual y distinta de la venta) se aplica **solo en POR ENVIAR**. En CON ERROR EN SAP el botón vuelve a funcionar como siempre: `Form177` deja `Date - 1` sin límites (`mSoloMes`) y `btnActFecha_Click` no llama a `validaFechaContableNueva`. Sin cambios en la base.
- 09-12-2026 (3): la captura del ticket (actualizada hoy) marca **"Fech Ven." y "Fech Con."**. En Colombia, en POR ENVIAR, se pueden editar las dos (decisiones en la tabla). Exe: `Form177` (segundo calendario) y `Form159` (marcas `xintec-nruz 09-12-2026 FCDVT-32`; respaldos `*.bak_FCDVT-32_venta`). Base: `sql/FCDVT-32/01b_alter_fecha_venta.sql` (`D_FECHA_VENTA`, `D_FECHA_CONTABLE` acepta NULL), `prc_cambia_fechas` y `fnc_get_fecha_venta` en `02`/`03`; para test, `ACTUALIZAR_FECHA_VENTA.sql`. **Sin ejecutar ni compilar.** Detalle en `Cambios/README.md` §2.8.
- 09-12-2026 (4): revisión con `f8-revisor` y correcciones (respaldo `Form159.frm.bak_FCDVT-32_rev`). (1) La regla contable ≠ venta usa también las correcciones ya guardadas del paquete, y `prc_cambia_fechas` lo controla en la base (ORA-20003). (2) Si falla la lectura de una corrección al enviar, esa fila no se envía y se avisa al final; reemplaza D-07. (3) Se limpia la fecha contable antes de abrir el modal (caso de cerrar con la X). (4) La versión del 02-12 del package queda en `sql/FCDVT-32/version_20261202/` para el rollback parcial. (5) Se actualizó `00_LEEME.md`. Detalle en `Cambios/README.md` §2.8.
- 10-12-2026: disposición del modal `Form177`: cliente **4140 × 1275** en Chile y **4140 × 1815** en Colombia (dos calendarios), márgenes simétricos de 240, etiqueta/casillas y calendario centrados entre sí y botones iguales de 1455 en `Top 720`/`1260` (`Me.Height + 540`, antes +480). El `.frm` de `FTEPROD/` había quedado agrandado a 4890 × 2040 con las coordenadas viejas. Solo diseño; sin cambios en la base, en `Form159` ni en la lógica de fechas. Respaldo `FTEPROD/Form177.frm.bak_FCDVT-27_disposicion`; los respaldos `*.bak_FCDVT-32_venta` citados el 09-12 no estaban en el disco. Sin compilar. Detalle en `Cambios/README.md` §2.8.
