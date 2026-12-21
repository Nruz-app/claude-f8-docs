# FCDVT-37 · Vendedor/Cajero a SAP agrupado por día y local (Tottus CL)

- **Ticket:** FCDVT-37, `[SCCFIN][F8] HU-10 · Vendedor/Cajero a SAP agrupado por día y local (Tottus CL)`, de la épica FSCC-13183 ("[SCCFIN] Mejoras Legado F8 y Control de Ventas").
- **Estado Jira:** Refining · FCDVT Sprint 5 · 3 SP · prioridad Medium.
- **Subtareas:**
  - FCDVT-38 (HU-10.1, agrupar Vendedor/Cajero en un paquete por fecha de venta y local);
  - FCDVT-39 (HU-10.2, quitar el cajero del texto del asiento);
  - FCDVT-40 (HU-10.3, ver los movimientos que componen un paquete);
  - FCDVT-41 (HU-10.4, reenviar un paquete agrupado con error sin duplicar movimientos).
- **Fuentes:** `Req-FCDVT-37-envio-contable-sfcl/`:
  - `FCDVT-37.doc` (export de Jira);
  - `image-20261013-201025.png`: Envío Contable, 1-Vendedor/Cajero de Tottus, **4.418 filas**, una por cajero (`COM-VC-20260704-126-21083779`, sociedad 080);
  - `image-20261013-201048.png`: Diferencia no Imputable de Falabella Chile (sociedad C029), ya agrupada por día y local (`COM-DI-20260707-25`);
  - `image-20261013-201004.png` (división en historias hijas), `…201104.png` (flujo propuesto: agrupar por día, local, sociedad y moneda, y reenviar con error), `…201158.png` y `…201259.png` (BPMN del proceso actual).
- **País:** solo Tottus Chile (`SFCL`).
- **Pantalla:** Envío Contable (`Form159`, `FTEPROD/Form159.frm`), operación **1-Vendedor/Cajero**. La HU nombra también `Form37` (Interface Diferencia Vendedor-Cajero), que genera los movimientos y no cambia.
- **Base:** `PKG_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7`. Scripts en `docs/sql/FCDVT-37-envio-contable-sfcl/`.
- **Sin** cambios en el exe y **sin** permiso nuevo.

Contabilidad de Tottus Chile pide que Vendedor/Cajero llegue a SAP agrupado por fecha de venta y local, como en Falabella Chile, para agilizar la contabilización y el cierre de mes.

## Estado (16-12-2026)

- **Exe:** no cambia. `Form159.cargarTabla` ya llama a `pkg_f8_int_sap.prc_ins_sel_doc_contab7` para `SFCL`, y `btnEnviar` manda todas las filas que encuentra. No se toca `FTEPROD` ni `docs/Cambios/`.
- **Base:** scripts escritos en `docs/sql/FCDVT-37-envio-contable-sfcl/` (índice `00_LEEME.md`). **Sin ejecutar** en ningún ambiente. `sql-lint`: 0 errores y 0 avisos.
- **Revisión:** queda pendiente pasar el agente `f8-revisor` (`/f8-revisar FCDVT-37`).
- **Datos de prueba (18-12-2026):** `docs/sql/FCDVT-37-envio-contable-sfcl/prueba_datos/` con `FCDVT-37_Datos_Prueba.xlsx` (14 escenarios, 41 movimientos, 12 paquetes en `SAP_ENVIADOS2`, resultados esperados P1/P2/Q2/Q3/Q4/P3/P4 en tablas con filtros), su `LEEME.md` y el generador `generar_excel_fcdvt37.py`. Es un libro de consulta (datos ficticios); no es un script de carga.

## Criterios de aceptación (Jira)

| Escenario | Cómo lo cubre el cambio |
|---|---|
| Un paquete por fecha de venta y local: 120 movimientos de un local en un día dan un paquete con el total del día | `PRC_INS_SEL_DOC_CONTAB7`, operación 1 / POR ENVIAR, arma `COM-VC-<fecha>-<local>` con `sum(ven_monto)` y `group by ven_local, ven_fecha` (HU-10.1) |
| Un documento por grupo en SAP | Al enviar, `PRC_INS_SAP_ENVIADOS` graba una fila por paquete en `SAP_ENVIADOS2`; `PRC_LOGCAB_F8` y `PRC_LOGDET_F8` arman por GUID un documento con un ítem. El texto del ítem (`TextoPosicion` = `A_DESCRIPCION`) pasa a `COMPENSACION-VC-<fecha>-<local>`, sin el cajero (HU-10.2) |
| Detalle del paquete | **Fuera de alcance** por ahora (decisión 3). Hoy los movimientos se pueden ver en `Form37` por local y fecha |
| Reenvío sin duplicar | Ya no hay movimientos repetidos entre paquetes: el `NOT EXISTS` deja fuera lo enviado por cajero y el anti-join por paquete deja fuera los grupos ya enviados. El reenvío CON ERROR de Tottus **no funciona hoy** (hallazgo 2) y se dejó documentado (decisión 4) |

## Análisis (código y clon, 16-12-2026)

### Cómo arma cada empresa el paquete de Vendedor/Cajero

Fuente: `PRC_INS_SEL_DOC_CONTAB7`, operación 1, POR ENVIAR, bodies del clon de desa.

| Empresa | Package | Paquete VC | Agrupa por |
|---|---|---|---|
| Tottus CL (`SFCL`) | `PKG_F8_INT_SAP` (`:1909-1978` del archivo del clon) | `COM-VC-<fecha>-<local>-<rut>` | cajero, local, fecha |
| Falabella Colombia (`FACO`) | `PKG_FACO_F8_INT_SAP` (`:428-497`; igual en `docs/sql/FCDVT-66-ach-control-bancos/03_…`) | `COM-VC-<fecha>-<local>-<rut>` | cajero, local, fecha |
| Falabella Chile (`""`) | `PKG_FR_F8_INT_SAP` (`:561-627`) | `COM-VC-<fecha>-<local>` | local, fecha |
| Perú y sus empresas | `PKG_<pfx>_F8_INT_SAP` | `COM-VC-<fecha>-<local>-<rut>` | cajero, local, fecha |

- **Colombia no agrupa Vendedor/Cajero por día y local**: arma un paquete por cajero, igual que Tottus hoy (`docs/Req-FCDVT-32-cambia-fecha-contable-faco/02_ESTADO_ACTUAL_CODIGO.md` §2 dice lo mismo). Por día y local agrupa Carta Aviso (`COM-CA-<fecha>-<local>`) y DI/6xx (`COM-<tipomov>-<fecha>-<local>`), igual que Tottus. **La única que agrupa VC por día y local es Falabella Chile**, que es el modelo que nombra la HU.
- En Tottus, solo Vendedor/Cajero lleva el RUT en el paquete.
- `Form159` (`:2214`, `:2605`, `:2643`), cuando `Flg_Pais$ = "SFCL"`:
  - `cargarTabla` → `pkg_f8_int_sap.prc_ins_sel_doc_contab7` (7 parámetros, sin `c_idbusqueda`; llena `vta_envioContab`);
  - `enviarSap` → `PKG_F8_INT_SAP.PRC_INS_SAP_ENVIADOS`;
  - `cambiarEstado` → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8` (ver hallazgo 2).
- La rama POR ENVIAR saca de la lista lo que ya está en `SAP_ENVIADOS2` con un anti-join por número de paquete. Al cambiar el formato del número, los días ya enviados por cajero volverían a salir: de ahí el `NOT EXISTS` de transición (decisión 2).
- `PRC_INS_SAP_ENVIADOS` no saca nada del número de paquete. `A_DESCRIPCION` es `VARCHAR2(50)` y `COMPENSACION-VC-<fecha>-<local>` ocupa unos 28 caracteres.
- `PRC_INS_SEL_DOC_CONTAB6` tiene la misma rama, pero no la llaman ni el exe ni otros objetos del clon: no se toca.
- `FCDVT-27` (fecha contable por paquete): `obtenerFechaContable` también corre para Tottus, pero el botón para cambiar la fecha es solo de Chile. No hay correcciones guardadas para paquetes de Tottus, así que no se ve afectado.

### Hallazgos

1. **Movimientos que llegan después del envío.** Si el paquete del día y local ya se envió y después se carga o se modifica un VC de ese día y local, el movimiento no vuelve a salir: el número de paquete ya existe. Hoy, un cajero nuevo generaba su propio paquete. Falabella Chile, y Carta Aviso y DI de Tottus, se comportan igual. `10_pruebas.sql` P2 lo detecta (`CAMBIOS DESPUES`).
2. **El reenvío CON ERROR EN SAP de Tottus no hace nada** (también en producción: `docs/Cambios/PROD/Form159.frm`, `cambiarEstado`). Para `SFCL`, `cambiarEstado` cae en la rama general y llama a `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8`. Ese procedimiento actualiza `sap_enviados_fr` y borra `vta_sap_envialog_fr`, ambas de Falabella Chile, con un GUID de `SAP_ENVIADOS2`, así que no encuentra filas. El de Tottus, `PKG_F8_INT_SAP.PRC_UPDATE_F8`, borra la fila de `SAP_ENVIADOS2` y su log: con eso el paquete vuelve a POR ENVIAR con el grupo completo y sin duplicar, que es lo que pide HU-10.4. Para usarlo bastaría una rama `SFCL` en `cambiarEstado`. **Se dejó documentado por decisión del usuario**; antes de corregirlo conviene confirmar en test que la tabla de Tottus es `SAP_ENVIADOS2`.

## Decisiones del usuario (16-12-2026)

1. Seguir el modelo de **Falabella Chile** (fecha + local, suma del día, texto sin cajero), no el de Colombia: en Vendedor/Cajero, Colombia agrupa por cajero.
2. Transición: **excluir los movimientos ya enviados por cajero**, sin fecha de corte. Un día enviado a medias sale con un paquete que trae solo lo pendiente.
3. HU-10.3 (ver el detalle del paquete): **fuera de alcance** por ahora.
4. Reenvío CON ERROR de Tottus (hallazgo 2): **solo documentarlo**.

## Cambio

`PKG_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7`, rama `ID_OPERACION = 1` / `ESTADO = 'POR ENVIAR'`. Son 4 bloques entre `-- INI` / `-- FIN xintec-nruz 16-12-2026 FCDVT-37`, con la línea anterior comentada como `-- antes:`:

1. número de paquete sin `||'-'||d.ven_rut`;
2. descripción sin el RUT;
3. `AND NOT EXISTS (select 1 from sap_enviados2 s where s.a_numero_paquete = 'COM-VC-<fecha>-<local>-<rut>')` (transición);
4. `group by d.ven_local, d.ven_fecha`.

Detalle, orden de instalación y producción en `docs/sql/FCDVT-37-envio-contable-sfcl/00_LEEME.md`. El clon solo trae el body de desa: `00_prechecks` Q1 dice si el del ambiente es igual (se instala el `01`) o distinto (se aplica a mano `01_parche_contab7_vc.diff`).

## Qué probar (test)

1. `00_prechecks.sql`: Q1 (veredicto), Q2 (paquetes VC por formato y estado), Q3 (días a medias) y Q4 (filas hoy y con FCDVT-37). En Q3 y Q4 hay que editar el rango.
2. `00b_respaldo_body.sql` y `INSTALAR.sql`: el package queda VALID, sin errores y con 8 líneas marcadas.
3. En el exe, con un usuario de Tottus: Envío Contable, 1-Vendedor/Cajero, Fecha Venta, POR ENVIAR, del 01-07 al 26-07. Debe salir **una fila por día y local** con `COM-VC-<fecha>-<local>`, y Cantidad y Monto Total iguales a la fila "FCDVT-37" de Q4 y a `10_pruebas.sql` P1.
4. Enviar. Cada paquete queda en `SAP_ENVIADOS2` (P3); al volver a buscar POR ENVIAR ya no aparece.
5. `10_pruebas.sql` P4 con un GUID: el `<item>` trae `TextoPosicion = COMPENSACION-VC-<fecha>-<local>`, sin RUT.
6. P2 en el rango: todo `OK` o `PENDIENTE`, ningún `DUPLICADO`.
7. Un día enviado a medias (Q3): el paquete agrupado trae solo el monto pendiente.

## Cómo retomar

- Scripts: `docs/sql/FCDVT-37-envio-contable-sfcl/` (`00_LEEME.md`). El body nuevo se genera desde el clon. Si el clon cambia, regenerar el `01`, el `.diff` y `anterior/` con el mismo criterio (4 bloques) y volver a calcular las líneas y el largo de Q1.
- Pendiente: `f8-revisor`; ejecución en test; decidir HU-10.3 (detalle) y la corrección del reenvío (hallazgo 2).

## Historial

| Fecha | Hito |
|---|---|
| 16-12-2026 | Análisis (Colombia agrupa VC por cajero; el modelo es Falabella Chile), decisiones 1 a 4 y scripts en `docs/sql/FCDVT-37-envio-contable-sfcl/`. Sin ejecutar. Manifiesto `docs/MANIFIESTO_FCDVT-37.md5` y respaldo `docs/respaldos/FCDVT-37_2026-12-16_scripts.zip` |
| 18-12-2026 | Agregada `docs/sql/FCDVT-37-envio-contable-sfcl/prueba_datos/` con el Excel de datos/escenarios de prueba y su generador. No cambian los scripts SQL ni el exe. Manifiesto regenerado |
