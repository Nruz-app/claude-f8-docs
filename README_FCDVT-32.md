# FCDVT-32 · HU-09 · Cambiar fecha contable previo al envío (Falabella CO)

Historia: contabilidad de tesorería de Falabella Colombia quiere **corregir la fecha de los registros antes de enviarlos a SAP**, para que SAP no rechace en el cierre de mes lo que se envía el día 2 con fecha del mes anterior.

- Ticket padre: `FSCC-13183` ([SCCFIN] Mejoras Legado F8 y Control de Ventas). Gemelo de **FCDVT-27** (HU-08, Chile): misma pantalla y mismo mecanismo, con las diferencias de Colombia.
- Subtareas: FCDVT-33 (HU-09.1 habilitar el cambio de fecha para Colombia), FCDVT-34 (HU-09.2 cambiar la fecha del envío), FCDVT-35 (HU-09.3 reenviar a SAP los registros con error de Colombia). FCDVT-36 está marcada "ELIMINAR".
- Pantalla: Envío Contable (`Form159`), con el modal `Form177` (desde el 09-12-2026; antes `FrmFechaContable`). Fuente: `Req-FCDVT-32-cambia-fecha-contable-faco/FCDVT-32.doc` y capturas (operación 22-Recaudaciones, POR ENVIAR, columnas "Fech Con." y "Fech Envío").

Análisis completo (alcance, AS-IS con líneas, diseño, pruebas, riesgos, handoff y consultas de verificación): `Req-FCDVT-32-cambia-fecha-contable-faco/` (README + 01…11).

## Estado (11-12-2026)

- Exe: `FTEPROD/Form159.frm` y `FTEPROD/Form177.frm` implementados (versión del 11-12-2026: en la operación 22, fecha contable y fecha de envío por separado), **sin compilar**. Replicados en `Cambios/` (§2.8).
- Base: `sql/FCDVT-32-cambia-fecha-contable-faco/` escrito (tabla `VTA_FACOCAMBIO_FECHA_CONTABLE` con `D_FECHA_CONTABLE` y `D_FECHA_IDPAREO`, package `PKG_F8_CAMBIA_FEC_CONT_FACO`), **sin ejecutar**. En test, donde ya está la versión del 09-12, se aplica `ACTUALIZAR_20261211.sql`.
- No se implementa la validación de período cerrado que aparece en el BPMN (igual que HU-08.3 en Chile).

## Decisiones (usuario, 02-12-2026)

| Punto | Decisión |
|---|---|
| Fechas | Chile: fecha contable. **Colombia: fecha contable y fecha de envío**. En la operación 22 (`RC.`): "Fech Con." = `N_IDPAREO` (`yyyymmdd`) y "Fech Envío" = `D_FECHA_CONTABLE`, **independientes** (desde el 11-12-2026 cada una con su calendario). En las demás operaciones, "Fech Con." = `D_FECHA_CONTABLE` (su `N_IDPAREO` es 0 y no es una fecha) |
| Operaciones | **Todas** las de Colombia |
| Estados | **Solo `POR ENVIAR`** (14-12-2026). Hasta el 13-12 también `CON ERROR EN SAP`; ahora ese estado funciona como en producción (en Colombia no hay botón) |
| Reenvío (HU-09.3) | **Revocado el 14-12-2026**: la 22 en `CON ERROR EN SAP` vuelve a estar bloqueada como en producción (del 02-12 al 13-12 se podía marcar y reenviar) |
| Perfiles | Los mismos de Chile: `PERFIL_USER_ADM` (9) y `PERFIL_USER_CTRCAJACENTRAL` (-14); desde el 03-12-2026 también `PERFIL_USER_DIEZ` (10) |
| Objetos de base | Propios de FACO (patrón por país); no se reutilizan los de FCDVT-27 |
| Fecha de venta (09-12-2026, captura actualizada; **reemplazada el 11-12-2026**, ver la fila siguiente) | **Colombia, solo POR ENVIAR**: además de "Fech Con." se edita **"Fech Ven."** (`D_FECHA_VENTA`). Modal con dos calendarios y una casilla por fecha (se puede cambiar una o las dos). Mes actual solo para la contable; venta hasta hoy; la contable final distinta de la venta final de cada fila. En la 22 se agrega la venta y se mantiene lo anterior ("Fech Con." + "Fech Envío"). CON ERROR EN SAP y Chile sin cambios. Desde el 11-12-2026 la venta **no se edita**: en la 22 se editan la fecha contable y la fecha de envío; en las demás operaciones, solo la contable |
| Fecha de envío (11-12-2026) | **Colombia, solo POR ENVIAR, operación 22**: dos calendarios independientes, **Fecha Contable** (col 4 "Fech Con." = `N_IDPAREO`, dentro del mes actual) y **Fecha Envío** (col 10 "Fech Envío." = `D_FECHA_CONTABLE`, ayer por defecto y tope hoy, sin límite de mes). Se puede cambiar una sola. La contable final debe seguir siendo distinta de la fecha de venta; el envío no se compara. En las demás operaciones, un solo calendario (Fecha Contable → col 10). La fecha de venta no se edita |
| Fecha permitida | Dentro del mes actual (día 1 a fin de mes, fecha del servidor) y distinta de la fecha de venta de cada fila a actualizar; si una coincide no se actualiza ninguna. **Solo POR ENVIAR**; CON ERROR EN SAP sigue como siempre (09-12-2026, Jira 04-12) |

## Por qué así (verificado en el clon, `PKG_FACO_F8_INT_SAP` desa)

- `PRC_INS_SEL_DOC_CONTAB7` arma la grilla en `VTA_ENVIOCONTAB_FACO`, que es temporal (`FNC_BORRA_BUSQUEDA`). En la 22, `D_FECHA_CONTABLE = SYSDATE` y `N_IDPAREO = fecha del depósito`. En las compensaciones, `D_FECHA_CONTABLE` = fecha del movimiento. `A_ID_GUID` es `sys_guid()`.
- Los paquetes son estables: `REC-<fvta>-<fdep>-<sobre>-<local>-<BP>` (22) y `COM-<tipomov>-<fecha>-<local>…`. Por eso la corrección de POR ENVIAR se guarda por paquete y `Form159` la aplica al enviar (`PRC_INS_SAP_ENVIADOS` recibe la fecha y el idpareo corregidos).
- (Hasta el 13-12-2026; revocado por D-11) `CON ERROR EN SAP` sale de `SAP_ENVIADOS_FACO`: se actualiza ahí. El reenvío ya existía (`PRC_UPDATE_F8` → `POR ENVIAR A SAP`), pero el exe lo bloqueaba para la 22 en cuatro lugares: `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick`.
- El package se llama `PKG_F8_CAMBIA_FEC_CONT_FACO` porque `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` pasa de 30 caracteres (Oracle 10.2).

## Cambios en el exe

`FTEPROD/Form159.frm`, marcas `xintec-nruz 02-12-2026 FCDVT-32` (detalle en `Cambios/README.md` §2.8):

| Bloque | Dónde | Cambio |
|---|---|---|
| Visibilidad | `cmbEstado_Click` | Rama `ElseIf FACO` nueva (con operación) y bloque FACO en la rama sin operación |
| Actualizar | `btnActFecha_Click` | Rama FACO, todas las operaciones; cuenta solo los éxitos; en POR ENVIAR refresca col 10 y, en `RC.`, col 4 |
| Override al enviar | `btnEnviar_Click` | Solo filas marcadas que se envían; reemplaza `fechCont` y, en `RC.`, `pareo` |
| Reenvío de la 22 | `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click`, `Grid1_DblClick` | ~~En FACO no se bloquea la 22 en CON ERROR EN SAP~~: revertido el 14-12-2026 (D-11), vuelve la condición de producción |
| Fecha permitida (09-12-2026, solo POR ENVIAR; en Colombia ampliada el 11-12-2026), `Form177` y `btnActFecha_Click` → `validaFechasFaco` (antes `validaFechaContableNueva`) | El calendario de la fecha contable solo deja el mes actual (servidor); antes de confirmar, si alguna fila a actualizar tiene "Fech Ven." (`D_FECHA_VENTA`) igual a la contable final avisa con los paquetes y no actualiza ninguna. En la 22 el calendario de la fecha de envío solo tiene tope hoy |
| Fecha de venta (09-12-2026, Colombia POR ENVIAR; **reemplazada el 11-12-2026**) | `Form177` (casillas `chkContable`/`chkVenta`, calendario `DTPfechaventa`), `Form159` (`FechaVentaNueva`, `validaFechasFaco`, `cambiarFechasFaco`, `obtenerFechaVentaFaco`, `btnEnviar_Click`) | Se elige contable y/o venta; se graba por paquete con `prc_cambia_fechas`; al enviar, la venta corregida reemplaza `fechaVen`. Desde el 11-12-2026 la venta no se edita |
| Fecha de envío (11-12-2026, Colombia POR ENVIAR, operación 22) | `Form177` (`chkEnvio` y `DTPfechaenvio`, antes `chkVenta` y `DTPfechaventa`), `Form159` (`FechaEnvioNueva` -antes `FechaVentaNueva`-, `validaFechasFaco` reescrita, `cambiarFechasFaco` y `obtenerFechaIdPareoFaco` nuevas, `btnEnviar_Click`) | `mDosFechas` solo con `Flg_Pais$ = "FACO"` **y** operación 22. `cambiarFechasFaco(paquete, D_FECHA_CONTABLE, D_FECHA_IDPAREO)` → `prc_cambia_fechas`: en la 22 la fecha envío va a `D_FECHA_CONTABLE` y la contable a `D_FECHA_IDPAREO`; en las demás, la contable a `D_FECHA_CONTABLE`. Al enviar, `obtenerFechaIdPareoFaco` → `fnc_get_fecha_idpareo` reemplaza `pareo` en `RC.`; se quita la fecha de venta (`obtenerFechaVentaFaco` se elimina) |
| Funciones nuevas | `cambiarFechaContableFaco`, `obtenerFechaContableFaco` | Llaman al package FACO; la segunda **muestra** el error si falla (no lo oculta, a diferencia de Chile) |

En la misma tarea se restauró en Chile el comportamiento de producción para las operaciones que no son `COMPENSA` en `CON ERROR EN SAP` (ver `README_FCDVT-27.md`).

**Respaldos:** el original de producción es `Cambios/PROD/Form159.frm` (md5 `2085ea41…`). `FTEPROD/Form159.frm.bak_FCDVT-32_fechaenvio` y `FTEPROD/Form177.frm.bak_FCDVT-32_fechaenvio` son el estado con FCDVT-27 y FCDVT-32 del 09-12-2026, antes de este cambio. `Form177` es nuevo (no tiene original de producción).

## Base de datos

`sql/FCDVT-32-cambia-fecha-contable-faco/` (índice en `00_LEEME.md`): `00_prechecks` → `INSTALAR.sql` (01 tabla, 02 spec, 03 body) → `04_grants_sinonimos` aparte (grant como dueño y **sinónimo** como DBA para el usuario del exe, en test `UINTRANETTS`; sin el sinónimo el exe falla con PLS-00201) → `05_pruebas`. En una base con la versión del 09-12-2026 (test) se aplica `ACTUALIZAR_20261211.sql` (01b + 02 + 03): agrega `D_FECHA_IDPAREO`, borra las correcciones de solo fecha de venta y quita `D_FECHA_VENTA`. Rollback por partes en `99_rollback.sql`. Es independiente de `sql/FCDVT-27-cambia-fecha-contable-chi/`, pero el exe necesita los dos paquetes.

## Qué probar (test, después de instalar y compilar)

1. Colombia, perfil ADM, operación 22, `POR ENVIAR`: marcar filas, "Actualiza Fecha" → dos casillas (Fecha Contable y Fecha Envío). Cambiar solo la contable y Enviar → `N_IDPAREO` con la fecha nueva y `D_FECHA_CONTABLE` intacta; cambiar solo la de envío → al revés; las dos → las dos columnas (`05_pruebas.sql` Q4 con `OK = S`).
2. Colombia, una compensación (p. ej. 8-Diferencia no Imputable), `POR ENVIAR`: solo cambia "Fech Con." (`D_FECHA_CONTABLE`).
3. Regresión de `CON ERROR EN SAP` (14-12-2026), igual que producción: en Colombia no aparece "Actualiza Fecha" y en la 22 no se marcan filas con doble clic (la cabecera "Todos" sí las marca, igual que en producción) y Enviar queda desactivado; en Chile el botón aparece para cualquier perfil, abre `FrmFechaContable` y actualiza con `PKG_FR_F8_INT_SAP`.
4. Colombia, `POR ENVIAR`: la fecha contable fuera del mes, la fecha de envío posterior a hoy o una contable igual a la "Fech Ven." de una fila marcada no dejan actualizar y avisan; sin ninguna casilla marcada, el modal pide marcar una.
5. Un perfil sin permiso no ve el botón. Perú y Tottus siguen igual (la 22 en CON ERROR sigue bloqueada en Perú).
6. Chile: repetir lo de FCDVT-27 y la regresión restaurada.

## Límites

- En la 22 se puede cambiar una sola de las dos fechas: la que no se marca conserva lo guardado (`NVL` en el package); no hay forma de "des-corregir" una fecha desde la pantalla.
- La corrección es **por paquete**: todas las filas del paquete que se envíen toman la fecha corregida.
- Volver a `Buscar` en POR ENVIAR muestra la fecha recalculada aunque el override siga guardado y se aplique al enviar. "Actualiza Fecha" no re-busca en POR ENVIAR.
- La tabla de overrides no se limpia sola (Q3/Q4 de `05_pruebas.sql` sirven para purgar a mano).
- En la 22, el `N_IDPAREO` corregido no cambia el número de paquete (que incluye la fecha del depósito original). La exclusión de lo ya enviado es por paquete, así que no se duplica.
- (Hasta el 13-12-2026; desde D-11 CON ERROR EN SAP funciona como producción) En CON ERROR EN SAP, "Actualiza Fecha" vuelve a buscar con el filtro de la pantalla. Con tipo de fecha "Fecha Contable", la 22 se filtra por `N_IDPAREO`: si la fecha nueva queda fuera del rango, la fila desaparece de la grilla y sigue CON ERROR EN SAP hasta reenviarla (hay que ampliar el rango para verla y pulsar Enviar).
- (Hasta el 13-12-2026) Si el registro ya no está CON ERROR EN SAP al actualizar (otro usuario lo reenvió), el package da ORA-20001 y no se cuenta como actualizado.
- La 22 se reconoce en `SAP_ENVIADOS_FACO` por `a_operacion` `RC.`/`REC.` o movimiento `ECH`.
- Sin validación de período cerrado ni log de auditoría.

## Historial

- 02-12-2026: análisis (revisión de FCDVT-27, clon de `PKG_FACO_F8_INT_SAP`), decisiones del usuario, implementación en `Form159.frm`, scripts `sql/FCDVT-32-cambia-fecha-contable-faco/` y sincronización de `Cambios/`.
- 02-12-2026 (2): revisión con `f8-revisor`. Se agregan el sinónimo del usuario del exe en `04` (y su `DROP` en `99`), también en FCDVT-27; `REC.`/`ECH` para reconocer la 22; ORA-20001 si el `UPDATE` de CON ERROR EN SAP no encuentra el registro; y se documenta el límite del filtro al re-buscar.
- 03-12-2026: se autoriza también el perfil `PERFIL_USER_DIEZ` (10) en `Form159` (visibilidad en `cmbEstado_Click` y guard de `btnActFecha_Click`), en Colombia y en Chile. Sin cambios en la base. Detalle en `Cambios/README.md` §2.8.
- 03-12-2026 (2): `btnBuscar_Click` llama a `cmbEstado_Click` al terminar la búsqueda y recalcula la visibilidad de `btnActFecha` (antes solo cambiaba al tocar el combo Estado). Aplica a Chile y a Colombia. Sin cambios en la base.
- 09-12-2026: criterio nuevo de Jira (04-12): la fecha debe estar **dentro del mes actual** (día 1 a fin de mes, fecha del servidor) y ser **distinta de la fecha de venta** de cada fila a actualizar; si una coincide no se actualiza ninguna. Se trajo a `FTEPROD/` la versión de `Cambios/archivos/` del commit del 09-12 (perfil DIEZ y modal **`Form177`**, que no estaba en `FTEPROD/` ni en el `.vbp`), respaldando la anterior en `FTEPROD/Form159.frm.bak_FCDVT-27_mes`. Cambios: `Form177` (rango del calendario), `Form159.validaFechaContableNueva` y `Form=Form177.frm` en el `.vbp`. Sin cambios en la base. Detalle en `Cambios/README.md` §2.8.
- 09-12-2026 (2): por aclaración del usuario, la regla de fecha (mes actual y distinta de la venta) se aplica **solo en POR ENVIAR**. En CON ERROR EN SAP el botón vuelve a funcionar como siempre: `Form177` deja `Date - 1` sin límites (`mSoloMes`) y `btnActFecha_Click` no llama a `validaFechaContableNueva`. Sin cambios en la base.
- 09-12-2026 (3): la captura del ticket (actualizada hoy) marca **"Fech Ven." y "Fech Con."**. En Colombia, en POR ENVIAR, se pueden editar las dos (decisiones en la tabla). Exe: `Form177` (segundo calendario) y `Form159` (marcas `xintec-nruz 09-12-2026 FCDVT-32`; respaldos `*.bak_FCDVT-32_venta`). Base: `sql/FCDVT-32-cambia-fecha-contable-faco/01b_alter_fecha_venta.sql` (`D_FECHA_VENTA`, `D_FECHA_CONTABLE` acepta NULL), `prc_cambia_fechas` y `fnc_get_fecha_venta` en `02`/`03`; para test, `ACTUALIZAR_FECHA_VENTA.sql`. **Sin ejecutar ni compilar.** Detalle en `Cambios/README.md` §2.8.
- 09-12-2026 (4): revisión con `f8-revisor` y correcciones (respaldo `Form159.frm.bak_FCDVT-32_rev`). (1) La regla contable ≠ venta usa también las correcciones ya guardadas del paquete, y `prc_cambia_fechas` lo controla en la base (ORA-20003). (2) Si falla la lectura de una corrección al enviar, esa fila no se envía y se avisa al final; reemplaza D-07. (3) Se limpia la fecha contable antes de abrir el modal (caso de cerrar con la X). (4) La versión del 02-12 del package queda en `sql/FCDVT-32-cambia-fecha-contable-faco/version_20261202/` para el rollback parcial. (5) Se actualizó `00_LEEME.md`. Detalle en `Cambios/README.md` §2.8.
- 10-12-2026: disposición del modal `Form177`: cliente **4140 × 1275** en Chile y **4140 × 1815** en Colombia (dos calendarios), márgenes simétricos de 240, etiqueta/casillas y calendario centrados entre sí y botones iguales de 1455 en `Top 720`/`1260` (`Me.Height + 540`, antes +480). El `.frm` de `FTEPROD/` había quedado agrandado a 4890 × 2040 con las coordenadas viejas. Solo diseño; sin cambios en la base, en `Form159` ni en la lógica de fechas. Respaldo `FTEPROD/Form177.frm.bak_FCDVT-27_disposicion`; los respaldos `*.bak_FCDVT-32_venta` citados el 09-12 no estaban en el disco. Sin compilar. Detalle en `Cambios/README.md` §2.8.

- 11-12-2026: la fecha de venta **deja de editarse**. En Colombia, en POR ENVIAR y operación 22, "Actualiza Fecha" muestra dos calendarios independientes: **Fecha Contable** (col 4 `N_IDPAREO`, mes actual) y **Fecha Envío** (col 10 `D_FECHA_CONTABLE`, tope hoy). `Form177` (`chkEnvio`/`DTPfechaenvio`) y `Form159` (`FechaEnvioNueva`, `validaFechasFaco`, `cambiarFechasFaco`, `obtenerFechaIdPareoFaco`, `btnEnviar_Click`); `obtenerFechaVentaFaco` se elimina. Base: `01` con `D_FECHA_CONTABLE` + `D_FECHA_IDPAREO` (sin `D_FECHA_VENTA`), `prc_cambia_fechas` con las dos fechas (`NVL`, ORA-20002 si las dos vienen NULL, sin ORA-20003) y `fnc_get_fecha_idpareo`; para test, `ACTUALIZAR_20261211.sql`. Se eliminan `ACTUALIZAR_FECHA_VENTA.sql` y `version_20261202/`. Respaldos `*.bak_FCDVT-32_fechaenvio`. **Sin ejecutar ni compilar.** Detalle en `Cambios/README.md` §2.8.
- 14-12-2026: revisión de los casos de las capturas `caso-22-recaudacion.png` / `caso-not-22-recaudacion.png` (exe todavía con el modal "Fecha Contable / Fecha Venta"). La versión del 11-12 cumple lo pedido (22: Fecha Contable → col 4 `N_IDPAREO` y Fecha Envío → col 10 `D_FECHA_CONTABLE`; demás operaciones: solo Fecha Contable → col 10; la venta no se edita). `FTEPROD/` estaba atrasado (seguía con la versión del 09-12): se trajo la de `Cambios/archivos/`, respaldando la anterior en `FTEPROD/Form159.frm.bak_FCDVT-32_fechaenvio` y `FTEPROD/Form177.frm.bak_FCDVT-32_fechaenvio`, y se corrigió la marca INI/FIN de `btnActFecha_Click` (respaldo `Form159.frm.bak_FCDVT-32_marca`). Base: `01b_alter_fecha_idpareo.sql` copia `D_FECHA_CONTABLE` a `D_FECHA_IDPAREO` en los paquetes `REC-` ya corregidos (antes esa corrección se aplicaba a las dos fechas; sin esto SAP recibía la "Fech Con." original) y hace `COMMIT`. **Sin ejecutar ni compilar.**
- 14-12-2026 (2): revisión con `f8-revisor` y aclaración del usuario: el cambio de fecha es **solo para POR ENVIAR**; `CON ERROR EN SAP` funciona como en producción en Colombia y en Chile. Exe: `btnActFecha_Click` deriva CON ERROR a `actFechaConErrorProd` (copia literal de producción, `FrmFechaContable`); se comentan las ramas CON ERROR del bucle; `cmbEstado_Click` deja el botón de Colombia solo en POR ENVIAR (en Chile, CON ERROR visible para todos como en producción); se revierte el reenvío de la 22 con error (D-03) en `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick`; `Form177` reinicia `mDosFechas`. No se toca el desfase combo/grilla que señaló la revisión (pedido del usuario). Respaldos `*.bak_FCDVT-32_conerror`. Base sin cambios (la rama CON ERROR del package queda sin uso). **Sin compilar.**
- 14-12-2026 (3): segunda revisión con `f8-revisor`. `btnBuscar_Click` repone `btnEnviar.Enabled` después de llamar a `cmbEstado_Click` (en Chile, 22, CON ERROR EN SAP, Buscar deja Enviar activo como producción). Documentación alineada con D-11 (CA-2, CA-3, R-02, D-03, tablas de los README y `sql/FCDVT-32-cambia-fecha-contable-faco/00_LEEME.md`) y pruebas P-08/R-02 precisadas: la cabecera "Todos" marca la 22 también en producción. **Sin compilar.**
