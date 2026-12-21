# FCDVT-27 · HU-08 · Cambiar fecha contable previo al envío (Falabella CL)

Historia: contabilidad de tesorería de Falabella Chile quiere **corregir la fecha contable de los registros en estado POR ENVIAR antes de mandarlos a SAP**, para evitar el rechazo de SAP en el cierre de mes y no tener que esperar el error para corregir.

- Ticket padre: `FSCC-13183` ([SCCFIN] Mejoras Legado F8 y Control de Ventas).
- Subtareas: FCDVT-28 (HU-08.1 cambiar la fecha del envío filtrado), FCDVT-29 (HU-08.2 restringir a perfiles), FCDVT-30 (HU-08.3 impedir período cerrado), FCDVT-31 (HU-08.4 auditar).
- Pantallas: Envío Contable (`Form159`) y Selección Fecha Contable (`FrmFechaContable`).

## Estado (01-12-2026)

- Implementado en el exe (sin compilar): `Form159.frm`.
- BD: tabla `VTA_CAMBIO_FECHA_CONTABLE` y package `PKG_F8_CAMBIA_FECHA_CONTABLE` (`sql/FCDVT-27-cambia-fecha-contable-chi/`).
- **HU-08.3 (período contable cerrado) y HU-08.4 (auditoría/log) NO se implementan** por decisión (el período cerrado aún no está definido con el negocio; para la auditoría se acordó no crear log).

## Revisión del 02-12-2026

Se revisó el diseño contra el clon (`PKG_FR_F8_INT_SAP` desa) y contra `Cambios/PROD/Form159.frm`:

- **Correcto:** la tabla de overrides por `a_numero_paquete` (la fecha de POR ENVIAR es `sysdate`, el guid cambia por búsqueda y `vta_envioContab_fr` es temporal), el control de perfil, la columna del check según el estado, no re-buscar en POR ENVIAR y aplicar el override antes de `enviarSap`. Los scripts cumplen las convenciones de `docs/sql/`.
- **Regresión corregida:** en producción, en `CON ERROR EN SAP`, el botón también procesaba las operaciones que **no** son `COMPENSA` (`cambiarFechaContable` → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE`, que en ese caso graba la fecha `yyyymmdd` en `N_IDPAREO`). El cambio del 01-12 lo había quitado. Se restauró igual que en producción (marca `xintec-nruz 02-12-2026 FCDVT-27`). En Chile la operación 22 en `CON ERROR EN SAP` sigue sin poder marcarse (`Grid1_Click`/`DblClick`, como en producción).
- **Límites conocidos (no se corrigen, por decisión):** si `obtenerFechaContable` falla al enviar, el error se oculta y se envía la fecha de la grilla; el contador de "Se actualizaron N" suma aunque `cambiarFechaContableNueva` falle; y en POR ENVIAR, con una operación que no es `COMPENSA`, el botón se ve pero no hace nada ni avisa.
- **Scripts:** `04_grants_sinonimos.sql` no creaba el sinónimo del usuario del exe (que llama al package sin esquema). Se agregó, con su `DROP SYNONYM` en `99_rollback.sql`.
- **Recaudación (`REC.`):** en Chile `PRC_LOGCAB_F8` manda a SAP `D_FECHA_CONTABLE` también para la recaudación (la rama que usaría `N_IDPAREO` es inalcanzable). El camino restaurado graba `N_IDPAREO`, así que no cambia la fecha que recibe SAP; es lo mismo que hacía producción y queda como pendiente de negocio (`Req-FCDVT-27-cambia-fecha-contable-chi/09_RIESGOS_Y_PENDIENTES.md` §2).
- Análisis completo, con evidencia y líneas: `Req-FCDVT-27-cambia-fecha-contable-chi/` (README + 01…11).
- La misma historia para Colombia es **FCDVT-32** (`README_FCDVT-32.md`); comparte `Form159.frm`.

## Decisiones acordadas

| Punto | Decisión |
|---|---|
| Estados | **Solo `POR ENVIAR`** desde el 14-12-2026 (D-11 de FCDVT-32): `CON ERROR EN SAP` vuelve a producción (botón para todos los perfiles, `FrmFechaContable`, `PKG_FR_F8_INT_SAP`). Antes: `POR ENVIAR` + `CON ERROR EN SAP` |
| Filas | solo las marcadas (V) |
| Perfil autorizado | hardcodeado: `PERFIL_USER_ADM` (9) y `PERFIL_USER_CTRCAJACENTRAL` (-14); desde el 03-12-2026 también `PERFIL_USER_DIEZ` (10) |
| Operación | solo compensaciones (`a_operacion = 'COMPENSA'`) |
| POR ENVIAR | se guarda el override en `VTA_CAMBIO_FECHA_CONTABLE` (clave `a_numero_paquete`) y el exe lo aplica al enviar |
| CON ERROR EN SAP | ~~se actualiza `sap_enviados_fr.d_fecha_contable` con el package nuevo~~; desde el 14-12-2026 como producción (`actFechaConErrorProd` → `cambiarFechaContable`) |
| Re-búsqueda | no re-buscar en POR ENVIAR (refresca la grilla en memoria) |
| Fecha permitida | dentro del mes actual (día 1 a fin de mes, fecha del servidor) y distinta de la fecha de venta de cada fila a actualizar; si una coincide no se actualiza ninguna. **Solo POR ENVIAR**; CON ERROR EN SAP sigue como siempre (09-12-2026, Jira 04-12) |
| Período cerrado / auditoría | no se implementan |
| País | solo Falabella Chile (`Flg_Pais$ = ""`) |

## Por qué tabla nueva para POR ENVIAR (y no la grilla)

Al rastrear `PKG_FR_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7` y el package existente `PRC_UPDATE_F8_FECHA_CONTABLE` (en desarrollo) se confirmó:

- `PRC_UPDATE_F8_FECHA_CONTABLE` actualiza **`sap_enviados_fr`** y **solo sirve para "CON ERROR EN SAP"** (esos registros viven ahí). Para "POR ENVIAR" no hace nada.
- La fecha contable de "POR ENVIAR" se calcula como `trunc(sysdate)` en cada búsqueda; **no hay fuente persistente** que actualizar.
- El `a_id_guid` de "POR ENVIAR" es `sys_guid()` (cambia en cada búsqueda); la clave estable es `a_numero_paquete`.
- La tabla `vta_envioContab_fr` es **temporal** (`borrarBusqueda` la vacía al terminar la búsqueda), así que no sirve para persistir el cambio.

Por eso la corrección de "POR ENVIAR" se guarda en `VTA_CAMBIO_FECHA_CONTABLE` (clave `a_numero_paquete`) y `Form159` la aplica al enviar (`fnc_get_fecha_contable`), de modo que `PRC_INS_SAP_ENVIADOS` reciba la fecha corregida. Para "CON ERROR EN SAP" se actualiza `sap_enviados_fr` directo (mismo comportamiento que ya tenía el exe).

## Cambios en el exe

`FTEPROD/Form159.frm` (Envío Contable). Marcas `xintec-nruz 01-12-2026 FCDVT-27` y, del 03-12-2026, `FCDVT-27`/`FCDVT-32` para el perfil DIEZ (10) (código anterior comentado):

| Bloque | Dónde | Cambio |
|---|---|---|
| Perfil autorizado | `btnActFecha_Click` | si el perfil no es ADM, CTRCAJACENTRAL ni DIEZ (10) → "Acceso denegado" y sale |
| Check según estado | `btnActFecha_Click` | `marcado` = col 21 (`CON ERROR EN SAP`) o 19 (`POR ENVIAR`) |
| Solo compensaciones | `btnActFecha_Click` | solo `operacion = "COMPENSA"`; fecha en `yyyymmdd` |
| Bucle | `btnActFecha_Click` | `CON ERROR EN SAP`: filas `estado = "CON ERROR EN SAP"` marcadas. `POR ENVIAR`: filas no `ENVIADO` marcadas + refresca `Grid1` en memoria |
| Sin re-búsqueda | `btnActFecha_Click` | en `POR ENVIAR` no re-busca (perdería la corrección); en `CON ERROR EN SAP` sí |
| Función nueva | `cambiarFechaContableNueva(estado, paquete, guid, fecha)` | llama a `PKG_F8_CAMBIA_FECHA_CONTABLE.prc_cambia_fecha_contable` (la función `cambiarFechaContable` vieja no se toca) |
| Override al enviar | `btnEnviar_Click` | para `COMPENSA` en `POR ENVIAR`, `obtenerFechaContable(paquete, fechCont)` reemplaza `fechCont` con la fecha corregida de la tabla antes de `enviarSap` |
| Visibilidad | `cmbEstado_Click` (dos ramas) | `btnActFecha` en `POR ENVIAR` solo a los perfiles autorizados; en `CON ERROR EN SAP` a todos los perfiles, como producción (14-12-2026); solo Chile |
| Visibilidad tras buscar | `btnBuscar_Click` | al terminar `listarAsociacion` llama a `cmbEstado_Click` para recalcular la visibilidad; antes solo cambiaba al tocar el combo Estado (03-12-2026). Desde el 14-12-2026 repone `btnEnviar.Enabled` como lo dejó la búsqueda (como producción) |
| Fecha permitida (09-12-2026, solo POR ENVIAR) | `Form177` (modal) y `btnActFecha_Click` → `validaFechaContableNueva` | en POR ENVIAR el calendario solo deja el mes actual (servidor); antes de confirmar, si alguna fila a actualizar tiene "Fech Ven." (`D_FECHA_VENTA`) igual a la fecha elegida avisa con los paquetes y no actualiza ninguna |
| Tooltip | diseñador de `btnActFecha` | pasa de "Actualiza Fecha Contable Error SAP" a "Actualiza Fecha Contable (POR ENVIAR o Error SAP)" |

Desde el 09-12-2026 el modal de la fecha es `Form177.frm` (nuevo, agregado al `.vbp`); `FrmFechaContable.frm` queda en el proyecto sin uso desde `Form159`.

## Base de datos

`sql/FCDVT-27-cambia-fecha-contable-chi/`:

- `01_tabla_cambio_fecha_contable.sql` → `VTA_CAMBIO_FECHA_CONTABLE (a_numero_paquete PK, d_fecha_contable, d_fecha_modificacion)`.
- Package nuevo `PKG_F8_CAMBIA_FECHA_CONTABLE`:
  - `prc_cambia_fecha_contable(p_estado, p_numero_paquete, p_id_guid, p_nueva_fecha)`:
    - `p_estado = 'POR ENVIAR'` → `MERGE` del override en `VTA_CAMBIO_FECHA_CONTABLE` (fecha en `yyyymmdd`).
    - `p_estado = 'CON ERROR EN SAP'` → `UPDATE sap_enviados_fr SET d_fecha_contable = to_date(p_nueva_fecha,'yyyymmdd') WHERE a_id_guid = p_id_guid AND a_numero_paquete = p_numero_paquete AND a_operacion = 'COMPENSA' AND a_estado = 'CON ERROR EN SAP'`.
  - `fnc_get_fecha_contable(p_numero_paquete) RETURN DATE` → devuelve el override (o NULL).
- **No toca** `PKG_FR_F8_INT_SAP` ni las tablas fuente.

## Despliegue

1. Base: `sql/FCDVT-27-cambia-fecha-contable-chi/INSTALAR.sql` (01 + 02 + 03) y `04_grants_sinonimos.sql` aparte (grant como dueño y sinónimo como DBA para el usuario del exe, en test `UINTRANETTS`; el sinónimo se agregó en la revisión del 02-12-2026: sin él, el exe falla con PLS-00201).
2. Replicado en `Cambios/`: `archivos/Form159.frm`, `PROD/Form159.frm`, `diffs/Form159.frm.diff`, `README.md` y `MANIFIESTO.md5`.
3. Copiar `Form159.frm` a producción (Windows-1252 con CRLF, sin convertir).
4. Subir `Gversion` a `3.4.10` y `vta_parametros.vta_ultversion` de todos los países (pendiente general del proyecto).
5. Compilar `f8a.exe`.

**Respaldos del exe:** el original de producción es `Cambios/PROD/Form159.frm` (md5 `2085ea41…`, el que vuelve en el rollback). `FTEPROD/Form159.frm.bak_FCDVT-27_pkg` (md5 `65dd8522…`) es el estado intermedio del 01-12 17:00 (diseño de 3 parámetros, sin tabla): no es producción y solo sirve para comparar.

## Qué probar

- Chile, perfil ADM (o DIEZ 10 desde el 03-12-2026): filtrar Envío Contable por `POR ENVIAR` con una operación de compensación, marcar filas y "Actualiza Fecha" → avisa la cantidad, la grilla muestra la fecha nueva y al "Enviar" SAP recibe la fecha corregida.
- Chile, `CON ERROR EN SAP`: igual que producción (14-12-2026): botón para cualquier perfil, `FrmFechaContable`, `PKG_FR_F8_INT_SAP`; en la 22, Buscar deja Enviar activo como en producción.
- Perfil sin permiso: no ve el botón; si lo invoca, "Acceso denegado".
- SFCL/FACO y operaciones no-COMPENSA: el botón no aparece / no cambia nada.

## Límites y comportamiento en la grilla

- **La corrección es por paquete.** La clave del override es `a_numero_paquete` y un paquete puede tener varias filas/documentos en la grilla (verificado en desarrollo: hay paquetes `COMPENSA` con 2 y 3 filas en `sap_enviados_fr`). Como la fecha de `POR ENVIAR` se calcula igual para todo el paquete (`trunc(sysdate)`), todas las filas del paquete que se envíen toman la fecha corregida. No se puede dar fechas distintas a dos filas del mismo paquete.
- **Volver a `Buscar` no muestra la corrección.** La búsqueda vuelve a ejecutar `PRC_INS_SEL_DOC_CONTAB7`, que recalcula la fecha contable (`trunc(sysdate)`); la grilla mostrará esa fecha aunque el override siga guardado y se aplique al enviar. Por eso `Actualiza Fecha` no re-busca; si se busca de nuevo, la corrección se puede volver a aplicar (es idempotente).
- **La tabla no se limpia sola.** Los overrides de paquetes ya enviados quedan en `VTA_CAMBIO_FECHA_CONTABLE`. La consulta Q7 de `05_pruebas.sql` los lista; si se quiere, se purgan a mano (`delete from vta_cambio_fecha_contable where a_numero_paquete = ...`) y no afecta la operación. Los números de paquete incluyen fecha y hora, así que no se reutilizan.

## Historial

- 01-12-2026: implementación inicial (estados POR ENVIAR + CON ERROR EN SAP, perfil ADM/CTRCAJACENTRAL, solo compensaciones). HU-08.3 y HU-08.4 sin implementar por decisión.
- 01-12-2026 (2): al verificar contra la base (desarrollo/test), se corrigió el diseño: `PRC_UPDATE_F8_FECHA_CONTABLE` solo sirve para "CON ERROR EN SAP"; para "POR ENVIAR" se agrega `VTA_CAMBIO_FECHA_CONTABLE` (clave `a_numero_paquete`) y el override se aplica al enviar (la grilla `vta_envioContab_fr` es temporal y `a_id_guid` de POR ENVIAR es `sys_guid()`).
- 01-12-2026 (3): revisión de coherencia del exe (perfil, check por estado, sin re-búsqueda, override antes de `enviarSap`, tooltip) y de la base (estados del combo, largos de `a_numero_paquete`, paquetes con varias filas). Se documentan los límites y se agrega Q7 a `05_pruebas.sql`.
- 02-12-2026: revisión (ver arriba); se restaura el camino de producción para las operaciones no `COMPENSA` en `CON ERROR EN SAP`. `Form159.frm` sigue en `Cambios/` junto con FCDVT-32.
- 03-12-2026: se autoriza también el perfil `PERFIL_USER_DIEZ` (10) — visibilidad en `cmbEstado_Click` y guard de `btnActFecha_Click` —, en Chile y en Colombia; la regla de perfiles pasa a 9 / -14 / 10. Sin cambios en la base (el control es solo del exe). Detalle en `Cambios/README.md` §2.8.
- 03-12-2026 (2): `btnBuscar_Click` recalcula la visibilidad de `btnActFecha` (llamada a `cmbEstado_Click` después de `listarAsociacion`): antes el botón solo se reevaluaba al tocar el combo Estado, así que en `POR ENVIAR` no aparecía tras "Buscar" aunque el perfil estuviera autorizado.
- 09-12-2026: criterio nuevo de Jira (04-12): la fecha debe estar **dentro del mes actual** (día 1 a fin de mes, fecha del servidor) y ser **distinta de la fecha de venta** de cada fila a actualizar; si una coincide no se actualiza ninguna. Se trajo a `FTEPROD/` la versión de `Cambios/archivos/` del commit del 09-12 (perfil DIEZ y modal **`Form177`**, que no estaba en `FTEPROD/` ni en el `.vbp`), respaldando la anterior en `FTEPROD/Form159.frm.bak_FCDVT-27_mes`. Cambios: `Form177` (rango del calendario), `Form159.validaFechaContableNueva` y `Form=Form177.frm` en el `.vbp`. Sin cambios en la base. Detalle en `Cambios/README.md` §2.8.
- 09-12-2026 (2): por aclaración del usuario, la regla de fecha (mes actual y distinta de la venta) se aplica **solo en POR ENVIAR**. En CON ERROR EN SAP el botón vuelve a funcionar como siempre: `Form177` deja `Date - 1` sin límites (`mSoloMes`) y `btnActFecha_Click` no llama a `validaFechaContableNueva`. Sin cambios en la base.
- 10-12-2026: disposición del modal `Form177`: se volvió al cliente **4140 × 1275** (en Colombia **1815** con el segundo calendario), con márgenes simétricos de 240, etiqueta y calendario centrados entre sí y botones iguales de 1455; el `.frm` de `FTEPROD/` había quedado agrandado a 4890 × 2040 conservando las coordenadas viejas. Solo diseño. Respaldo `FTEPROD/Form177.frm.bak_FCDVT-27_disposicion`. Los respaldos de `Form177` que citaban las entradas del 09-12 no estaban en el disco. Sin cambios en la base ni en `Form159`; sin compilar. Detalle en `Cambios/README.md` §2.8.
- 11-12-2026: solo **Colombia** (FCDVT-32). La fecha de venta deja de editarse y en la operación 22, en POR ENVIAR, el modal `Form177` ofrece dos calendarios: **Fecha Contable** (col 4 `N_IDPAREO`) y **Fecha Envío** (col 10 `D_FECHA_CONTABLE`). Renombres compartidos: `chkVenta`/`DTPfechaventa` → `chkEnvio`/`DTPfechaenvio` y `FechaVentaNueva` → `FechaEnvioNueva`; `mDosFechas` exige además operación 22. Chile no cambia: `Form159` sigue llamando a `validaFechaContableNueva` y el modal queda de un solo calendario. Base: no cambia nada de FCDVT-27 (`sql/FCDVT-27-cambia-fecha-contable-chi/` intacto). Detalle en `Cambios/README.md` §2.8 y `README_FCDVT-32.md`.
- 14-12-2026: por aclaración del usuario, el cambio de fecha contable de Chile aplica **solo en POR ENVIAR**. En **CON ERROR EN SAP** el botón vuelve a funcionar exactamente como en producción: visible para todos los perfiles, modal `FrmFechaContable` y `cambiarFechaContable` → `PKG_FR_F8_INT_SAP` (todas las operaciones), mediante `actFechaConErrorProd`, copia literal del código de producción. Las ramas CON ERROR de FCDVT-27 (COMPENSA con `PKG_F8_CAMBIA_FECHA_CONTABLE` y la restauración no-COMPENSA del 02-12) quedan comentadas. Base sin cambios: la rama CON ERROR de `prc_cambia_fecha_contable` queda sin uso. Respaldo `FTEPROD/Form159.frm.bak_FCDVT-32_conerror`. Sin compilar. Detalle en `Cambios/README.md` §2.8.
